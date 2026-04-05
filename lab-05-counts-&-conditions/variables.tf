variable "file_count" {
  type        = number
  description = "Number of numbered files to create"
  default     = 3
}

variable "enable_extra" {
  type        = bool
  description = "Create an extra special bonus file when true"
  default     = false
}

variable "file_prefix" {
  type        = string
  description = "Prefix for generated file names"
  default     = "file"
}
