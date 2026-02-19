# Variable - Product Name
variable "product_name" {
	type = string
}

# Variable - Environment code
variable "environment_code" {
	type = string
}

# Variable - DNS zone name
variable "dns_zone_name" {
	type = string
}

# Variable - Azure Subscription ID
variable "azure_subscription_id" {
	type = string
}

# Variable - Azure location
variable "azure_location" {
	type = string
}

# Global configuration
terraform {
	required_providers {
		azurerm = {
			source  = "hashicorp/azurerm"
			version = "4.59.0"
		}
		http = {
			source = "hashicorp/http"
			version = "3.5.0"
		}
		github = {
			source = "integrations/github"
			version = "6.11.1"
		}
	}

	backend "azurerm" {}
}

# Provider Hashicorp Azure
provider "azurerm" {
	subscription_id = var.azure_subscription_id
	storage_use_azuread = true

	features {}
}

# Provider Github
provider "github" {}

# Azure Module
module "azure" {
	source = "./azure"

	product_name = var.product_name
	environment_code = var.environment_code
	dns_zone_name = var.dns_zone_name
	azure_subscription_id = var.azure_subscription_id
	azure_location = var.azure_location
}