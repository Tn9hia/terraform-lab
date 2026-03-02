terraform {
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.4"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }
}

locals {
  environment = terraform.workspace

  # Environment-specific configuration map
  env_configs = {
    default = { replicas = 1, log_level = "DEBUG",  debug = true,  color = "gray"   }
    dev     = { replicas = 1, log_level = "DEBUG",  debug = true,  color = "blue"   }
    staging = { replicas = 2, log_level = "INFO",   debug = false, color = "yellow" }
    prod    = { replicas = 5, log_level = "WARN",   debug = false, color = "red"    }
  }

  # Fall back to dev config for unknown workspaces
  config = lookup(local.env_configs, local.environment, local.env_configs["dev"])
}

resource "random_id" "env_id" {
  byte_length = 4

  # A different ID is generated per workspace (each has its own state)
  keepers = {
    workspace = terraform.workspace
  }
}

resource "local_file" "env_config" {
  content  = <<-EOT
    # Configuration for workspace: ${terraform.workspace}
    app_name=${var.app_name}
    environment=${local.environment}
    replicas=${local.config.replicas}
    log_level=${local.config.log_level}
    debug=${local.config.debug}
    color=${local.config.color}
    env_id=${random_id.env_id.hex}
    EOT
  filename = "${path.module}/output/${terraform.workspace}-config.txt"
}

resource "local_file" "workspace_info" {
  content  = <<-EOT
    Current Workspace: ${terraform.workspace}
    App Name: ${var.app_name}
    Replicas: ${local.config.replicas}
    Log Level: ${local.config.log_level}
    Debug Mode: ${local.config.debug}
    EOT
  filename = "${path.module}/output/workspace-info.txt"
}
