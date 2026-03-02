output "app_id" {
  description = "Application ID"
  value       = random_id.app_id.hex
}

output "worker_names" {
  description = "Names of all workers"
  value       = random_pet.worker_name[*].id
}

output "resource_count" {
  description = "Number of worker resources"
  value       = var.resource_count
}
