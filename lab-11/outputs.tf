output "ca_cert_pem" {
  description = "CA certificate in PEM format"
  value       = tls_self_signed_cert.ca_cert.cert_pem
}

output "server_cert_pem" {
  description = "Server certificate in PEM format"
  value       = tls_locally_signed_cert.server_cert.cert_pem
}

output "ca_key_pem" {
  description = "CA private key (sensitive)"
  value       = tls_private_key.ca_key.private_key_pem
  sensitive   = true
}

output "server_key_pem" {
  description = "Server private key (sensitive)"
  value       = tls_private_key.server_key.private_key_pem
  sensitive   = true
}

output "cert_validity_hours" {
  description = "Certificate validity period in hours"
  value       = var.validity_days * 24
}

output "server_dns" {
  description = "Server DNS name in certificate"
  value       = var.server_dns
}

output "ca_common_name" {
  description = "CA certificate common name"
  value       = "${var.org_name} Root CA"
}
