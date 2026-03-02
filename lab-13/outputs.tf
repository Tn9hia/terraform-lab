output "upper_name" {
  description = "Server name in uppercase"
  value       = local.upper_name
}

output "replaced_name" {
  description = "Server name with dashes replaced by underscores"
  value       = local.replaced_name
}

output "flat_list" {
  description = "Flattened nested list"
  value       = local.flat_list
}

output "unique_list" {
  description = "List with duplicates removed"
  value       = local.unique_list
}

output "json_data" {
  description = "JSON-encoded server data"
  value       = local.json_data
}

output "b64_name" {
  description = "Base64-encoded server name"
  value       = local.b64_name
}

output "function_count" {
  description = "Number of built-in functions demonstrated"
  value       = 16
}
