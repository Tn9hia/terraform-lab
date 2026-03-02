output "app_id" {
  description = "Computed application ID from locals"
  value       = local.app_id
}

output "is_production" {
  description = "Whether environment is production"
  value       = local.is_production
}

output "effective_replicas" {
  description = "Replica count after conditional logic"
  value       = local.effective_replicas
}

output "log_level" {
  description = "Computed log level"
  value       = local.log_level
}

output "full_name" {
  description = "Formatted full application name"
  value       = local.full_name
}

output "random_suffix" {
  description = "Random suffix hex value"
  value       = random_id.suffix.hex
}
