output "network_id" {
  description = "Network ID from network module"
  value       = module.network.network_id
}

output "app_connection" {
  description = "App connection string (chains through network_id)"
  value       = module.app.connection_string
}

output "db_endpoint" {
  description = "DB endpoint (chains through both network_id and app_id)"
  value       = module.db.db_endpoint
}

output "architecture_file" {
  description = "Path to the architecture summary file"
  value       = local_file.architecture.filename
}
