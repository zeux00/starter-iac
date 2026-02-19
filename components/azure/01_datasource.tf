# Current user information
data "azurerm_client_config" "current" {}

# GitHub - Frontend release information
data "github_release" "frontend_release" {
	repository = "starter-frontend"
	owner = "zeux00"
	retrieve_by = "latest"
}

# GitHub - Backend release information
data "github_release" "backend_release" {
	repository = "starter-backend"
	owner = "zeux00"
	retrieve_by = "latest"
}

# GitHub release for frontend
data "http" "frontend_release" {
	url = [for a in data.github_release.frontend_release.assets : a.url if a.name == "starter-frontend.zip"][0]
	
	request_headers = {
		Accept = "application/octet-stream"
	}
}

# GitHub release for backend
data "http" "backend_release" {
	url = [for a in data.github_release.backend_release.assets : a.url if a.name == "starter-backend.zip"][0]
	
	request_headers = {
		Accept = "application/octet-stream"
	}
}

# Frontend local zip file
resource "local_file" "frontend_zip" {
	content_base64 = data.http.frontend_release.response_body_base64
	filename = "${path.module}/files/starter-frontend.zip"
}

# Backend local zip file
resource "local_file" "backend_zip" {
	content_base64 = data.http.backend_release.response_body_base64
	filename = "${path.module}/files/starter-backend.zip"
}

# Frontend artifact decompression
resource "null_resource" "unzipped_frontend_artifact" {
	provisioner "local-exec" {
		command = "unzip -o ${path.module}/files/starter-frontend.zip -d ${path.module}/files/frontend"
	}

	depends_on = [local_file.frontend_zip]

	triggers = {
		zip_hash = local_file.frontend_zip.content_md5
	}
}