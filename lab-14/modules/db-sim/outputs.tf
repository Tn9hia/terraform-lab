output "db_id" {
  description = "Unique database identifier"
  value       = random_id.db_id.hex
}

output "db_endpoint" {
  description = "Database endpoint (uses network_id and app_id)"
  value       = "postgres://db-${random_id.db_id.hex}.net-${var.network_id}:5432/${var.db_name}"
}

output "config_file" {
  description = "Path to database config file"
  value       = local_file.db_config.filename
}
