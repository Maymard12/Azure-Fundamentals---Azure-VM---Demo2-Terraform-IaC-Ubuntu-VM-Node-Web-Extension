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

# Install Node.js 20 and NGINX on Ubuntu.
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
    :root {
      --bg-1: #f6f9fc;
      --bg-2: #e7eef9;
      --surface: #ffffff;
      --text: #1b2636;
      --muted: #54637a;
      --border: #dbe5f2;
      --accent: #0f6cbd;
      --accent-soft: #e8f2ff;
      --node: #3c873a;
      --nginx: #009639;
    }
    * { box-sizing: border-box; }
    body {
      margin: 0;
      min-height: 100vh;
      display: grid;
      place-items: center;
      font-family: "Segoe UI", "Helvetica Neue", sans-serif;
      background:
        radial-gradient(1100px 500px at -5% -10%, #c9dbff 0%, transparent 60%),
        radial-gradient(900px 450px at 105% 10%, #d4f2e1 0%, transparent 60%),
        linear-gradient(160deg, var(--bg-1) 0%, var(--bg-2) 100%);
      color: var(--text);
      padding: 1.25rem;
    }
    .card {
      width: min(860px, 100%);
      background: var(--surface);
      border: 1px solid var(--border);
      border-radius: 20px;
      box-shadow: 0 30px 60px rgba(15, 31, 54, 0.14);
      overflow: hidden;
    }
    .header {
      background: linear-gradient(120deg, #0f6cbd 0%, #0b4f8a 100%);
      color: #fff;
      padding: 1.25rem 1.25rem 1rem;
    }
    .eyebrow {
      display: inline-block;
      background: rgba(255, 255, 255, 0.18);
      border: 1px solid rgba(255, 255, 255, 0.28);
      padding: 0.3rem 0.55rem;
      border-radius: 999px;
      font-size: 0.8rem;
      letter-spacing: 0.03em;
    }
    h1 {
      margin: 0.85rem 0 0.5rem;
      line-height: 1.2;
      font-size: clamp(1.5rem, 3vw, 2rem);
    }
    .subtitle {
      margin: 0;
      color: rgba(255, 255, 255, 0.92);
      font-size: 1rem;
    }
    .content {
      padding: 1.25rem;
      display: grid;
      gap: 1rem;
    }
    .stack {
      display: flex;
      flex-wrap: wrap;
      gap: 0.75rem;
    }
    .badge {
      display: inline-flex;
      align-items: center;
      gap: 0.55rem;
      padding: 0.55rem 0.8rem;
      border-radius: 10px;
      border: 1px solid var(--border);
      background: #fff;
      color: var(--text);
      font-weight: 600;
      font-size: 0.95rem;
    }
    .badge svg {
      width: 22px;
      height: 22px;
      display: block;
    }
    .stats {
      display: grid;
      grid-template-columns: repeat(2, minmax(0, 1fr));
      gap: 0.85rem;
    }
    .stat {
      border: 1px solid var(--border);
      border-radius: 12px;
      padding: 0.9rem;
      background: #fbfdff;
    }
    .label {
      margin: 0 0 0.3rem;
      color: var(--muted);
      font-size: 0.82rem;
      text-transform: uppercase;
      letter-spacing: 0.05em;
    }
    code {
      display: inline-block;
      background: var(--accent-soft);
      color: var(--accent);
      border-radius: 8px;
      padding: 0.25rem 0.5rem;
      font-weight: 700;
      font-size: 0.98rem;
      word-break: break-word;
    }
    .footer {
      margin-top: 0.15rem;
      color: var(--muted);
      font-size: 0.95rem;
    }
    @media (max-width: 680px) {
      .stats { grid-template-columns: 1fr; }
    }
  </style>
</head>
<body>
  <div class="card">
    <div class="header">
      <span class="eyebrow">Azure VM Demo</span>
      <h1>Web Application in Azure VM</h1>
      <p class="subtitle">Node.js service fronted by NGINX and published through Application Gateway.</p>
    </div>
    <div class="content">
      <div class="stack">
        <div class="badge">
          <svg viewBox="0 0 48 48" aria-hidden="true" focusable="false">
            <path d="M24 2l19 11v22L24 46 5 35V13L24 2z" fill="var(--node)" />
            <path d="M16 29V18h3l8 9v-9h3v11h-3l-8-9v9h-3z" fill="#fff" />
          </svg>
          Node.js
        </div>
        <div class="badge">
          <svg viewBox="0 0 48 48" aria-hidden="true" focusable="false">
            <path d="M24 2l16 9v16c0 9-7 17-16 19-9-2-16-10-16-19V11l16-9z" fill="var(--nginx)" />
            <rect x="21.5" y="11" width="5" height="26" rx="2" fill="#fff" />
            <circle cx="24" cy="24" r="4" fill="var(--nginx)" />
          </svg>
          NGINX
        </div>
      </div>
      <div class="stats">
        <div class="stat">
          <p class="label">Hostname</p>
          <code>${hostname}</code>
        </div>
        <div class="stat">
          <p class="label">VM Private IP</p>
          <code>${ip}</code>
        </div>
      </div>
      <p class="footer">Served by NGINX reverse proxy to Node.js on port 3000.</p>
    </div>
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
