variable "files" {
  type        = map(string)
  description = "Map of filename (without extension) to file content"
}

variable "prefix" {
  type        = string
  description = "Prefix prepended to all created filenames"
}

variable "output_dir" {
  type        = string
  description = "Directory where files will be created"
}
