# Front Door Profile
resource "azurerm_cdn_frontdoor_profile" "frontdoor_profile" {
	name = local.front_door_profile_name
	resource_group_name = azurerm_resource_group.main_resource_group.name
	sku_name = "Standard_AzureFrontDoor"
}

# Front Door Endpoint
resource "azurerm_cdn_frontdoor_endpoint" "frontdoor_endpoint" {
	name = local.front_door_endpoint_name
	cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.frontdoor_profile.id
}

# Front Door Origin Group
resource "azurerm_cdn_frontdoor_origin_group" "frontend_origin_group" {
	name = local.front_door_origin_group_name
	cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.frontdoor_profile.id
	load_balancing {}
}

# Front Door Origin
resource "azurerm_cdn_frontdoor_origin" "frontend_origin" {
	name = local.front_door_origin_name
	cdn_frontdoor_origin_group_id = azurerm_cdn_frontdoor_origin_group.frontend_origin_group.id
	host_name = azurerm_storage_account.frontend_storage_account.primary_web_host
	origin_host_header = azurerm_storage_account.frontend_storage_account.primary_web_host
	certificate_name_check_enabled = true
}

# Front Door Frontend route
resource "azurerm_cdn_frontdoor_route" "frontend_route" {
	name = "frontend-route"
	cdn_frontdoor_endpoint_id = azurerm_cdn_frontdoor_endpoint.frontdoor_endpoint.id
	cdn_frontdoor_origin_group_id = azurerm_cdn_frontdoor_origin_group.frontend_origin_group.id
	cdn_frontdoor_origin_ids = [azurerm_cdn_frontdoor_origin.frontend_origin.id]
	enabled = true

	forwarding_protocol = "HttpsOnly"
	https_redirect_enabled = true
	patterns_to_match = ["/*"]
	supported_protocols = ["Http","Https"]

	cdn_frontdoor_rule_set_ids = [azurerm_cdn_frontdoor_rule_set.frontdoor_rule_set_frontend.id]

	cache {
		query_string_caching_behavior = "IgnoreQueryString"
		compression_enabled = true
		content_types_to_compress = ["text/html","text/css","application/javascript","application/json","image/svg+xml"]
	}
}

# Front Door Rule Set for SPA routing
resource "azurerm_cdn_frontdoor_rule_set" "frontdoor_rule_set_frontend" {
	name = "FrontendRuleSet"
	cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.frontdoor_profile.id
}

# Front Door Rule for SPA routing on Frontend
resource "azurerm_cdn_frontdoor_rule" "frontdoor_rule_frontend_spa_routing" {
	name = "FrontendSPARoutingRule"
	cdn_frontdoor_rule_set_id = azurerm_cdn_frontdoor_rule_set.frontdoor_rule_set_frontend.id
	order = 1
	behavior_on_match = "Continue"

	conditions {
		url_file_extension_condition {
			operator = "LessThan"
			match_values = ["1"]
		}
	}

	actions {
		url_rewrite_action {
			source_pattern = "/"
			destination = "/index.html"
			preserve_unmatched_path = false
		}
	}
}

# Front Door Cache Purge Trigger
resource "terraform_data" "frontdoor_cache_purge_trigger" {
	input = "frontdoor-cache-purge-trigger"

	lifecycle {
		action_trigger {
			events  = [after_update]
			actions = [action.azurerm_cdn_front_door_cache_purge.frontdoor_cache_purge]
		}
	}
}

# Front Door Cache Purge
action "azurerm_cdn_front_door_cache_purge" "frontdoor_cache_purge" {
	config {
		front_door_endpoint_id = azurerm_cdn_frontdoor_endpoint.frontdoor_endpoint.id
		content_paths = ["/index.html"]
	}	
}