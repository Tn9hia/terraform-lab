# Lab 06: for_each

## Objectives

By the end of this lab you will be able to:

- Use `for_each` with a `map(string)` to create multiple resources from a map
- Use `for_each` with `toset()` to create multiple resources from a set
- Understand `each.key` and `each.value` within a `for_each` loop
- Explain why `for_each` is preferred over `count` for most use cases

---

## Background

### for_each vs count

Both `count` and `for_each` allow you to create multiple instances of a resource, but they behave differently when the list changes.

| Feature | `count` | `for_each` |
|---|---|---|
| Index type | Numeric (0, 1, 2...) | String key |
| Remove middle item | Recreates all higher-indexed resources | Only removes the specific resource |
| Resource address | `resource.name[0]` | `resource.name["key"]` |
| Best for | Identical copies | Resources with distinct identities |

**count problem**: If you have `count = 3` and remove the second item, Terraform sees item [2] disappear and recreates [1] (now referencing what was [2]). This can cause unintended replacements.

**for_each solution**: Each resource has a stable string key. Removing `"cache"` from the map only destroys `local_file.configs["cache"]`.

### each.key and each.value

Inside a `for_each` block, two special values are available:

```hcl
resource "local_file" "configs" {
  for_each = var.config_files   # map(string)

  # each.key   = the map key, e.g. "database"
  # each.value = the map value, e.g. "host=localhost\nport=5432..."
  content  = "# ${each.key} service configuration\n${each.value}"
  filename = "${path.module}/output/config-${each.key}.txt"
}
```

For a `set(string)`, `each.key` and `each.value` are the same (the set element):

```hcl
resource "local_file" "env_markers" {
  for_each = var.environments   # set(string)

  # each.key == each.value == "dev" (or "staging", "prod")
  content  = "Environment: ${each.key}"
  filename = "${path.module}/output/env-${each.key}.txt"
}
```

### Adding and Removing Resources

**Adding a new service** — add an entry to the map:

```hcl
"monitoring" = "host=localhost\nport=9090\nretention=30d"
```

Terraform creates only `local_file.configs["monitoring"]`. All other resources are untouched.

**Removing an environment** — remove from the set:

```hcl
default = ["dev", "prod"]  # removed "staging"
```

Terraform destroys only `local_file.env_markers["staging"]`.

---

## Step-by-Step

### 1. Initialize

```bash
cd /path/to/lab-06
terraform init
```

### 2. Preview

```bash
terraform plan
```

You should see 9 resources to create: 4 config files, 3 env markers, 1 registry.

### 3. Apply

```bash
terraform apply
```

Type `yes` when prompted.

### 4. Explore Outputs

```bash
terraform output config_file_paths
terraform output env_marker_paths
terraform output config_keys
terraform output environments
```

### 5. Inspect Created Files

```bash
ls output/
cat output/config-database.txt
cat output/env-dev.txt
cat output/registry.txt
```

### 6. Inspect State

```bash
terraform state list
```

Notice each resource has a string key like `local_file.configs["database"]`.

---

## Try It

### Add a New Service

Edit `variables.tf` and add to `config_files`:

```hcl
"monitoring" = "host=localhost\nport=9090\nretention=30d\nscrape_interval=15s"
```

Run `terraform apply`. Only one new resource is created.

### Remove an Environment

Edit `variables.tf` and remove `"staging"` from `environments`:

```hcl
default = ["dev", "prod"]
```

Run `terraform apply`. Only `local_file.env_markers["staging"]` is destroyed.

### Compare with count

If this lab used `count` instead of `for_each` and you removed an item from the middle of a list, you would see unnecessary replacements of the resources that follow it.

---

## Expected Outcomes

After `terraform apply`:

```
output/
  config-api.txt
  config-cache.txt
  config-database.txt
  config-worker.txt
  env-dev.txt
  env-prod.txt
  env-staging.txt
  registry.txt
```

Total: 8 files (4 config + 3 env + 1 registry).

---

## Grading

```bash
bash grade.sh
```
