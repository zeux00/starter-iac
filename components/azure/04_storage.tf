# Storage Account for frontend
resource "azurerm_storage_account" "frontend_storage_account" {
	name = local.frontend_storage_name
	resource_group_name = azurerm_resource_group.main_resource_group.name
	location = azurerm_resource_group.main_resource_group.location
	account_tier = "Standard"
	account_replication_type = "LRS"
	shared_access_key_enabled = true
	default_to_oauth_authentication = true
}

# Storage Account Static Website
resource "azurerm_storage_account_static_website" "frontend_static_website" {
	storage_account_id = azurerm_storage_account.frontend_storage_account.id

	index_document = "index.html"
}

# Storage Account Container for backend artifacts
resource "azurerm_storage_container" "backend_container" {
	name = "backend"
	storage_account_id = azurerm_storage_account.frontend_storage_account.id
	container_access_type = "private"

}

# Frontend files upload
resource "azurerm_storage_blob" "frontend_upload" {
	for_each = fileset("${path.module}/files/frontend","**/*")

	depends_on = [null_resource.unzipped_frontend_artifact,azurerm_storage_account_static_website.frontend_static_website,azurerm_role_assignment.current_user_storage_blob_owner]

	name = each.value
	storage_account_name = azurerm_storage_account.frontend_storage_account.name
	storage_container_name = "$web"
	type = "Block"
	source = "${path.module}/files/frontend/${each.value}"
	content_type = lookup({
			"html" = "text/html",
			"css" = "text/css",
			"js" = "application/javascript",
			"png" = "image/png",
			"jpg" = "image/jpeg",
			"jpeg" = "image/jpeg",
			"gif" = "image/gif",
			"svg" = "image/svg+xml"
		},reverse(split(".",each.value))[0],"text/plain")

	metadata = {
		"deployment" = local_file.frontend_zip.content_md5
	}
}

# Backend file upload
resource "azurerm_storage_blob" "backend_upload" {
	depends_on = [azurerm_storage_account.frontend_storage_account,local_file.backend_zip,azurerm_role_assignment.current_user_storage_blob_owner]

	name = "released-package.zip"
	storage_account_name = azurerm_storage_account.frontend_storage_account.name
	storage_container_name = azurerm_storage_container.backend_container.name
	type = "Block"
	source = "${path.module}/files/starter-backend.zip"

	metadata = {
		"deployment" = local_file.backend_zip.content_md5
	}
}