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

resource "local_file" "task_config" {
  content  = "task_name=${var.task_name}\nrun_tag=${var.run_tag}"
  filename = "${path.module}/output/task-config.txt"
}

# null_resource with local-exec provisioner writes timestamp to file
resource "null_resource" "timestamp_writer" {
  # Changing any trigger value forces this resource to be replaced
  # which re-runs the provisioners
  triggers = {
    task_name = var.task_name
    run_tag   = var.run_tag
  }

  provisioner "local-exec" {
    command = <<-SCRIPT
      mkdir -p "${path.module}/output"
      echo "Task: ${var.task_name}" > "${path.module}/output/timestamp.txt"
      echo "Run Tag: ${var.run_tag}" >> "${path.module}/output/timestamp.txt"
      echo "Timestamp: $(date)" >> "${path.module}/output/timestamp.txt"
      echo "UTC Time: $(date -u +%Y-%m-%dT%H:%M:%SZ)" >> "${path.module}/output/timestamp.txt"
      echo "Provisioner completed successfully" >> "${path.module}/output/timestamp.txt"
    SCRIPT
  }

  depends_on = [local_file.task_config]
}

# A static task that only runs once (triggers don't change)
resource "null_resource" "static_task" {
  triggers = {
    task_id = var.task_name
  }

  provisioner "local-exec" {
    command = "echo 'Static task for: ${var.task_name}' > '${path.module}/output/static-task.txt'"
  }
}
