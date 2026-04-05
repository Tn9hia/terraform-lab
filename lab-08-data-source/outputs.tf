output "source_content" {
  description = "Content read from the data source file"
  value       = data.local_file.source_data.content
}

output "line_count" {
  description = "Number of lines in the source file"
  value       = local.line_count
}

output "content_md5" {
  description = "MD5 hash of source file content"
  value       = data.local_file.source_data.content_md5
}

output "processed_file" {
  description = "Path to the processed output file"
  value       = local_file.processed.filename
}

output "metadata_file" {
  description = "Path to the metadata file"
  value       = local_file.metadata.filename
}
