# Lab 09: Lifecycle & depends_on

## Objectives

By the end of this lab you will be able to:

- Use `create_before_destroy` to prevent downtime during resource replacement
- Use `prevent_destroy` to protect critical resources from accidental deletion
- Use `ignore_changes` to prevent Terraform from overwriting externally-managed attributes
- Use `depends_on` to declare explicit dependencies not captured by resource references

---

## Background

### The lifecycle Block

Every Terraform resource can have a `lifecycle` block that controls how Terraform manages changes to that resource:

```hcl
resource "some_resource" "example" {
  # ... resource arguments ...

  lifecycle {
    create_before_destroy = true
    prevent_destroy       = true
    ignore_changes        = [some_attribute, another_attribute]
  }
}
```

### create_before_destroy

By default, when Terraform needs to replace a resource (destroy old + create new), it **destroys first, then creates**. This can cause downtime.

With `create_before_destroy = true`, Terraform **creates the new resource first**, then destroys the old one:

```
Default:                    create_before_destroy:
  1. Destroy old resource     1. Create new resource
  2. Create new resource      2. Destroy old resource
  (gap = downtime)            (no gap = zero downtime)
```

This is especially important for servers, load balancers, and DNS records where a brief outage is unacceptable.

### prevent_destroy

```hcl
lifecycle {
  prevent_destroy = true
}
```

Terraform will **refuse to destroy** this resource and exit with an error if a plan would result in its destruction. This protects databases, S3 buckets with data, and other critical infrastructure from accidental `terraform destroy` or configuration mistakes.

**Important**: `prevent_destroy` is a safeguard in the plan phase, not a permission system. It can still be bypassed by removing the `lifecycle` block and running `terraform destroy`.

```hcl
# Example (commented out in this lab so grade.sh can run terraform destroy)
# resource "local_file" "protected_config" {
#   content  = "Cannot be destroyed"
#   filename = "./output/protected.txt"
#   lifecycle {
#     prevent_destroy = true
#   }
# }
```

### ignore_changes

```hcl
lifecycle {
  ignore_changes = [content, tags]
}
```

After Terraform creates a resource, it will **ignore changes** to the listed attributes on subsequent plans. This is useful when:

- An external system (CI/CD, auto-scaling) modifies the resource after Terraform creates it
- You want Terraform to set initial values but not enforce them afterward
- A third-party tool writes to attributes that Terraform would otherwise overwrite

### depends_on

Terraform automatically infers dependencies when one resource references another:

```hcl
resource "local_file" "app" {
  content  = local_file.base.content   # implicit dependency on base
  filename = "./output/app.txt"
}
```

But sometimes you need a dependency that isn't captured by a reference:

```hcl
resource "null_resource" "setup_task" {
  depends_on = [local_file.base_config, local_file.app_config]
  # setup_task has no direct reference to base_config or app_config,
  # but it should only run after both exist
}
```

Use `depends_on` sparingly — it is a last resort when implicit dependencies are insufficient.

---

## Step-by-Step

### 1. Initialize

```bash
cd /path/to/lab-09
terraform init
```

### 2. Apply (Initial)

```bash
terraform apply
```

Inspect the created files:

```bash
ls output/
cat output/base-config.txt
cat output/app-config.txt
cat output/stable-config.txt
cat output/setup-log.txt
```

### 3. Observe create_before_destroy

Change the version to trigger replacement:

```bash
terraform apply -var="config_version=v2.0"
```

In the plan output, look for `app_config`. Because it uses `create_before_destroy`, the plan shows it will be created before the old version is destroyed.

### 4. Observe ignore_changes

Edit the `stable_config` resource in `main.tf` — change its content:

```hcl
content = "CHANGED CONTENT — this should be ignored"
```

Run:

```bash
terraform plan
```

Terraform reports **no changes** for `stable_config` because `ignore_changes = [content]` is in effect. The existing file on disk is left untouched.

Revert the content change in `main.tf` before continuing.

### 5. Observe depends_on

Run:

```bash
terraform state list
```

Notice `null_resource.setup_task` appears after `local_file.base_config` and `local_file.app_config`. The `depends_on` ensures the setup task only runs after the config files exist.

### 6. Clean Up

```bash
terraform destroy
```

---

## Hands-On Exercises

### Exercise 1: Trigger create_before_destroy

1. Run `terraform apply` (initial state)
2. Run `terraform apply -var="config_version=v2.0"`
3. Read the plan carefully — find where Terraform says it will "create before destroy" for `app_config`

### Exercise 2: Verify ignore_changes

1. Ensure `terraform apply` has run
2. Manually edit `output/stable-config.txt` (simulate external modification)
3. Run `terraform plan`
4. Observe: Terraform detects drift in `stable_config` content but **ignores it** due to `ignore_changes`

### Exercise 3: Add prevent_destroy

1. Uncomment the `protected_config` resource block in `main.tf`
2. Run `terraform apply`
3. Run `terraform destroy`
4. Observe the error: Terraform refuses to destroy the protected resource
5. Comment the block back out and run `terraform destroy` to clean up

---

## Grading

```bash
bash grade.sh
```
