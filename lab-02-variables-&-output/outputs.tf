output "project_name" {
  description = "The project name"
  value       = var.project_name
}

output "instance_count" {
  description = "Number of instances"
  value       = var.instance_count
}

output "logging_enabled" {
  description = "Whether logging is enabled"
  value       = var.enable_logging
}

output "ports" {
  description = "Allowed ports list"
  value       = var.allowed_ports
}

output "tags" {
  description = "Resource tags map"
  value       = var.tags
}

output "created_files" {
  description = "Paths to all created config files"
  value = [
    local_file.project_config.filename,
    local_file.ports_config.filename,
    local_file.tags_config.filename,
    local_file.summary.filename,
  ]
}
