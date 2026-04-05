terraform {
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.4"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }
}

resource "random_string" "suffix" {
  length  = 6
  special = false
  upper   = false
}

locals {
  # ── String Functions ──────────────────────────────────────────────────────
  upper_name    = upper(var.server_name)
  lower_env     = lower(var.environment)
  replaced_name = replace(var.server_name, "-", "_")
  formatted     = format("Server: %s | Env: %s | ID: %s", var.server_name, var.environment, random_string.suffix.result)
  trimmed       = trimspace("  hello terraform  ")

  # ── Collection Functions ──────────────────────────────────────────────────
  services        = ["web", "api", "worker", "scheduler", "monitor"]
  tags_map        = { env = var.environment, app = "demo", managed_by = "terraform" }
  services_length = length(local.services)
  tag_keys        = keys(local.tags_map)
  tag_values      = values(local.tags_map)
  merged_tags     = merge(local.tags_map, { extra = "value", suffix = random_string.suffix.result })
  nested_list     = [["alpha", "beta"], ["gamma", "delta"], ["epsilon"]]
  flat_list       = flatten(local.nested_list)
  duped_list      = ["x", "y", "x", "z", "y", "w"]
  unique_list     = distinct(local.duped_list)
  list_a          = ["apple", "banana"]
  list_b          = ["cherry", "date"]
  combined        = concat(local.list_a, local.list_b)

  # ── Encoding Functions ────────────────────────────────────────────────────
  json_data    = jsonencode({ name = var.server_name, env = var.environment, services = local.services })
  decoded_back = jsondecode(local.json_data)
  b64_name     = base64encode(var.server_name)

  # ── Template variables for templatefile() ────────────────────────────────
  template_vars = {
    server_name = var.server_name
    environment = var.environment
    port        = 8080
    features    = ["ssl", "compression", "caching", "rate-limiting"]
    tags        = local.tags_map
  }
}

resource "local_file" "string_functions" {
  content  = <<-EOT
    # String Functions Demo
    # =====================

    upper("${var.server_name}")     = ${local.upper_name}
    lower("${var.environment}")     = ${local.lower_env}
    replace(name, "-", "_")         = ${local.replaced_name}
    format(...)                     = ${local.formatted}
    trimspace("  hello terraform  ")= "${local.trimmed}"
    EOT
  filename = "${path.module}/output/01-string-functions.txt"
}

resource "local_file" "collection_functions" {
  content  = <<-EOT
    # Collection Functions Demo
    # =========================

    services list = ${jsonencode(local.services)}

    length(services)                = ${local.services_length}
    keys(tags_map)                  = ${jsonencode(local.tag_keys)}
    values(tags_map)                = ${jsonencode(local.tag_values)}
    merge(tags_map, extra)          = ${jsonencode(local.merged_tags)}

    nested_list (before flatten)    = ${jsonencode(local.nested_list)}
    flatten(nested_list)            = ${jsonencode(local.flat_list)}

    duped_list                      = ${jsonencode(local.duped_list)}
    distinct(duped_list)            = ${jsonencode(local.unique_list)}

    concat(list_a, list_b)          = ${jsonencode(local.combined)}
    EOT
  filename = "${path.module}/output/02-collection-functions.txt"
}

resource "local_file" "encoding_functions" {
  content  = <<-EOT
    # Encoding Functions Demo
    # =======================

    jsonencode({name, env, services}):
    ${local.json_data}

    jsondecode(above).name          = ${local.decoded_back.name}
    jsondecode(above).env           = ${local.decoded_back.env}

    base64encode("${var.server_name}") = ${local.b64_name}
    EOT
  filename = "${path.module}/output/03-encoding-functions.txt"
}

resource "local_file" "template_output" {
  content  = templatefile("${path.module}/templates/server.tpl", local.template_vars)
  filename = "${path.module}/output/04-template-output.txt"
}

resource "local_file" "all_results" {
  content  = <<-EOT
    # All Functions Summary
    # =====================
    # Functions demonstrated: upper, lower, replace, format, trimspace,
    # length, keys, values, merge, flatten, distinct, concat,
    # jsonencode, jsondecode, base64encode, templatefile (16 total)

    upper_name      = ${local.upper_name}
    replaced_name   = ${local.replaced_name}
    flat_list       = ${jsonencode(local.flat_list)}
    unique_list     = ${jsonencode(local.unique_list)}
    b64_name        = ${local.b64_name}
    random_suffix   = ${random_string.suffix.result}
    EOT
  filename = "${path.module}/output/05-all-results.txt"
}
