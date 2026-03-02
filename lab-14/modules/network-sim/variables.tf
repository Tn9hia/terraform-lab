variable "env" {
  type        = string
  description = "Environment name"
  default     = "dev"
}

variable "vpc_cidr" {
  type        = string
  description = "VPC CIDR block (simulated)"
  default     = "10.0.0.0/16"
}

variable "output_dir" {
  type        = string
  description = "Directory for output files"
}
