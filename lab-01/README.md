# Lab 01: Hello Terraform

## Objectives

By the end of this lab, you will be able to:

- Understand and execute the core Terraform workflow: **init → plan → apply → destroy**
- Create your first Terraform resource using the `local_file` resource type
- Read Terraform output values
- Understand what state files are and why they matter

---

## Prerequisites

- Terraform >= 1.0 installed (`terraform version` to verify)
- A terminal / shell environment

---

## Configuration Overview

The `main.tf` file in this lab contains two blocks:

**`terraform` block** — declares the required provider. We use the `local` provider (from HashiCorp) to create files on your local filesystem without needing cloud credentials.

```hcl
terraform {
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.4"
    }
  }
}
```

**`resource` block** — defines a single `local_file` resource named `hello`. Terraform will create a file at `output/hello.txt` with the content `"Hello, Terraform!"`.

```hcl
resource "local_file" "hello" {
  content  = "Hello, Terraform!"
  filename = "${path.module}/output/hello.txt"
}
```

`${path.module}` is a built-in Terraform reference that resolves to the directory containing the current `.tf` file.

---

## Step-by-Step Instructions

### Step 1: Explore the Configuration

Before running any Terraform commands, read through the configuration:

```bash
cat main.tf
cat outputs.tf
```

Notice the structure: provider declaration, then resource definition.

### Step 2: Initialize — `terraform init`

```bash
terraform init
```

This command:
- Downloads the `hashicorp/local` provider plugin into a `.terraform/` directory
- Creates a `.terraform.lock.hcl` file that locks provider versions
- Must be run once before any other Terraform commands

You should see output ending with: `Terraform has been successfully initialized!`

### Step 3: Plan — `terraform plan`

```bash
terraform plan
```

This command shows what Terraform **will do** without making any changes. Look for lines starting with `+` (create) indicators. You should see that one `local_file.hello` resource will be created.

The plan is a safe, read-only operation — run it as often as you like.

### Step 4: Apply — `terraform apply`

```bash
terraform apply
```

Terraform will show the plan again and prompt for confirmation. Type `yes` and press Enter.

```
Do you want to perform these actions?
  Terraform will perform the actions described above.
  Only 'yes' will be accepted to approve.

  Enter a value: yes
```

After apply completes, Terraform creates:
- `output/hello.txt` — the actual file resource
- `terraform.tfstate` — the state file tracking what Terraform manages

### Step 5: Verify the Results

Check the file was created:

```bash
cat output/hello.txt
```

Expected output:
```
Hello, Terraform!
```

View the Terraform outputs:

```bash
terraform output
```

You should see both `hello_file_path` and `hello_file_content` values.

### Step 6: Destroy — `terraform destroy`

```bash
terraform destroy
```

Type `yes` to confirm. Terraform will remove the `output/hello.txt` file and update the state file to reflect that no resources are managed.

---

## Expected Outcomes

After a successful `terraform apply`:

| Item | Expected Value |
|------|---------------|
| `output/hello.txt` content | `Hello, Terraform!` |
| `terraform output hello_file_path` | Full path to `output/hello.txt` |
| `terraform output hello_file_content` | `Hello, Terraform!` |
| `terraform.tfstate` | JSON file tracking resource state |

---

## Key Concepts

| Concept | Description |
|---------|-------------|
| **Provider** | A plugin that lets Terraform manage a specific set of resources (e.g., AWS, Azure, `local`) |
| **Resource** | The fundamental building block — declares an infrastructure object to create/manage |
| **State File** | `terraform.tfstate` — JSON file that maps Terraform config to real-world resources |
| **Plan** | A preview of changes Terraform will make; always safe to run |
| **Apply** | Executes the plan and makes real changes to infrastructure |
| **Destroy** | Removes all resources managed by the current configuration |

---

> Run `bash grade.sh` to check your work.
