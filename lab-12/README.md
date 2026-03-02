# Lab 12: Workspaces

## Objectives

- Understand Terraform workspaces as isolated state namespaces
- Use `terraform.workspace` to drive environment-specific configuration
- Create and switch between workspaces (default, dev, staging, prod)
- Observe how the same configuration produces different outputs per workspace

## What are Workspaces?

Terraform workspaces allow multiple distinct state files to be associated with a single configuration directory. Each workspace has its own `terraform.tfstate`, so resources created in one workspace are completely isolated from another.

Think of workspaces as named instances of your infrastructure configuration. The code is the same; the state (and therefore the deployed resources) are separate.

### Key Behavior

- The `default` workspace always exists and cannot be deleted
- Workspace state is stored in `terraform.tfstate.d/<workspace>/terraform.tfstate`
- The current workspace name is available via `terraform.workspace`
- Each workspace can have completely different resource values based on configuration maps

## Workspace Commands

| Command | Description |
|---|---|
| `terraform workspace list` | List all workspaces (current marked with `*`) |
| `terraform workspace new <name>` | Create a new workspace and switch to it |
| `terraform workspace select <name>` | Switch to an existing workspace |
| `terraform workspace show` | Print the current workspace name |
| `terraform workspace delete <name>` | Delete a workspace (must be empty / not current) |

## Step-by-Step Lab

### Step 1: Default Workspace

```bash
terraform init
terraform apply
```

- Creates `output/default-config.txt` with `replicas=1`, `log_level=DEBUG`
- Creates `output/workspace-info.txt`
- Check: `terraform workspace show` prints `default`

### Step 2: Create and Apply dev Workspace

```bash
terraform workspace new dev
terraform apply
```

- Creates `output/dev-config.txt` (same replicas=1 as default — dev config matches)
- State is stored in `terraform.tfstate.d/dev/`

### Step 3: Create and Apply staging Workspace

```bash
terraform workspace new staging
terraform apply
```

- Creates `output/staging-config.txt` with `replicas=2`, `log_level=INFO`
- Notice the difference from dev!

### Step 4: Create and Apply prod Workspace

```bash
terraform workspace new prod
terraform apply
```

- Creates `output/prod-config.txt` with `replicas=5`, `log_level=WARN`

### Step 5: Switch Back to Default

```bash
terraform workspace select default
terraform workspace show
```

### Step 6: Compare Configs

```bash
diff output/default-config.txt output/prod-config.txt
```

You'll see differences in `replicas`, `log_level`, `debug`, `color`, and `env_id`.

## How It Works

The `main.tf` uses a `locals` map keyed by workspace name:

```hcl
env_configs = {
  default = { replicas = 1, log_level = "DEBUG",  debug = true,  color = "gray"   }
  dev     = { replicas = 1, log_level = "DEBUG",  debug = true,  color = "blue"   }
  staging = { replicas = 2, log_level = "INFO",   debug = false, color = "yellow" }
  prod    = { replicas = 5, log_level = "WARN",   debug = false, color = "red"    }
}

config = lookup(local.env_configs, local.environment, local.env_configs["dev"])
```

`terraform.workspace` returns the current workspace name, which drives the lookup.

## State File Locations

```
lab-12/
├── terraform.tfstate              # default workspace state
└── terraform.tfstate.d/
    ├── dev/
    │   └── terraform.tfstate      # dev workspace state
    ├── staging/
    │   └── terraform.tfstate      # staging workspace state
    └── prod/
        └── terraform.tfstate      # prod workspace state
```

## Workspaces vs Separate Directories

| Approach | Workspaces | Separate Directories |
|---|---|---|
| Code reuse | Same code, different state | Code may diverge |
| State isolation | Yes (per workspace) | Yes (per directory) |
| Variable overrides | Driven by `terraform.workspace` | Via `.tfvars` files |
| Best for | Similar environments, same infra shape | Environments with different resources |
| Recommended for | Learning, simple multi-env setups | Production multi-environment setups |

> Note: HashiCorp now recommends separate directories (or Terraform Cloud workspaces) over local workspaces for production use.

## Grading

```bash
bash grade.sh
```
