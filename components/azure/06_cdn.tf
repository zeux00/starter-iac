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

# Front Door Custom Domain
resource "azurerm_cdn_frontdoor_custom_domain" "frontdoor_custom_domain" {
	name = local.front_door_custom_domain_name
	cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.frontdoor_profile.id
	dns_zone_id = azurerm_dns_zone.public_dns_zone.id
	host_name = "${azurerm_dns_cname_record.starter_app_dns_record.name}.${azurerm_dns_cname_record.starter_app_dns_record.zone_name}"

	tls {
		certificate_type = "ManagedCertificate"
	}
}

# Front Door Custom Domain association to routes
resource "azurerm_cdn_frontdoor_custom_domain_association" "example" {
	cdn_frontdoor_custom_domain_id = azurerm_cdn_frontdoor_custom_domain.frontdoor_custom_domain.id
	cdn_frontdoor_route_ids = [azurerm_cdn_frontdoor_route.frontend_route.id,azurerm_cdn_frontdoor_route.backend_route.id]
}

# Front Door Origin Group for frontend
resource "azurerm_cdn_frontdoor_origin_group" "frontend_origin_group" {
	name = local.front_door_frontend_origin_group_name
	cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.frontdoor_profile.id
	load_balancing {}
}

# Front Door Origin for frontend
resource "azurerm_cdn_frontdoor_origin" "frontend_origin" {
	name = local.front_door_frontend_origin_name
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

	depends_on = [azurerm_cdn_frontdoor_origin_group.frontend_origin_group,azurerm_cdn_frontdoor_origin.frontend_origin]

	forwarding_protocol = "HttpsOnly"
	https_redirect_enabled = true
	patterns_to_match = ["/*"]
	supported_protocols = ["Http","Https"]

	cdn_frontdoor_rule_set_ids = [azurerm_cdn_frontdoor_rule_set.frontdoor_rule_set_frontend.id]
	cdn_frontdoor_custom_domain_ids = [azurerm_cdn_frontdoor_custom_domain.frontdoor_custom_domain.id]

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

# Front Door Rule for security headers on Frontend
resource "azurerm_cdn_frontdoor_rule" "frontdoor_rule_frontend_security_headers" {
	name = "FrontendSecurityHeadersRule"
	cdn_frontdoor_rule_set_id = azurerm_cdn_frontdoor_rule_set.frontdoor_rule_set_frontend.id
	order = 2
	behavior_on_match = "Continue"

	actions {
		response_header_action {
			header_action = "Overwrite"
			header_name = "Strict-Transport-Security"
			value = "max-age=31536000; includeSubDomains"
		}

		response_header_action {
			header_action = "Overwrite"
			header_name = "X-Frame-Options"
			value = "DENY"
		}

		response_header_action {
			header_action = "Overwrite"
			header_name = "X-Content-Type-Options"
			value = "nosniff"
		}

		response_header_action {
			header_action = "Overwrite"
			header_name = "Referrer-Policy"
			value = "strict-origin-when-cross-origin"
		}

		response_header_action {
			header_action = "Overwrite"
			header_name = "Content-Security-Policy"
			value = "form-action 'self'; default-src 'self'; frame-src 'self' https://*.firebaseapp.com https://*.firebaseauth.com; img-src 'self' data:; connect-src 'self' https://*.googleapis.com https://*.firebaseio.com https://*.firebaseauth.com; script-src 'self' https://apis.google.com https://www.gstatic.com https://*.firebaseapp.com; style-src 'self' 'unsafe-inline'; font-src 'self'; object-src 'none';"
		}
	}
}

# Front Door Rule for additional security headers on Frontend
resource "azurerm_cdn_frontdoor_rule" "frontdoor_rule_frontend_additional_security_headers" {
	name = "FrontendAdditionalSecurityHeadersRule"
	cdn_frontdoor_rule_set_id = azurerm_cdn_frontdoor_rule_set.frontdoor_rule_set_frontend.id
	order = 3
	behavior_on_match = "Continue"

	actions {
		response_header_action {
			header_action = "Overwrite"
			header_name = "X-Robots-Tag"
			value = "noindex,nofollow"
		}

		response_header_action {
			header_action = "Overwrite"
			header_name = "Permissions-Policy"
			value = "geolocation=(self), microphone=(self), camera=(self)"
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

# Front Door Origin Group for backend
resource "azurerm_cdn_frontdoor_origin_group" "backend_origin_group" {
	name = local.front_door_backend_origin_group_name
	cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.frontdoor_profile.id

	load_balancing {}
}

# Front Door Origin for backend
resource "azurerm_cdn_frontdoor_origin" "backend_origin" {
	name = local.front_door_backend_origin_name
	cdn_frontdoor_origin_group_id = azurerm_cdn_frontdoor_origin_group.backend_origin_group.id
	host_name = azurerm_function_app_flex_consumption.backend_function_app.default_hostname
	origin_host_header = azurerm_function_app_flex_consumption.backend_function_app.default_hostname
	certificate_name_check_enabled = true
}

# Front Door Backend route
resource "azurerm_cdn_frontdoor_route" "backend_route" {
	name = "backend-route"
	cdn_frontdoor_endpoint_id = azurerm_cdn_frontdoor_endpoint.frontdoor_endpoint.id
	cdn_frontdoor_origin_group_id = azurerm_cdn_frontdoor_origin_group.backend_origin_group.id
	cdn_frontdoor_origin_ids = [azurerm_cdn_frontdoor_origin.backend_origin.id]
	enabled = true

	cdn_frontdoor_custom_domain_ids = [azurerm_cdn_frontdoor_custom_domain.frontdoor_custom_domain.id]

	depends_on = [azurerm_cdn_frontdoor_origin_group.backend_origin_group,azurerm_cdn_frontdoor_origin.backend_origin]

	forwarding_protocol = "HttpsOnly"
	https_redirect_enabled = true
	patterns_to_match = ["/api/*"]
	supported_protocols = ["Http","Https"]
}