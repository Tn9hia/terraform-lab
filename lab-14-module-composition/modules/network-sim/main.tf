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

resource "random_id" "network_id" {
  byte_length = 4
}

resource "local_file" "network_config" {
  content  = <<-EOT
    # Network Simulation Config
    # Module: network-sim
    environment=${var.env}
    network_id=${random_id.network_id.hex}
    vpc_cidr=${var.vpc_cidr}
    subnet_cidr=10.0.1.0/24
    gateway=10.0.0.1
    EOT
  filename = "${var.output_dir}/${var.env}-network.cfg"
}

resource "local_file" "vpc_config" {
  content  = <<-EOT
    # VPC Configuration
    vpc_id=vpc-${random_id.network_id.hex}
    cidr=${var.vpc_cidr}
    env=${var.env}
    EOT
  filename = "${var.output_dir}/${var.env}-vpc.cfg"
}
