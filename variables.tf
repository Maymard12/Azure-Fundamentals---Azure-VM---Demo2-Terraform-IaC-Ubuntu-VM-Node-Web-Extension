variable "location" {
  description = "Azure region for all resources."
  type        = string
  default     = "eastus"
}

variable "resource_group_name" {
  description = "Name of the resource group to create."
  type        = string
  default     = "rg-demo-vm-bastion-appgw"
}

variable "subscription_id" {
  description = "Azure subscription ID used by the azurerm provider. Set to null to use current Azure CLI context."
  type        = string
  default     = null
}

variable "vnet_name" {
  description = "Name of the virtual network."
  type        = string
  default     = "vnet-demo"
}

variable "vm_subnet_name" {
  description = "Name of the VM workload subnet."
  type        = string
  default     = "vm-subnet"
}

variable "bastion_subnet_name" {
  description = "Name of the Azure Bastion subnet. Must remain AzureBastionSubnet for Bastion to work."
  type        = string
  default     = "AzureBastionSubnet"
}

variable "appgw_subnet_name" {
  description = "Name of the Application Gateway subnet."
  type        = string
  default     = "appgw-subnet"
}

variable "vm_name" {
  description = "Name of the Ubuntu virtual machine."
  type        = string
  default     = "vm-demo-ubuntu"
}

variable "nic_name" {
  description = "Name of the VM network interface."
  type        = string
  default     = "nic-demo-ubuntu"
}

variable "bastion_name" {
  description = "Name of the Azure Bastion host."
  type        = string
  default     = "bas-demo"
}

variable "bastion_public_ip_name" {
  description = "Name of the Bastion public IP resource."
  type        = string
  default     = "pip-demo-bastion"
}

variable "appgw_name" {
  description = "Name of the Application Gateway."
  type        = string
  default     = "agw-demo"
}

variable "appgw_public_ip_name" {
  description = "Name of the Application Gateway public IP resource."
  type        = string
  default     = "pip-demo-appgw"
}

variable "nat_gateway_name" {
  description = "Name of the NAT Gateway for VM outbound internet access."
  type        = string
  default     = "natgw-demo"
}

variable "nat_gateway_public_ip_name" {
  description = "Name of the NAT Gateway public IP resource."
  type        = string
  default     = "pip-demo-natgw"
}

variable "nat_gateway_idle_timeout_in_minutes" {
  description = "Idle timeout in minutes for NAT Gateway."
  type        = number
  default     = 10
}

variable "vm_extension_name" {
  description = "Name of the VM custom script extension resource."
  type        = string
  default     = "install-node-nginx"
}

variable "vm_app_install_script_variant" {
  description = "Select which app install script to run via VM extension. Allowed values: simple, enhanced."
  type        = string
  default     = "enhanced"

  validation {
    condition     = contains(["simple", "enhanced"], var.vm_app_install_script_variant)
    error_message = "vm_app_install_script_variant must be either 'simple' or 'enhanced'."
  }
}

variable "appgw_gateway_ip_config_name" {
  description = "Name of Application Gateway gateway IP configuration."
  type        = string
  default     = "appgw-ip-config"
}

variable "appgw_frontend_ip_config_name" {
  description = "Name of Application Gateway frontend IP configuration."
  type        = string
  default     = "appgw-frontend-ip"
}

variable "appgw_frontend_port_name" {
  description = "Name of Application Gateway frontend port."
  type        = string
  default     = "frontend-port-80"
}

variable "appgw_backend_pool_name" {
  description = "Name of Application Gateway backend address pool."
  type        = string
  default     = "backendpool"
}

variable "appgw_http_setting_name" {
  description = "Name of Application Gateway backend HTTP setting."
  type        = string
  default     = "http-setting"
}

variable "appgw_http_listener_name" {
  description = "Name of Application Gateway HTTP listener."
  type        = string
  default     = "listener-http"
}

variable "appgw_routing_rule_name" {
  description = "Name of Application Gateway request routing rule."
  type        = string
  default     = "rule-http"
}

variable "vnet_address_space" {
  description = "Address space for the virtual network."
  type        = list(string)
  default     = ["10.10.0.0/16"]
}

variable "vm_subnet_cidr" {
  description = "Subnet CIDR for the VM workload subnet."
  type        = string
  default     = "10.10.1.0/24"
}

variable "bastion_subnet_cidr" {
  description = "Subnet CIDR for Azure Bastion subnet (must be named AzureBastionSubnet)."
  type        = string
  default     = "10.10.2.0/26"
}

variable "appgw_subnet_cidr" {
  description = "Subnet CIDR for Application Gateway subnet."
  type        = string
  default     = "10.10.3.0/24"
}

variable "admin_username" {
  description = "Admin username for the Linux VM."
  type        = string
  default     = "azureuser"
}

variable "admin_password" {
  description = "Admin password for Linux VM username/password login."
  type        = string
  sensitive   = true
}

variable "vm_size" {
  description = "Azure VM size."
  type        = string
  default     = "Standard_B2s"
}

variable "vm_private_ip" {
  description = "Static private IP assigned to the VM NIC."
  type        = string
  default     = "10.10.1.4"
}

variable "tags" {
  description = "Common tags applied to all resources."
  type        = map(string)
  default = {
    environment = "demo"
    project     = "ubuntu-vm-bastion-appgw"
  }
}
