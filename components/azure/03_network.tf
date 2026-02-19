# Public DNS Zone
resource "azurerm_dns_zone" "public_dns_zone" {
	name = var.dns_zone_name
	resource_group_name = azurerm_resource_group.main_resource_group.name
}

# DNS Record for Starter App
resource "azurerm_dns_cname_record" "starter_app_dns_record" {
	name = "starter-app"
	zone_name = azurerm_dns_zone.public_dns_zone.name
	resource_group_name = azurerm_resource_group.main_resource_group.name
	ttl = 300
		
	record = azurerm_cdn_frontdoor_endpoint.frontdoor_endpoint.host_name
}

# DNS TXT Record for Front Door Custom Domain Validation
resource "azurerm_dns_txt_record" "example" {
	name = join(".",["_dnsauth",azurerm_dns_cname_record.starter_app_dns_record.name])
	zone_name = azurerm_dns_zone.public_dns_zone.name
	resource_group_name = azurerm_resource_group.main_resource_group.name
	ttl = 3600

	record {
		value = azurerm_cdn_frontdoor_custom_domain.frontdoor_custom_domain.validation_token
	}
}