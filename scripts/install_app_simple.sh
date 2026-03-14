#!/usr/bin/env bash
set -euxo pipefail

export DEBIAN_FRONTEND=noninteractive

wait_for_apt_lock() {
  local max_wait_seconds=600
  local waited=0

  while fuser /var/lib/dpkg/lock-frontend >/dev/null 2>&1 \
    || fuser /var/lib/apt/lists/lock >/dev/null 2>&1 \
    || fuser /var/cache/apt/archives/lock >/dev/null 2>&1; do
    if [ "$waited" -ge "$max_wait_seconds" ]; then
      echo "Timed out waiting for apt/dpkg lock files"
      return 1
    fi
    echo "apt/dpkg is locked by another process; waiting..."
    sleep 10
    waited=$((waited + 10))
  done
}

apt_with_retry() {
  local attempt
  local max_attempts=6

  for attempt in $(seq 1 "$max_attempts"); do
    wait_for_apt_lock
    if "$@"; then
      return 0
    fi

    if [ "$attempt" -lt "$max_attempts" ]; then
      echo "Command failed (attempt $attempt/$max_attempts): $*"
      sleep 15
    fi
  done

  echo "Command failed after $max_attempts attempts: $*"
  return 1
}

apt_with_retry apt-get update
apt_with_retry apt-get install -y ca-certificates curl gnupg nginx

install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://deb.nodesource.com/gpgkey/nodesource-repo.gpg.key | gpg --dearmor --yes -o /etc/apt/keyrings/nodesource.gpg
NODE_MAJOR=20
echo "deb [signed-by=/etc/apt/keyrings/nodesource.gpg] https://deb.nodesource.com/node_${NODE_MAJOR}.x nodistro main" > /etc/apt/sources.list.d/nodesource.list

apt_with_retry apt-get update
apt_with_retry apt-get install -y nodejs

mkdir -p /opt/node-nginx-app
cat >/opt/node-nginx-app/server.js <<'EOF'
const http = require('http');
const os = require('os');
const { execSync } = require('child_process');

function getPrimaryIp() {
  try {
    const out = execSync("hostname -I | awk '{print $1}'", { encoding: 'utf-8' });
    return out.trim();
  } catch (error) {
    return 'unknown';
  }
}

const server = http.createServer((req, res) => {
  const hostname = os.hostname();
  const ip = getPrimaryIp();

  res.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8' });
  res.end(`<!doctype html>
<html>
<head>
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <title>Web Application in Azure VM</title>
  <style>
    body { font-family: Arial, sans-serif; margin: 2rem; background: #f8fafc; color: #1f2937; }
    .card { max-width: 760px; margin: 0 auto; background: #ffffff; border: 1px solid #e5e7eb; border-radius: 10px; padding: 1.25rem; }
    h1 { margin: 0 0 1rem 0; }
    p { margin: 0.5rem 0; font-size: 1rem; }
    code { background: #eef2ff; color: #1e40af; padding: 2px 6px; border-radius: 6px; }
  </style>
</head>
<body>
  <div class="card">
    <h1>Web Application in Azure VM</h1>
    <p><strong>Hostname:</strong> <code>${hostname}</code></p>
    <p><strong>VM Private IP:</strong> <code>${ip}</code></p>
    <p>Served by Node.js behind NGINX.</p>
  </div>
</body>
</html>`);
});

server.listen(3000, '127.0.0.1', () => {
  console.log('Node app listening on 127.0.0.1:3000');
});
EOF

cat >/etc/systemd/system/node-nginx-app.service <<'EOF'
[Unit]
Description=Node app behind NGINX
After=network.target

[Service]
Type=simple
WorkingDirectory=/opt/node-nginx-app
ExecStart=/usr/bin/node /opt/node-nginx-app/server.js
Restart=always
RestartSec=5
User=root
Environment=NODE_ENV=production

[Install]
WantedBy=multi-user.target
EOF

cat >/etc/nginx/sites-available/default <<'EOF'
server {
  listen 80 default_server;
  listen [::]:80 default_server;

  location / {
    proxy_http_version 1.1;
    proxy_set_header Host $host;
    proxy_set_header X-Real-IP $remote_addr;
    proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    proxy_set_header X-Forwarded-Proto $scheme;
    proxy_pass http://127.0.0.1:3000;
  }
}
EOF

systemctl daemon-reload
systemctl enable node-nginx-app
systemctl restart node-nginx-app
systemctl enable nginx
nginx -t
systemctl restart nginx
