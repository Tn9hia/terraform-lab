output "network_id" {
  description = "Unique network identifier"
  value       = random_id.network_id.hex
}

output "vpc_cidr" {
  description = "VPC CIDR block"
  value       = var.vpc_cidr
}

output "config_file" {
  description = "Path to network config file"
  value       = local_file.network_config.filename
}

output "vpc_id" {
  description = "Simulated VPC ID"
  value       = "vpc-${random_id.network_id.hex}"
}
