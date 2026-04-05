variable "source_file_path" {
  type        = string
  description = "Path to the existing file to read as a data source"
  default     = "./existing-data/source.txt"
}

variable "output_prefix" {
  type        = string
  description = "Prefix for output file names"
  default     = "processed"
}
