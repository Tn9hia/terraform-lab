output "config_version" {
  description = "Current configuration version"
  value       = var.config_version
}

output "base_config_path" {
  description = "Path to the base config file"
  value       = local_file.base_config.filename
}

output "app_config_path" {
  description = "Path to the app config file"
  value       = local_file.app_config.filename
}

output "stable_config_path" {
  description = "Path to the stable config (ignores changes)"
  value       = local_file.stable_config.filename
}
