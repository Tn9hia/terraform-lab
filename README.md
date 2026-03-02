# Terraform Practice Labs

A comprehensive hands-on learning suite for Terraform using **local providers only** — no cloud accounts required.

## Prerequisites

- Terraform >= 1.0 installed (`terraform -version`)
- Bash shell (macOS/Linux)
- No AWS/GCP/Azure accounts needed

## Learning Path

| Lab | Topic | Difficulty | Providers |
|-----|-------|:----------:|-----------|
| [01](./lab-01/) | Hello Terraform | ⭐ Beginner | local |
| [02](./lab-02/) | Variables & Outputs | ⭐ Beginner | local |
| [03](./lab-03/) | Locals & Expressions | ⭐ Beginner | local, random |
| [04](./lab-04/) | Random Provider | ⭐ Beginner | random, local |
| [05](./lab-05/) | Count & Conditionals | ⭐⭐ Intermediate | local |
| [06](./lab-06/) | for_each | ⭐⭐ Intermediate | local |
| [07](./lab-07/) | Modules | ⭐⭐ Intermediate | local |
| [08](./lab-08/) | Data Sources | ⭐⭐ Intermediate | local |
| [09](./lab-09/) | Lifecycle & depends_on | ⭐⭐ Intermediate | null, local |
| [10](./lab-10/) | Provisioners | ⭐⭐ Intermediate | null, local |
| [11](./lab-11/) | TLS Certificates | ⭐⭐⭐ Advanced | tls, local |
| [12](./lab-12/) | Workspaces | ⭐⭐⭐ Advanced | local, random |
| [13](./lab-13/) | Built-in Functions | ⭐⭐⭐ Advanced | local, random |
| [14](./lab-14/) | Module Composition | ⭐⭐⭐ Advanced | local, random, null |
| [15](./lab-15/) | State Operations | ⭐⭐⭐ Advanced | local, random |

## Quick Start

```bash
cd lab-01
terraform init
terraform apply
bash grade.sh
```

## Completing a Lab

Each lab directory contains:

| File | Purpose |
|------|---------|
| `README.md` | Objectives, step-by-step instructions, expected outcomes |
| `main.tf` | Main Terraform configuration (starter code) |
| `variables.tf` | Input variable definitions |
| `outputs.tf` | Output value definitions |
| `grade.sh` | Automated grading — run after `terraform apply` |

## Grading All Labs

```bash
bash grade-all.sh

# For verbose output showing individual check results:
VERBOSE=1 bash grade-all.sh
```

## Terraform Cheat Sheet

```bash
terraform init          # Download providers, initialize working directory
terraform validate      # Check configuration syntax
terraform fmt           # Format configuration files
terraform plan          # Preview changes (dry run)
terraform apply         # Create/update resources
terraform apply -auto-approve  # Apply without confirmation prompt
terraform destroy       # Remove all managed resources
terraform output        # Show output values
terraform state list    # List resources in state
terraform workspace list  # List workspaces
```

## Tips for Success

1. **Always `terraform init` first** — sets up the provider plugins
2. **Read `terraform plan` output** — understand what will change before applying
3. **State is important** — don't manually delete `terraform.tfstate`
4. **`terraform destroy` is your friend** — clean up between experiments
5. **Check `grade.sh` output** — it tells you exactly what's missing

## Provider Versions Used

| Provider | Version |
|----------|---------|
| hashicorp/local | ~> 2.4 |
| hashicorp/null | ~> 3.0 |
| hashicorp/random | ~> 3.0 |
| hashicorp/tls | ~> 4.0 |
