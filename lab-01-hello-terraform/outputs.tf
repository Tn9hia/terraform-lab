output "hello_file_path" {
  description = "Path to the created hello file"
  value       = local_file.hello.filename
}

output "hello_file_content" {
  description = "Content written to the file"
  value       = local_file.hello.content
}
