terraform {
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.4"
    }
  }
}

module "app_bundle" {
  source     = "./modules/file-bundle"
  prefix     = "app"
  output_dir = "${path.module}/output"
  files = {
    "config"  = "port=8080\nhost=localhost\nenv=development"
    "secrets" = "api_key=REPLACE_ME\ndb_pass=REPLACE_ME\ntoken=REPLACE_ME"
    "readme"  = "This is the application configuration bundle.\nManaged by the file-bundle module."
  }
}

module "infra_bundle" {
  source     = "./modules/file-bundle"
  prefix     = "infra"
  output_dir = "${path.module}/output"
  files = {
    "network" = "vpc_cidr=10.0.0.0/16\nsubnet=10.0.1.0/24\nregion=us-east-1"
    "compute" = "instance_type=t3.micro\ncount=2\nos=ubuntu-22.04"
    "storage" = "bucket=my-app-bucket\nregion=us-east-1\nversioning=enabled"
  }
}
