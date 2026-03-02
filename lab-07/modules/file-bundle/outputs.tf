output "file_paths" {
  description = "Map of file name to full path"
  value       = { for k, v in local_file.bundle_files : k => v.filename }
}

output "file_count" {
  description = "Number of files in this bundle"
  value       = length(local_file.bundle_files)
}

output "prefix" {
  description = "The prefix used for this bundle"
  value       = var.prefix
}
