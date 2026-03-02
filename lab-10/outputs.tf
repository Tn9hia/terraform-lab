output "task_name" {
  description = "Name of the provisioner task"
  value       = var.task_name
}

output "run_tag" {
  description = "Current run tag"
  value       = var.run_tag
}

output "timestamp_file" {
  description = "Path to the timestamp output file"
  value       = "${path.module}/output/timestamp.txt"
}
