# Lab 02: Variables & Outputs

## Objectives

By the end of this lab, you will be able to:

- Define and use all core Terraform variable types: `string`, `number`, `bool`, `list`, and `map`
- Reference variables in resource configurations using `var.<name>`
- Create multiple resources driven by variable values
- Define and read meaningful output values
- Override variable defaults using `-var` flags and `terraform.tfvars` files

---

## Prerequisites

- Terraform >= 1.0 installed
- Lab 01 completed (familiarity with init/apply/destroy)

---

## Variable Type Reference

| Type | HCL Syntax | Example Value |
|------|-----------|---------------|
| `string` | `type = string` | `"my-project"` |
| `number` | `type = number` | `3` |
| `bool` | `type = bool` | `true` or `false` |
| `list(type)` | `type = list(number)` | `[80, 443, 8080]` |
| `map(type)` | `type = map(string)` | `{ env = "dev", team = "ops" }` |

Each variable in this lab demonstrates one type. Defaults are provided so you can run `terraform apply` without providing any values manually.

---

## Configuration Overview

This lab creates **4 output files**, each driven by different variable types:

| File | Variables Used | Demonstrates |
|------|---------------|--------------|
| `output/project-config.txt` | `project_name`, `instance_count`, `enable_logging` | string, number, bool |
| `output/ports-config.txt` | `allowed_ports` | list iteration with `for` |
| `output/tags-config.txt` | `tags` | map iteration with `for k, v` |
| `output/summary.txt` | all variables | combined usage |

---

## Step-by-Step Instructions

### Step 1: Initialize

```bash
terraform init
```

### Step 2: Review the Variables

```bash
cat variables.tf
```

Notice each variable has a `type`, `description`, and `default`. The `default` makes variables optional — Terraform uses it when no value is provided.

### Step 3: Plan

```bash
terraform plan
```

Terraform shows 4 resources will be created. The plan will show the exact file contents that will be written, interpolated from the default variable values.

### Step 4: Apply with Defaults

```bash
terraform apply
```

Type `yes` to confirm. Check the output files:

```bash
cat output/project-config.txt
cat output/ports-config.txt
cat output/tags-config.txt
cat output/summary.txt
```

### Step 5: View Outputs

```bash
terraform output
```

You'll see all defined outputs. For structured types like lists and maps, Terraform displays them in HCL-like format.

---

## Overriding Variables

### Using `-var` Flag

Override a single variable at apply time:

```bash
terraform apply -var="project_name=myproject"
```

Override multiple variables:

```bash
terraform apply -var="project_name=myproject" -var="instance_count=5"
```

Check the updated files:

```bash
cat output/project-config.txt
cat output/summary.txt
```

### Using a `terraform.tfvars` File

Create a file named `terraform.tfvars` to set variables persistently:

```hcl
project_name   = "awesome-project"
instance_count = 10
enable_logging = false
allowed_ports  = [22, 80, 443]
tags = {
  environment = "staging"
  team        = "backend"
  owner       = "yourname"
}
```

Then apply — Terraform automatically loads `terraform.tfvars`:

```bash
terraform apply
```

To use a differently-named file:

```bash
terraform apply -var-file="custom.tfvars"
```

---

## Expected Outcomes

After `terraform apply` with defaults:

| File | Key Content |
|------|------------|
| `output/project-config.txt` | `Project: my-terraform-project`, `Instances: 3` |
| `output/ports-config.txt` | `- port 80`, `- port 443`, `- port 8080` |
| `output/tags-config.txt` | `environment = dev`, `team = platform` |
| `output/summary.txt` | Summary of all values |

---

> Run `bash grade.sh` to check your work.
