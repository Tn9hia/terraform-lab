terraform {
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.4"
    }
  }
}

resource "local_file" "project_config" {
  content  = "Project: ${var.project_name}\nInstances: ${var.instance_count}\nLogging Enabled: ${var.enable_logging}"
  filename = "${path.module}/output/project-config.txt"
}

resource "local_file" "ports_config" {
  content  = "Allowed Ports:\n${join("\n", [for p in var.allowed_ports : "  - port ${p}"])}"
  filename = "${path.module}/output/ports-config.txt"
}

resource "local_file" "tags_config" {
  content  = "Resource Tags:\n${join("\n", [for k, v in var.tags : "  ${k} = ${v}"])}"
  filename = "${path.module}/output/tags-config.txt"
}

resource "local_file" "summary" {
  content = <<-EOT
    ===== Project Summary =====
    Name:     ${var.project_name}
    Instances: ${var.instance_count}
    Logging:  ${var.enable_logging}
    Ports:    ${join(", ", [for p in var.allowed_ports : tostring(p)])}
    Tags:     ${length(var.tags)} tag(s) defined
    EOT
  filename = "${path.module}/output/summary.txt"
}
