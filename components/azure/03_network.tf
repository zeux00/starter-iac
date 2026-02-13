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