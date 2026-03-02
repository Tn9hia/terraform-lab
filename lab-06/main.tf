terraform {
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.4"
    }
  }
}

# for_each with map(string) — each.key is service name, each.value is config content
resource "local_file" "configs" {
  for_each = var.config_files
  content  = "# ${each.key} service configuration\n# Managed by Terraform\n\n${each.value}"
  filename = "${path.module}/output/config-${each.key}.txt"
}

# for_each with toset() — each.key equals each.value for sets
resource "local_file" "env_markers" {
  for_each = var.environments
  content  = "Environment: ${each.key}\nStatus: active\nManaged by: Terraform"
  filename = "${path.module}/output/env-${each.key}.txt"
}

# Summary registry listing all created files
resource "local_file" "registry" {
  content  = <<-EOT
    Service Configuration Registry
    ===============================
    Services (${length(var.config_files)}):
    ${join("\n", [for k in sort(keys(var.config_files)) : "  - config-${k}.txt"])}

    Environments (${length(var.environments)}):
    ${join("\n", [for e in sort(tolist(var.environments)) : "  - env-${e}.txt"])}
    EOT
  filename = "${path.module}/output/registry.txt"
  depends_on = [local_file.configs, local_file.env_markers]
}
