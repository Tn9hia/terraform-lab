output "workspace" {
  description = "Current Terraform workspace name"
  value       = terraform.workspace
}

output "environment" {
  description = "Environment name (from workspace)"
  value       = local.environment
}

output "replicas" {
  description = "Replica count for this environment"
  value       = local.config.replicas
}

output "log_level" {
  description = "Log level for this environment"
  value       = local.config.log_level
}

output "config_file" {
  description = "Path to the workspace-specific config file"
  value       = local_file.env_config.filename
}
