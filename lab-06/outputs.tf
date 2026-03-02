output "config_file_paths" {
  description = "Map of service name to config file path"
  value       = { for k, v in local_file.configs : k => v.filename }
}

output "env_marker_paths" {
  description = "Map of environment to marker file path"
  value       = { for k, v in local_file.env_markers : k => v.filename }
}

output "config_keys" {
  description = "List of configured services"
  value       = keys(var.config_files)
}

output "environments" {
  description = "List of configured environments"
  value       = tolist(var.environments)
}
