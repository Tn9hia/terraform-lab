output "app_id" {
  description = "Unique application identifier"
  value       = random_id.app_id.hex
}

output "app_name" {
  description = "Application name"
  value       = var.app_name
}

output "config_file" {
  description = "Path to app config file"
  value       = local_file.app_config.filename
}

output "connection_string" {
  description = "App connection string (uses network_id from network module)"
  value       = "app://${var.app_name}-${random_id.app_id.hex}.net-${var.network_id}"
}
