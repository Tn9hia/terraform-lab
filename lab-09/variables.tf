variable "config_version" {
  type        = string
  description = "Configuration version string — change to trigger recreation"
  default     = "v1.0"
}

variable "app_name" {
  type        = string
  description = "Application name for config files"
  default     = "myapp"
}
