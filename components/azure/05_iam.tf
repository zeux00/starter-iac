# Managed identity for Backend
resource "azurerm_user_assigned_identity" "backend_managed_identity" {
	name = local.backend_managed_identity_name
	resource_group_name = azurerm_resource_group.main_resource_group.name
	location = azurerm_resource_group.main_resource_group.location
}

# Managed identity role assignment for Storage Blob Data Owner
resource "azurerm_role_assignment" "backend_storage_blob_owner" {
	scope = azurerm_storage_account.frontend_storage_account.id
	role_definition_name = "Storage Blob Data Owner"
	principal_id = azurerm_user_assigned_identity.backend_managed_identity.principal_id
}

# Managed identity role assignment for Storage Blob Data Owner to current user
resource "azurerm_role_assignment" "current_user_storage_blob_owner" {
	scope = azurerm_storage_account.frontend_storage_account.id
	role_definition_name = "Storage Blob Data Owner"
	principal_id = data.azurerm_client_config.current.object_id
}

# Managed identity role assignment for Storage Blob Data Owner
resource "azurerm_role_assignment" "backend_storage_blob_container_owner" {
	scope = azurerm_storage_container.backend_container.id
	role_definition_name = "Storage Blob Data Owner"
	principal_id = azurerm_user_assigned_identity.backend_managed_identity.principal_id
}