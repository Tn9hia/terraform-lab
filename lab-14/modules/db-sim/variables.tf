variable "env" {
  type        = string
  description = "Environment name"
  default     = "dev"
}

variable "db_name" {
  type        = string
  description = "Database name"
  default     = "mydb"
}

variable "app_id" {
  type        = string
  description = "App ID from app-sim module output"
}

variable "network_id" {
  type        = string
  description = "Network ID from network-sim module output"
}

variable "output_dir" {
  type        = string
  description = "Directory for output files"
}
