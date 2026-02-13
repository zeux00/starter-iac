# Resource group for the main infrastructure components
resource "azurerm_resource_group" "main_resource_group" {
	name = local.main_resource_group_name
	location = var.azure_location
}