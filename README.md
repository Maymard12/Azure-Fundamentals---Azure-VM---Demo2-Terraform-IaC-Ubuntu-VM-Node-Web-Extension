# Azure Fundamentals - Azure VM - Demo2 : Terraform IaC Project for Ubuntu VM + Node Web Extension + Application Gateway

This Terraform project deploys:

- One Ubuntu Linux VM (private IP only)
- Azure Bastion in the same VNet
- Azure Application Gateway in the same VNet
- Azure NAT Gateway associated to the VM subnet for outbound internet
- A Node.js + NGINX web app on the VM installed through a **Custom Script Extension**

The Application Gateway exposes the app over HTTP and the page displays the VM hostname and private IP.

## Important Notes

- No NSG is created or attached at NIC level.
- No NSG is created or attached at subnet level.
- Bastion and Application Gateway each use their own required subnet in the same VNet.
- NAT Gateway is associated only to the VM subnet (not Bastion or Application Gateway subnets).

## Project Files

- `versions.tf`: Terraform and provider versions
- `backend.hcl.example`: Azure backend configuration template
- `variables.tf`: configurable input variables
- `main.tf`: all Azure resources
- `outputs.tf`: deployment outputs
- `terraform.tfvars.example`: example variable values
- `scripts/install_app_simple.sh`: simple Node + NGINX UI install script
- `scripts/install_app_enhanced.sh`: enhanced modern UI install script

## Prerequisites

- Terraform >= 1.6
- Azure CLI logged in (`az login`)
- Subscription selected (`az account set --subscription <id-or-name>`)

## Usage

1. Initialize Terraform backend (Azure Storage):

   Copy backend template and edit values:

   ```bash
   copy backend.hcl.example backend.hcl
   ```

   Then initialize with backend file:

   ```bash
   terraform init -reconfigure -backend-config=backend.hcl
   ```

2. Create your variable file:

   ```bash
   copy terraform.tfvars.example terraform.tfvars
   ```

   Update `admin_password` and any other values as needed.

   Set `vm_app_install_script_variant` to control which VM extension script runs:
   - `simple`
   - `enhanced`

3. Plan:

   ```bash
   terraform plan
   ```

4. Apply:

   ```bash
   terraform apply
   ```

5. After deployment, open the output `application_url` in a browser.

## Accessing the VM

Use Azure Bastion from the Azure Portal to SSH to the VM (no VM public IP is created).

## Cleanup

```bash
terraform destroy
```
