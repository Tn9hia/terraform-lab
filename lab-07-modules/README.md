# Lab 07: Modules

## Objectives

By the end of this lab you will be able to:

- Create a reusable Terraform module with input variables and outputs
- Call the same module multiple times with different inputs
- Access module outputs using `module.name.output_name`
- Understand the module directory structure convention

---

## Background

### Module Directory Structure

A Terraform module is simply a directory containing `.tf` files. The convention for local modules is to place them under a `modules/` subdirectory:

```
lab-07/
  main.tf          # root module — calls child modules
  variables.tf     # root module variables
  outputs.tf       # root module outputs
  modules/
    file-bundle/   # child module
      main.tf      # module resources
      variables.tf # module inputs (the interface)
      outputs.tf   # module outputs (what callers can use)
```

The **root module** is the directory where you run `terraform init` and `terraform apply`. Child modules are called from the root module.

### Module Inputs

A module's `variables.tf` defines its interface — the values callers must (or may) provide:

```hcl
# modules/file-bundle/variables.tf
variable "prefix" {
  type        = string
  description = "Prefix prepended to all created filenames"
}

variable "files" {
  type        = map(string)
  description = "Map of filename (without extension) to file content"
}
```

Variables without a `default` are **required**. The caller must supply them.

### Module Outputs

A module's `outputs.tf` exposes computed values to the caller:

```hcl
# modules/file-bundle/outputs.tf
output "file_count" {
  description = "Number of files in this bundle"
  value       = length(local_file.bundle_files)
}
```

### Calling a Module

Use a `module` block in the root `main.tf`. The `source` argument points to the module directory:

```hcl
module "app_bundle" {
  source     = "./modules/file-bundle"   # relative path to module
  prefix     = "app"                     # required input
  output_dir = "${path.module}/output"   # required input
  files = {
    "config" = "port=8080\nhost=localhost"
  }
}
```

### Module Output Chaining

Reference a module's outputs using `module.<name>.<output_name>`:

```hcl
output "app_files" {
  value = module.app_bundle.file_paths   # module output
}

output "total" {
  value = module.app_bundle.file_count + module.infra_bundle.file_count
}
```

---

## Step-by-Step

### 1. Initialize

```bash
cd /path/to/lab-07
terraform init
```

Note: `terraform init` installs providers for **both** the root module and all child modules. You must re-run `terraform init` whenever you change a module's `source` path or add a new module block.

### 2. Preview

```bash
terraform plan
```

You should see 6 resources to create (3 from app_bundle + 3 from infra_bundle).

### 3. Apply

```bash
terraform apply
```

Type `yes` when prompted.

### 4. Explore Outputs

```bash
terraform output app_files
terraform output infra_files
terraform output app_file_count
terraform output infra_file_count
```

### 5. Inspect Created Files

```bash
ls output/
cat output/app-config.txt
cat output/infra-network.txt
```

### 6. Inspect State

```bash
terraform state list
```

Notice resources are namespaced by module: `module.app_bundle.local_file.bundle_files["config"]`.

---

## Try It

### Add a File to a Bundle

Edit the `files` map in `module "app_bundle"` inside `main.tf`:

```hcl
"healthcheck" = "endpoint=/health\ninterval=30\ntimeout=5"
```

Run `terraform apply`. Only one new resource is created.

### Call the Module a Third Time

Add another module block in `main.tf`:

```hcl
module "logs_bundle" {
  source     = "./modules/file-bundle"
  prefix     = "logs"
  output_dir = "${path.module}/output"
  files = {
    "access"  = "format=combined\npath=/var/log/access.log"
    "error"   = "level=error\npath=/var/log/error.log"
  }
}
```

Run `terraform apply`. The module creates 2 more files with no changes to the existing ones.

---

## Expected Outcomes

After `terraform apply`:

```
output/
  app-config.txt
  app-readme.txt
  app-secrets.txt
  infra-compute.txt
  infra-network.txt
  infra-storage.txt
```

Total: 6 files (3 from app bundle + 3 from infra bundle).

---

## Grading

```bash
bash grade.sh
```
