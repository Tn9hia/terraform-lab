terraform {
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.4"
    }
  }
}

resource "local_file" "bundle_files" {
  for_each = var.files
  content  = "# Bundle: ${var.prefix}\n# File: ${each.key}\n# Managed by Terraform module\n\n${each.value}"
  filename = "${var.output_dir}/${var.prefix}-${each.key}.txt"
}
