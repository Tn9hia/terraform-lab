terraform {
  required_providers {
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.4"
    }
  }
}

resource "random_id" "db_id" {
  byte_length = 4
}

resource "random_password" "db_password" {
  length  = 16
  special = false
}

resource "local_file" "db_config" {
  content  = <<-EOT
    # Database Simulation Config
    # Module: db-sim
    # Depends on: network-sim (network_id) and app-sim (app_id)
    environment=${var.env}
    db_name=${var.db_name}
    db_id=${random_id.db_id.hex}
    app_id=${var.app_id}
    network_id=${var.network_id}
    host=db-${random_id.db_id.hex}.${var.env}.local
    port=5432
    EOT
  filename = "${var.output_dir}/${var.env}-db.cfg"
}
