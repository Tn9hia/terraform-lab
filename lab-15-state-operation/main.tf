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

resource "random_id" "app_id" {
  byte_length = 4
}

resource "random_pet" "worker_name" {
  count     = var.resource_count
  length    = 2
  separator = "-"
}

resource "local_file" "app_config" {
  content  = "app_name=${var.app_name}\napp_id=${random_id.app_id.hex}"
  filename = "${path.module}/output/app-config.txt"
}

resource "local_file" "worker_configs" {
  count    = var.resource_count
  content  = "worker_name=${random_pet.worker_name[count.index].id}\nworker_index=${count.index}\napp_id=${random_id.app_id.hex}"
  filename = "${path.module}/output/worker-${count.index}.txt"
}

resource "local_file" "state_info" {
  content  = <<-EOT
    # State Operations Demo
    app_id=${random_id.app_id.hex}
    workers=${var.resource_count}
    app_name=${var.app_name}
    note=Use terraform state commands to inspect and manipulate this state
    EOT
  filename = "${path.module}/output/state-info.txt"
}
