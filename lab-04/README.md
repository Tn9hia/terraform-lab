# Lab 04: Random Provider

## Objectives

By the end of this lab, you will be able to:

- Use five different `random` provider resource types
- Understand idempotency — why re-applying doesn't regenerate random values
- Work with sensitive outputs and understand how Terraform protects them
- Understand the destroy-and-recreate cycle for generating new random values

---

## Prerequisites

- Terraform >= 1.0 installed
- Labs 01-03 completed

---

## Random Resource Types

### `random_id`

Generates a random byte sequence, useful for creating unique suffixes for resource names.

```hcl
resource "random_id" "server_id" {
  byte_length = 8
}
```

Available attributes:
- `hex` — hexadecimal encoding (e.g., `a1b2c3d4e5f6a7b8`)
- `b64_std` — standard base64 encoding
- `b64_url` — URL-safe base64 encoding
- `dec` — decimal encoding

**Use case:** Unique name suffixes like `my-bucket-a1b2c3d4`

---

### `random_string`

Generates a random string with configurable character sets and length.

```hcl
resource "random_string" "username" {
  length  = 12
  special = false
  upper   = false
}
```

**Use case:** Service account usernames, API key prefixes, non-sensitive tokens

---

### `random_password`

Like `random_string` but the result is marked **sensitive** in Terraform state. Use this for actual secrets.

```hcl
resource "random_password" "db_password" {
  length           = 24
  special          = true
  min_upper        = 2
  min_lower        = 2
  min_numeric      = 2
  min_special      = 2
  override_special = "!@#$%^&*"
}
```

**Use case:** Database passwords, API secrets, initial admin credentials

---

### `random_pet`

Generates a memorable random name using adjective-noun combinations, similar to Docker container names.

```hcl
resource "random_pet" "server_name" {
  length    = 2
  separator = "-"
}
```

Example outputs: `happy-dolphin`, `brave-lion`, `gentle-panda`

**Use case:** Human-readable resource names for development environments

---

### `random_shuffle`

Takes a list and returns a randomly ordered subset.

```hcl
resource "random_shuffle" "zone_selection" {
  input        = ["zone-a", "zone-b", "zone-c", "zone-d"]
  result_count = 2
}
```

**Use case:** Randomly distributing resources across availability zones

---

## Idempotency

A critical concept: **Terraform's random values are generated once and stored in state.**

```bash
terraform apply   # generates values — e.g., server_name = "happy-dolphin"
terraform apply   # no changes — "happy-dolphin" is still in state
terraform apply   # still no changes
```

This is intentional! If random values regenerated on every apply, your resources would be recreated constantly. The state file preserves the generated values.

---

## Sensitive Outputs

The `db_password` output is marked `sensitive = true`:

```bash
terraform output db_password
# Output: (sensitive value)
```

To reveal a sensitive value, use `-raw` or `-json`:

```bash
terraform output -raw db_password
terraform output -json db_password
```

**Never commit sensitive values to version control.** In real usage, sensitive values should be stored in a secrets manager (Vault, AWS Secrets Manager, etc.).

---

## Step-by-Step Instructions

### Step 1: Initialize

```bash
terraform init
```

### Step 2: Apply

```bash
terraform apply
```

Type `yes`. Terraform generates all random values and writes the output files.

### Step 3: View the Results

```bash
cat output/random-values.txt
cat output/server-info.txt
```

### Step 4: View Outputs

```bash
terraform output
```

Notice that `db_password` shows as `(sensitive value)`.

```bash
terraform output -raw db_password
```

### Step 5: Verify Idempotency

Run apply again — Terraform should report **no changes**:

```bash
terraform apply
```

Expected: `No changes. Your infrastructure matches the configuration.`

### Step 6: List State Resources

```bash
terraform state list
```

You should see all 5 random resources plus 2 local_file resources in state.

### Step 7: Destroy and Re-apply for New Values

```bash
terraform destroy
terraform apply
```

After this cycle, all random values will be different (new `server_name`, new `server_id`, etc.).

---

## Expected Outcomes

After `terraform apply`:

| Resource | What It Creates |
|----------|----------------|
| `random_id.server_id` | 8-byte ID in hex/base64 formats |
| `random_string.username` | 12-char lowercase alphanumeric string |
| `random_password.db_password` | 24-char password with special characters |
| `random_pet.server_name` | Memorable two-word name |
| `random_shuffle.zone_selection` | 2 randomly chosen zones from 4 |

Output files created in `output/`:
- `random-values.txt`
- `server-info.txt`

---

> Run `bash grade.sh` to check your work.
