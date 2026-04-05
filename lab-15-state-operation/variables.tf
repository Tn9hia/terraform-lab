variable "resource_count" {
  type        = number
  description = "Number of worker resources to create"
  default     = 3
}

variable "app_name" {
  type        = string
  description = "Application name"
  default     = "lab15-app"
}
