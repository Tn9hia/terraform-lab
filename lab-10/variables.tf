variable "task_name" {
  type        = string
  description = "Name for the provisioner task"
  default     = "my-task"
}

variable "run_tag" {
  type        = string
  description = "Tag value — change to force provisioner to re-run"
  default     = "initial"
}
