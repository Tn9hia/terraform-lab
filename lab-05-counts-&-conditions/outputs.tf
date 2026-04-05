output "created_files" {
  description = "Paths to all numbered files"
  value       = local_file.numbered[*].filename
}

output "extra_file_created" {
  description = "Whether the extra file was created"
  value       = var.enable_extra
}

output "extra_file_path" {
  description = "Path to the extra file (or 'Not created')"
  value       = var.enable_extra ? local_file.extra[0].filename : "Not created"
}

output "file_count" {
  description = "Number of numbered files created"
  value       = var.file_count
}

output "total_files" {
  description = "Total number of files including optional extra"
  value       = var.file_count + (var.enable_extra ? 1 : 0)
}
