# Local variables
locals {
	cloud_provider_name = "AZ"
	product_name = var.product_name

	main_resource_group_name = "rg-${lower(local.cloud_provider_name)}-${lower(local.product_name)}-${lower(var.environment_code)}-main"

	frontend_storage_name = "sto${lower(local.cloud_provider_name)}${lower(replace(local.product_name,"-",""))}${lower(var.environment_code)}main"

	front_door_profile_name = "fdp-${lower(local.cloud_provider_name)}-${lower(local.product_name)}-${lower(var.environment_code)}-main"
	front_door_endpoint_name = "fde-${lower(local.cloud_provider_name)}-${lower(local.product_name)}-${lower(var.environment_code)}-main"
	front_door_custom_domain_name = "fdcd-${lower(local.cloud_provider_name)}-${lower(local.product_name)}-${lower(var.environment_code)}-main"
	front_door_frontend_origin_group_name = "fdog-${lower(local.cloud_provider_name)}-${lower(local.product_name)}-${lower(var.environment_code)}-frontend"
	front_door_frontend_origin_name = "fdo-${lower(local.cloud_provider_name)}-${lower(local.product_name)}-${lower(var.environment_code)}-frontend"
	front_door_backend_origin_group_name = "fdog-${lower(local.cloud_provider_name)}-${lower(local.product_name)}-${lower(var.environment_code)}-backend"
	front_door_backend_origin_name = "fdo-${lower(local.cloud_provider_name)}-${lower(local.product_name)}-${lower(var.environment_code)}-backend"

	backend_managed_identity_name = "mi-${lower(local.cloud_provider_name)}-${lower(local.product_name)}-${lower(var.environment_code)}-backend"

	service_plan_name = "sp-${lower(local.cloud_provider_name)}-${lower(local.product_name)}-${lower(var.environment_code)}-main"
	function_app_backend_name = "func-${lower(local.cloud_provider_name)}-${lower(local.product_name)}-${lower(var.environment_code)}-backend"

	application_insights_name = "ais-${lower(local.cloud_provider_name)}-${lower(local.product_name)}-${lower(var.environment_code)}-main"
}