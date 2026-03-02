output "app_files" {
  description = "File paths from the app bundle"
  value       = module.app_bundle.file_paths
}

output "infra_files" {
  description = "File paths from the infra bundle"
  value       = module.infra_bundle.file_paths
}

output "app_file_count" {
  description = "Number of files in app bundle"
  value       = module.app_bundle.file_count
}

output "infra_file_count" {
  description = "Number of files in infra bundle"
  value       = module.infra_bundle.file_count
}
