# Lab 14: Module Composition

## Objectives

- Understand how to compose multiple Terraform modules together
- Pass outputs from one module as inputs to another (output chaining)
- Observe how Terraform automatically resolves the dependency graph
- Simulate a three-tier architecture using only local providers

## Three-Tier Architecture

This lab simulates a classic three-tier architecture using three modules:

| Layer | Module | Depends On |
|---|---|---|
| Network | `network-sim` | Nothing (foundation layer) |
| Application | `app-sim` | `network-sim` (needs `network_id`) |
| Database | `db-sim` | `network-sim` + `app-sim` (needs both IDs) |

## Output Chaining

Output chaining is how modules communicate. A module exposes values via `outputs.tf`, and the root configuration passes those values to other modules as input variables.

### Dependency Diagram

```
network-sim ──→ app-sim ──→ db-sim
    │               │
    │ network_id    │ app_id
    │               │
    └───────────────┴──→ db-sim
```

### In Code

```hcl
# Layer 1: Network produces network_id
module "network" {
  source     = "./modules/network-sim"
  env        = local.env
  output_dir = local.output_dir
}

# Layer 2: App receives network_id from network module
module "app" {
  source     = "./modules/app-sim"
  env        = local.env
  network_id = module.network.network_id  # Output chaining!
  output_dir = local.output_dir
}

# Layer 3: DB receives IDs from both network and app modules
module "db" {
  source     = "./modules/db-sim"
  env        = local.env
  app_id     = module.app.app_id          # Output chaining!
  network_id = module.network.network_id  # Output chaining!
  output_dir = local.output_dir
}
```

Terraform reads these references and automatically builds a dependency graph — it knows it must create `network` before `app`, and both `network` and `app` before `db`.

## Module Structure

```
lab-14/
├── main.tf              # Root: composes all three modules
├── variables.tf
├── outputs.tf
└── modules/
    ├── network-sim/
    │   ├── main.tf      # Creates network config files
    │   ├── variables.tf # Inputs: env, vpc_cidr, output_dir
    │   └── outputs.tf   # Outputs: network_id, vpc_id, vpc_cidr
    ├── app-sim/
    │   ├── main.tf      # Creates app config files
    │   ├── variables.tf # Inputs: env, app_name, network_id, output_dir
    │   └── outputs.tf   # Outputs: app_id, app_name, connection_string
    └── db-sim/
        ├── main.tf      # Creates db config files
        ├── variables.tf # Inputs: env, db_name, app_id, network_id, output_dir
        └── outputs.tf   # Outputs: db_id, db_endpoint
```

## Step-by-Step Lab

### 1. Initialize

```bash
terraform init
```

Terraform downloads providers for all modules. Module sources are resolved from local paths.

### 2. Plan

```bash
terraform plan
```

Observe the plan — Terraform lists resources from all three modules. Notice the dependency ordering.

### 3. Apply

```bash
terraform apply
```

Watch the output — Terraform creates resources in dependency order:
1. `module.network` resources first
2. `module.app` resources (after network completes)
3. `module.db` resources (after both network and app complete)
4. `local_file.architecture` last (explicit `depends_on`)

### 4. Inspect Output Files

```bash
ls output/
cat output/architecture.txt
```

The `architecture.txt` file contains IDs from all three modules, showing the chaining worked.

### 5. Visualize the Dependency Graph

```bash
terraform graph | dot -Tsvg > graph.svg
```

(Requires `graphviz` — install with `brew install graphviz` on macOS.)

Or view the text graph:
```bash
terraform graph
```

### 6. Inspect Module Outputs

```bash
terraform output network_id
terraform output app_connection
terraform output db_endpoint
```

Notice how `app_connection` and `db_endpoint` both contain the `network_id` embedded in their values — the chaining is visible in the output.

## Key Concepts

### Module Sources

This lab uses local paths (`./modules/network-sim`). In production, modules can come from:
- Terraform Registry: `source = "hashicorp/consul/aws"`
- Git repos: `source = "git::https://github.com/org/repo.git//modules/vpc"`
- Local paths: `source = "./modules/my-module"`

### Provider Inheritance

Child modules inherit providers from the root unless explicitly configured otherwise. The `required_providers` blocks in module `main.tf` files declare what providers the module needs.

### Module Versioning

When using registry or Git sources, pin versions:
```hcl
module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "~> 5.0"
}
```

## Expected Outcomes

After `terraform apply`, the `output/` directory contains:

| File | Module | Contents |
|---|---|---|
| `dev-network.cfg` | network-sim | Network ID, VPC CIDR, subnet, gateway |
| `dev-vpc.cfg` | network-sim | VPC ID and CIDR |
| `dev-app.cfg` | app-sim | App ID, network ID, port, replicas |
| `dev-app-env.cfg` | app-sim | Environment variables for the app |
| `dev-db.cfg` | db-sim | DB ID, app ID, network ID, host, port |
| `architecture.txt` | root | Summary of all three layers with chained IDs |

## Grading

```bash
bash grade.sh
```
