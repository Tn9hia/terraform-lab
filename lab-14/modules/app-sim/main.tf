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

resource "random_id" "app_id" {
  byte_length = 4
}

resource "local_file" "app_config" {
  content  = <<-EOT
    # Application Simulation Config
    # Module: app-sim
    # Depends on: network-sim (network_id passed as input)
    environment=${var.env}
    app_name=${var.app_name}
    app_id=${random_id.app_id.hex}
    network_id=${var.network_id}
    port=8080
    replicas=2
    EOT
  filename = "${var.output_dir}/${var.env}-app.cfg"
}

resource "local_file" "app_env" {
  content  = <<-EOT
    APP_NAME=${var.app_name}
    APP_ID=${random_id.app_id.hex}
    ENV=${var.env}
    NETWORK_ID=${var.network_id}
    EOT
  filename = "${var.output_dir}/${var.env}-app-env.cfg"
}
