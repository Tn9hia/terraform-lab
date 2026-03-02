variable "org_name" {
  type        = string
  description = "Organization name used in certificate subjects"
  default     = "My Organization"
}

variable "server_dns" {
  type        = string
  description = "Server DNS name for the server certificate"
  default     = "server.example.com"
}

variable "validity_days" {
  type        = number
  description = "Certificate validity period in days"
  default     = 365
}
