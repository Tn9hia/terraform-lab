# Lab 03: Locals & Expressions

## Objectives

By the end of this lab, you will be able to:

- Define and use a `locals` block to compute derived values
- Use string interpolation with `${expression}` syntax
- Write conditional expressions using the ternary operator: `condition ? true_val : false_val`
- Use built-in functions like `format()`, `upper()`, and `tostring()`
- Understand the difference between input variables and local values

---

## Prerequisites

- Terraform >= 1.0 installed
- Labs 01 and 02 completed

---

## Locals vs Variables

| Concept | Variables (`var.*`) | Locals (`local.*`) |
|---------|--------------------|--------------------|
| **Purpose** | User inputs / configuration | Computed / derived values |
| **Set by** | User (CLI, tfvars, env vars) | Defined in the config itself |
| **Can reference** | Other variables (limited) | Variables, other locals, resources |
| **Overridable** | Yes, at runtime | No — computed internally |
| **Use case** | "What environment am I in?" | "Is this production? Double the replicas." |

Locals are ideal for:
- Avoiding repetition (DRY principle)
- Computing values that depend on other values
- Giving meaningful names to complex expressions

---

## Conditional Expressions

Terraform uses the **ternary operator** for conditionals:

```hcl
condition ? value_if_true : value_if_false
```

Examples from this lab:

```hcl
# Boolean check
is_production = var.environment == "production"

# Conditional number computation
effective_replicas = local.is_production ? var.replica_count * 2 : var.replica_count

# Conditional string
log_level = var.enable_debug ? "DEBUG" : "INFO"
```

The condition must evaluate to `true` or `false`. Common patterns:
- `var.x == "value"` — equality check
- `var.count > 0` — numeric comparison
- `var.flag` — boolean variable directly

---

## String Interpolation

Use `${...}` inside string literals to embed expressions:

```hcl
# Simple variable reference
app_id = "${var.app_name}-${var.environment}"

# Expression inside interpolation
note = "${local.is_production ? "PROD" : "DEV"} environment"

# Function call inside interpolation
full_name = format("%s (%s)", var.app_name, upper(var.environment))
```

The `format()` function works like `printf` — `%s` is a string placeholder.

---

## Configuration Overview

The `locals` block in `main.tf` computes several values:

```hcl
locals {
  app_id             = "${var.app_name}-${var.environment}"
  is_production      = var.environment == "production"
  effective_replicas = local.is_production ? var.replica_count * 2 : var.replica_count
  log_level          = var.enable_debug ? "DEBUG" : "INFO"
  full_name          = format("%s (%s)", var.app_name, upper(var.environment))
}
```

The `random` provider generates a unique suffix so each apply gets a distinct `app_id`.

---

## Step-by-Step Instructions

### Step 1: Initialize

```bash
terraform init
```

This downloads both the `local` and `random` providers.

### Step 2: Apply with Defaults

```bash
terraform apply
```

Type `yes`. Check the output files:

```bash
cat output/app-config.txt
cat output/env-info.txt
cat output/locals-demo.txt
```

### Step 3: Check Outputs

```bash
terraform output
```

Notice `is_production` is `false` and `log_level` is `INFO` with the defaults.

### Step 4: Try These Variations

**Simulate production — replicas should double:**

```bash
terraform apply -var="environment=production"
cat output/env-info.txt
```

The `effective_replicas` value should be `4` (2 * 2) instead of `2`.

**Enable debug logging:**

```bash
terraform apply -var="enable_debug=true"
terraform output log_level
```

Output should be `DEBUG`.

**Check is_production directly:**

```bash
terraform output is_production
```

Should return `false` when using default `development` environment.

**Reset to defaults:**

```bash
terraform apply
```

---

## Expected Outcomes

After `terraform apply` with default variables:

| Output | Expected Value |
|--------|---------------|
| `app_id` | `myapp-development` |
| `is_production` | `false` |
| `effective_replicas` | `2` |
| `log_level` | `INFO` |
| `full_name` | `myapp (DEVELOPMENT)` |

After `terraform apply -var="environment=production"`:

| Output | Expected Value |
|--------|---------------|
| `is_production` | `true` |
| `effective_replicas` | `4` (doubled) |

Output files created in `output/`:
- `app-config.txt`
- `env-info.txt`
- `locals-demo.txt`

---

> Run `bash grade.sh` to check your work.
