variable "environment" {
  type        = string
  description = "Deployment environment"
  default     = "development"
}

variable "app_name" {
  type        = string
  description = "Application name"
  default     = "myapp"
}

variable "replica_count" {
  type        = number
  description = "Base replica count (doubles in production)"
  default     = 2
}

variable "enable_debug" {
  type        = bool
  description = "Enable debug logging"
  default     = false
}
