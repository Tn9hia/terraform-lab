output "server_id_hex" {
  description = "Server ID as hexadecimal"
  value       = random_id.server_id.hex
}

output "server_id_b64" {
  description = "Server ID as base64"
  value       = random_id.server_id.b64_std
}

output "username" {
  description = "Generated username"
  value       = random_string.username.result
}

output "db_password" {
  description = "Generated database password (sensitive)"
  value       = random_password.db_password.result
  sensitive   = true
}

output "server_name" {
  description = "Memorable server name"
  value       = random_pet.server_name.id
}

output "selected_zones" {
  description = "Randomly selected deployment zones"
  value       = random_shuffle.zone_selection.result
}
