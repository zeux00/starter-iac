resource "azurerm_application_insights" "application_insights" {
	name = local.application_insights_name
	resource_group_name = azurerm_resource_group.main_resource_group.name
	location = azurerm_resource_group.main_resource_group.location
	application_type = "Node.JS"
}