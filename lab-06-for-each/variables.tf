variable "config_files" {
  type        = map(string)
  description = "Map of service name to configuration content"
  default = {
    "database" = "host=localhost\nport=5432\nname=mydb\npool_size=10"
    "cache"    = "host=localhost\nport=6379\nttl=3600\nmax_memory=256mb"
    "api"      = "host=0.0.0.0\nport=8080\ntimeout=30\nmax_requests=1000"
    "worker"   = "concurrency=4\nqueue=default\ntimeout=60\nretries=3"
  }
}

variable "environments" {
  type        = set(string)
  description = "Set of environment names to create marker files for"
  default     = ["dev", "staging", "prod"]
}
