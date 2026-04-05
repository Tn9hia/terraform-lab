# Lab 05: Count & Conditionals

## Objectives

By the end of this lab, you will be able to:

- Use the `count` meta-argument to create multiple instances of a resource
- Reference the `count.index` value to differentiate each instance
- Use the `count = condition ? 1 : 0` pattern for conditional resource creation
- Understand scaling behavior: adding and removing resources with count changes
- Recognize the ordering constraint and potential pitfall of `count`

---

## Prerequisites

- Terraform >= 1.0 installed
- Labs 01-04 completed

---

## The `count` Meta-Argument

`count` is a **meta-argument** — a special argument available on every resource block that controls how many instances Terraform creates.

```hcl
resource "local_file" "numbered" {
  count    = 3
  filename = "${path.module}/output/file-${count.index}.txt"
  content  = "File number ${count.index}"
}
```

This creates **three** resources:
- `local_file.numbered[0]` → `file-0.txt`
- `local_file.numbered[1]` → `file-1.txt`
- `local_file.numbered[2]` → `file-2.txt`

Key rules:
- `count` must be a whole number (>= 0)
- `count` can reference variables: `count = var.file_count`
- Resources are addressed as `resource_type.name[index]`

---

## `count.index`

Inside a resource with `count`, the special value `count.index` gives the current instance's index (starting from 0).

```hcl
resource "local_file" "numbered" {
  count   = var.file_count
  content = "This is file-${count.index}\nFile number: ${count.index + 1} of ${var.file_count}"
  filename = "${path.module}/output/file-${count.index}.txt"
}
```

Use `count.index + 1` when you want 1-based numbering in content.

---

## Conditional Resources

The pattern `count = condition ? 1 : 0` creates a resource only when the condition is true:

```hcl
resource "local_file" "extra" {
  count    = var.enable_extra ? 1 : 0
  content  = "This only exists when enable_extra is true"
  filename = "${path.module}/output/extra-special.txt"
}
```

- When `enable_extra = true`: `count = 1` — resource is created
- When `enable_extra = false`: `count = 0` — resource does not exist

To reference a conditional resource elsewhere (e.g., in outputs), use index `[0]` with a guard:

```hcl
output "extra_file_path" {
  value = var.enable_extra ? local_file.extra[0].filename : "Not created"
}
```

---

## Scaling Behavior

Terraform handles count changes gracefully:

- **Scale up** (`count` increases): Terraform creates the new instances
- **Scale down** (`count` decreases): Terraform destroys the removed instances
- **Count = 0**: Terraform destroys all instances of that resource

---

## Warning: Count Ordering Issues

Count-based resources are identified by their **index**, not by a stable key. This means:

If you have files `[a, b, c]` and remove `b`, Terraform sees:
- Old state: `[0]=a, [1]=b, [2]=c`
- New state: `[0]=a, [1]=c`

Terraform destroys `[2]` and **modifies** `[1]` from `b` to `c` — not what you might expect.

**Solution for this problem:** Use `for_each` with a map instead of `count` when the identity of each instance matters. Lab 06 will cover `for_each`.

---

## Step-by-Step Instructions

### Step 1: Initialize and Apply with Defaults

```bash
terraform init && terraform apply
```

This creates 3 files using the default `file_count = 3`:

```
output/file-0.txt
output/file-1.txt
output/file-2.txt
output/manifest.txt
```

### Step 2: Scale Up to 5 Files

```bash
terraform apply -var="file_count=5"
```

Terraform will show `+` (create) indicators for `file-3.txt` and `file-4.txt`. Confirm with `yes`.

```bash
ls output/
```

You should see `file-0.txt` through `file-4.txt`.

### Step 3: Enable the Extra File

```bash
terraform apply -var="enable_extra=true"
```

Now `extra-special.txt` appears:

```bash
cat output/extra-special.txt
```

### Step 4: Both Together

```bash
terraform apply -var="file_count=5" -var="enable_extra=true"
```

### Step 5: Scale Down

```bash
terraform apply -var="file_count=1"
```

Terraform will show `-` (destroy) indicators for `file-1.txt` through `file-4.txt`. This demonstrates Terraform's declarative model — you declare the desired state, Terraform reconciles.

### Step 6: Check the Manifest

```bash
cat output/manifest.txt
```

The manifest file reflects whatever the current count and extra settings are.

---

## Expected Outcomes

After `terraform apply` with defaults (`file_count=3`, `enable_extra=false`):

| File | Content |
|------|---------|
| `output/file-0.txt` | `This is file-0`, `File number: 1 of 3` |
| `output/file-1.txt` | `This is file-1`, `File number: 2 of 3` |
| `output/file-2.txt` | `This is file-2`, `File number: 3 of 3` |
| `output/manifest.txt` | Lists all 3 files, shows no extra file |

Terraform outputs:

| Output | Value |
|--------|-------|
| `file_count` | `3` |
| `extra_file_created` | `false` |
| `extra_file_path` | `Not created` |
| `total_files` | `3` |
| `created_files` | List of 3 file paths |

---

> Run `bash grade.sh` to check your work.
