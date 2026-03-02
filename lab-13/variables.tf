variable "server_name" {
  type        = string
  description = "Server name for function demonstrations"
  default     = "web-server-01"
}

variable "environment" {
  type        = string
  description = "Environment name"
  default     = "development"
}
