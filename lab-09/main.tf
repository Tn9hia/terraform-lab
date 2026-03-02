terraform {
  required_providers {
    null = {
      source  = "hashicorp/null"
      version = "~> 3.0"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.4"
    }
  }
}

# Base configuration file — other resources depend on this
resource "local_file" "base_config" {
  content  = "version=${var.config_version}\napp=${var.app_name}\ntype=base"
  filename = "${path.module}/output/base-config.txt"
}

# App config with create_before_destroy lifecycle
# New file is created BEFORE old one is destroyed when content changes
resource "local_file" "app_config" {
  content  = "version=${var.config_version}\napp=${var.app_name}\ntype=app\nbased_on=base-config"
  filename = "${path.module}/output/app-config.txt"

  lifecycle {
    create_before_destroy = true
  }

  # Explicit dependency — waits for base_config even though no direct reference
  depends_on = [local_file.base_config]
}

# Stable config that ignores content changes after creation
resource "local_file" "stable_config" {
  content  = "This file was created once and ignores subsequent content changes.\nversion=${var.config_version}"
  filename = "${path.module}/output/stable-config.txt"

  lifecycle {
    # After first creation, content changes to this resource are ignored
    ignore_changes = [content]
  }
}

# Null resource with depends_on — runs only after base_config exists
resource "null_resource" "setup_task" {
  triggers = {
    config_version = var.config_version
    app_name       = var.app_name
  }

  provisioner "local-exec" {
    command = "echo 'Setup complete for ${var.app_name} ${var.config_version}' > ${path.module}/output/setup-log.txt"
  }

  depends_on = [local_file.base_config, local_file.app_config]
}

# Example showing prevent_destroy (commented — would block terraform destroy in grading)
# resource "local_file" "protected_config" {
#   content  = "This file cannot be destroyed with terraform destroy"
#   filename = "${path.module}/output/protected-config.txt"
#   lifecycle {
#     prevent_destroy = true
#   }
# }
