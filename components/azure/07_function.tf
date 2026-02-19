# Service Plan for Azure Function
resource "azurerm_service_plan" "service_plan" {
	name = local.service_plan_name
	resource_group_name = azurerm_resource_group.main_resource_group.name
	location = azurerm_resource_group.main_resource_group.location
	os_type = "Linux"
	sku_name = "FC1"
}

# Function App for backend
resource "azurerm_function_app_flex_consumption" "backend_function_app" {
	name = local.function_app_backend_name
	resource_group_name = azurerm_resource_group.main_resource_group.name
	location = azurerm_resource_group.main_resource_group.location

	depends_on = [azurerm_storage_blob.backend_upload]

	storage_container_type = "blobContainer"
	storage_container_endpoint = "${azurerm_storage_account.frontend_storage_account.primary_blob_endpoint}${azurerm_storage_container.backend_container.name}"
	
	storage_authentication_type = "UserAssignedIdentity"
	storage_user_assigned_identity_id = azurerm_user_assigned_identity.backend_managed_identity.id

	runtime_name = "node"
	runtime_version = "24"
	maximum_instance_count = 1
	instance_memory_in_mb = 512
	service_plan_id = azurerm_service_plan.service_plan.id
	webdeploy_publish_basic_authentication_enabled = false

	identity {
		type = "UserAssigned"
		identity_ids = [azurerm_user_assigned_identity.backend_managed_identity.id]
	}

	site_config {
		application_insights_connection_string = azurerm_application_insights.application_insights.connection_string
		application_insights_key = azurerm_application_insights.application_insights.instrumentation_key

		ip_restriction {
			name = "AllowFrontDoorOnly"
			service_tag = "AzureFrontDoor.Backend"
			action = "Allow"
			priority = 100

			headers {
				x_azure_fdid = [azurerm_cdn_frontdoor_profile.frontdoor_profile.resource_guid]
			}
		}

		ip_restriction {
			name = "DenyAll"
			action = "Deny"
			ip_address = "0.0.0.0/0"
			priority = 200
		}
	}

	app_settings = {
		"AzureWebJobsStorage__accountName" = azurerm_storage_account.frontend_storage_account.name
		"AzureWebJobsStorage__clientId" = azurerm_user_assigned_identity.backend_managed_identity.client_id
		"AzureWebJobsStorage__credential" = "managedidentity"
		"WEBSITE_ENABLE_SYNC_UPDATE_SITE" = "true"
		"WEBSITE_RUN_FROM_PACKAGE" = "1"
		"WEBSITE_RUN_FROM_PACKAGE_BLOB_MI_RESOURCE_ID" = azurerm_user_assigned_identity.backend_managed_identity.id
		"DEPLOYMENT_HASH" = local_file.backend_zip.content_md5
	}
}