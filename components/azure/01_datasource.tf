# GitHub release for frontend
data "http" "frontend_release" {
	url = "https://github.com/zeux00/starter-frontend/releases/download/0.0.1-260210160324/starter-frontend.zip"
	
	request_headers = {
		Accept = "application/octet-stream"
	}
}

# GitHub release for backend
data "http" "backend_release" {
	url = "https://github.com/zeux00/starter-backend/releases/download/0.0.2-260211103702/starter-backend.zip"
	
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