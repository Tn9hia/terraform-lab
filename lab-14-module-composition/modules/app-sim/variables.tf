variable "env" {
  type        = string
  description = "Environment name"
  default     = "dev"
}

variable "app_name" {
  type        = string
  description = "Application name"
  default     = "myapp"
}

variable "network_id" {
  type        = string
  description = "Network ID from network-sim module output"
}

variable "output_dir" {
  type        = string
  description = "Directory for output files"
}
