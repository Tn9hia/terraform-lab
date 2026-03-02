terraform {
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.4"
    }
  }
}

# Create N numbered files using count meta-argument
resource "local_file" "numbered" {
  count    = var.file_count
  content  = "This is ${var.file_prefix}-${count.index}\nFile number: ${count.index + 1} of ${var.file_count}\nCreated by Terraform count meta-argument"
  filename = "${path.module}/output/${var.file_prefix}-${count.index}.txt"
}

# Conditionally create an extra file using count = bool ? 1 : 0
resource "local_file" "extra" {
  count    = var.enable_extra ? 1 : 0
  content  = "EXTRA SPECIAL FILE\nCreated because var.enable_extra = true\nThis is an optional resource — it only exists when the condition is met!"
  filename = "${path.module}/output/extra-special.txt"
}

# A manifest listing what was created
resource "local_file" "manifest" {
  content  = <<-EOT
    File Creation Manifest
    ======================
    Numbered files created: ${var.file_count}
    File prefix: ${var.file_prefix}
    Extra file enabled: ${var.enable_extra}
    Total files: ${var.file_count + (var.enable_extra ? 1 : 0)}

    Files created:
    ${join("\n", [for i in range(var.file_count) : "  - ${var.file_prefix}-${i}.txt"])}
    ${var.enable_extra ? "  - extra-special.txt" : "  (no extra file)"}
    EOT
  filename = "${path.module}/output/manifest.txt"
  depends_on = [local_file.numbered, local_file.extra]
}
