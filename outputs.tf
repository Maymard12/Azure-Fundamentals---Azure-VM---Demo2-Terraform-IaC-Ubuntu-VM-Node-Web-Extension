output "resource_group_name" {
  description = "Resource group containing all deployed resources."
  value       = azurerm_resource_group.rg.name
}

output "vm_name" {
  description = "Ubuntu VM name."
  value       = azurerm_linux_virtual_machine.vm.name
}

output "vm_private_ip" {
  description = "Private IP of the Ubuntu VM."
  value       = azurerm_network_interface.vm.private_ip_address
}

output "bastion_name" {
  description = "Azure Bastion host name."
  value       = azurerm_bastion_host.bastion.name
}

output "app_gateway_public_ip" {
  description = "Public IP address of the Application Gateway."
  value       = azurerm_public_ip.appgw.ip_address
}

output "application_url" {
  description = "HTTP URL exposed by Application Gateway."
  value       = "http://${azurerm_public_ip.appgw.ip_address}"
}

output "nat_gateway_public_ip" {
  description = "Public IP used by NAT Gateway for VM outbound internet access."
  value       = azurerm_public_ip.natgw.ip_address
}
