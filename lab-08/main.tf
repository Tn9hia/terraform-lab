terraform {
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.4"
    }
  }
}

# Data source reads an EXISTING file (not managed by Terraform)
data "local_file" "source_data" {
  filename = var.source_file_path
}

locals {
  source_content = data.local_file.source_data.content
  line_count     = length(split("\n", trimspace(data.local_file.source_data.content)))
  file_hash      = data.local_file.source_data.content_md5
}

# Create a new resource that DEPENDS ON the data source
resource "local_file" "processed" {
  content  = <<-EOT
    # Processed Configuration
    # Source: ${var.source_file_path}
    # MD5: ${local.file_hash}
    # Lines: ${local.line_count}
    # Processed by Terraform data source chain

    ${local.source_content}
    EOT
  filename = "${path.module}/output/${var.output_prefix}-output.txt"
}

resource "local_file" "metadata" {
  content  = <<-EOT
    source_file=${var.source_file_path}
    content_md5=${local.file_hash}
    line_count=${local.line_count}
    output_file=${path.module}/output/${var.output_prefix}-output.txt
    EOT
  filename = "${path.module}/output/${var.output_prefix}-metadata.txt"
}
