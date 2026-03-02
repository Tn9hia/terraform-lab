variable "project_name" {
  type        = string
  description = "The name of the project"
  default     = "my-terraform-project"
}

variable "instance_count" {
  type        = number
  description = "Number of instances to simulate"
  default     = 3
}

variable "enable_logging" {
  type        = bool
  description = "Whether to enable logging"
  default     = true
}

variable "allowed_ports" {
  type        = list(number)
  description = "List of allowed network ports"
  default     = [80, 443, 8080]
}

variable "tags" {
  type        = map(string)
  description = "Resource tags as key-value pairs"
  default = {
    environment = "dev"
    team        = "platform"
    owner       = "terraform-student"
  }
}
