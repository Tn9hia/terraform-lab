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
  app_id             = "${var.app_name}-${var.environment}"
  config_path        = "${path.module}/output"
  is_production      = var.environment == "production"
  effective_replicas = local.is_production ? var.replica_count * 2 : var.replica_count
  log_level          = var.enable_debug ? "DEBUG" : "INFO"
  full_name          = format("%s (%s)", var.app_name, upper(var.environment))
  instance_tags = {
    app         = var.app_name
    environment = var.environment
    replicas    = tostring(local.effective_replicas)
    managed_by  = "terraform"
  }
}

resource "random_id" "suffix" {
  byte_length = 4
}

resource "local_file" "app_config" {
  content  = <<-EOT
    # Application Configuration
    app_id=${local.app_id}-${random_id.suffix.hex}
    name=${var.app_name}
    environment=${var.environment}
    replicas=${local.effective_replicas}
    log_level=${local.log_level}
    EOT
  filename = "${local.config_path}/app-config.txt"
}

resource "local_file" "env_info" {
  content  = <<-EOT
    # Environment Information
    full_name=${local.full_name}
    is_production=${local.is_production}
    effective_replicas=${local.effective_replicas}
    note=${local.is_production ? "PRODUCTION: replicas doubled!" : "Non-production: standard replicas"}
    EOT
  filename = "${local.config_path}/env-info.txt"
}

resource "local_file" "locals_demo" {
  content  = <<-EOT
    # Locals Block Demo
    # This file shows all computed local values

    app_id             = ${local.app_id}
    is_production      = ${local.is_production}
    effective_replicas = ${local.effective_replicas}
    log_level          = ${local.log_level}
    full_name          = ${local.full_name}
    random_suffix      = ${random_id.suffix.hex}
    EOT
  filename = "${local.config_path}/locals-demo.txt"
}
