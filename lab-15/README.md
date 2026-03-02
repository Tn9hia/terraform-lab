# Lab 15: State Operations

## Objectives

- Understand Terraform state and why it matters
- Use all essential `terraform state` subcommands
- Practice state manipulation safely
- Complete the state operations quiz

## What is Terraform State?

Terraform state (`terraform.tfstate`) is a JSON file that maps your Terraform configuration to real-world resources. Without state, Terraform cannot know what it has already created.

Key facts about state:
- Stored locally by default as `terraform.tfstate`
- Contains resource attributes, IDs, and metadata
- Used to calculate diffs during `terraform plan`
- Contains sensitive values in plaintext — protect it!
- In teams, use remote state (S3, Terraform Cloud, etc.)

## Setup

```bash
terraform init
terraform apply
```

## State Commands Runbook

### List All Resources

```bash
terraform state list
```

Shows all resource addresses in state. Example output:

```
local_file.app_config
local_file.state_info
local_file.worker_configs[0]
local_file.worker_configs[1]
local_file.worker_configs[2]
random_id.app_id
random_pet.worker_name[0]
random_pet.worker_name[1]
random_pet.worker_name[2]
```

### Show Resource Details

```bash
terraform state show random_id.app_id
terraform state show local_file.app_config
```

Shows all attributes of a specific resource as it exists in state.

### Show Full State

```bash
terraform show
```

Displays the entire current state in a readable format.

### Move (Rename) a Resource

```bash
# Rename a resource without destroying/recreating it
terraform state mv local_file.state_info local_file.state_info_v2
# Then update main.tf to match the new name
# Run: terraform apply (no changes — Terraform recognizes the resource)
```

Use cases:
- Refactoring resource names without destroying infrastructure
- Moving resources between modules
- Consolidating resources that were previously separate

### Remove from State (Without Destroying)

```bash
# Remove state_info from Terraform management (file stays on disk)
terraform state rm local_file.state_info

# Verify it's gone from state:
terraform state list

# Re-apply to recreate it in state:
terraform apply
```

Use cases:
- Removing a resource you want to manage manually
- Fixing state corruption
- Migrating a resource to a different Terraform configuration

### Import an Existing Resource

```bash
# Create a file manually (outside Terraform):
echo "manually created" > /tmp/manual.txt

# Add the resource block to main.tf first:
# resource "local_file" "manual" {
#   content  = "manually created"
#   filename = "/tmp/manual.txt"
# }

# Then import it into state:
terraform import local_file.manual /tmp/manual.txt
```

Use cases:
- Bringing existing infrastructure under Terraform management
- Recovering from state loss
- Adopting resources created manually or by other tools

### Refresh State

```bash
# Sync state with actual infrastructure
terraform refresh
```

Updates state to reflect the real current state of resources. Useful when resources have been modified outside of Terraform.

> Note: `terraform refresh` is now considered legacy. Use `terraform apply -refresh-only` instead.

```bash
terraform apply -refresh-only
```

## Practical Exercises

### Exercise 1: Explore State

```bash
terraform state list
```

Count the resources. You should have:
- 1 `random_id.app_id`
- 3 `random_pet.worker_name[N]`
- 1 `local_file.app_config`
- 3 `local_file.worker_configs[N]`
- 1 `local_file.state_info`

Total: 9 resources

### Exercise 2: Inspect a Resource

```bash
terraform state show random_id.app_id
```

Note the `hex`, `dec`, and `b64_std` attributes — different representations of the same random bytes.

### Exercise 3: Remove and Recreate

```bash
# Remove state_info from state (file stays on disk)
terraform state rm local_file.state_info

# List state — state_info should be missing
terraform state list

# Apply to recreate it
terraform apply
```

### Exercise 4: Move a Resource

```bash
# Move worker_configs[2] to a new name
terraform state mv local_file.worker_configs[2] local_file.worker_configs_last

# Check the state
terraform state list

# Plan — Terraform will want to destroy worker_configs_last and recreate worker_configs[2]
# This is expected unless you update main.tf to match
terraform plan

# Reset by re-applying (accepts the changes)
terraform apply
```

## State File Structure

The `terraform.tfstate` file is JSON:

```json
{
  "version": 4,
  "terraform_version": "1.x.x",
  "serial": 1,
  "lineage": "unique-uuid",
  "outputs": { ... },
  "resources": [
    {
      "mode": "managed",
      "type": "random_id",
      "name": "app_id",
      "provider": "provider[\"registry.terraform.io/hashicorp/random\"]",
      "instances": [
        {
          "schema_version": 0,
          "attributes": {
            "b64_std": "...",
            "byte_length": 4,
            "hex": "abcd1234",
            ...
          }
        }
      ]
    }
  ]
}
```

## Remote State Best Practices

For production, never use local state. Use:

```hcl
terraform {
  backend "s3" {
    bucket         = "my-terraform-state"
    key            = "prod/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "terraform-state-lock"
    encrypt        = true
  }
}
```

Benefits of remote state:
- Team collaboration (no local file sharing)
- State locking (prevents concurrent modifications)
- Versioning and history
- Encryption at rest

## Quiz

Fill in `quiz.txt` with correct Terraform commands. Run `bash grade.sh` when done.

```bash
# Open quiz.txt and fill in the answers
nano quiz.txt

# Grade your answers
bash grade.sh
```

## Grading

```bash
bash grade.sh
```
