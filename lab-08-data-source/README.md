# Lab 08: Data Sources

## Objectives

By the end of this lab you will be able to:

- Explain the difference between resources and data sources
- Use the `data` block to read an existing file
- Reference data source attributes in resources
- Understand the data source → resource dependency chain

---

## Background

### Resources vs Data Sources

| | Resource | Data Source |
|---|---|---|
| Declaration | `resource "type" "name"` | `data "type" "name"` |
| Purpose | **Creates** infrastructure | **Reads** existing infrastructure |
| Lifecycle | Created, updated, destroyed by Terraform | Read-only — Terraform never modifies it |
| State | Tracked in `terraform.tfstate` | Fetched on every plan/apply |

**Resources** are things Terraform owns and manages:

```hcl
resource "local_file" "my_file" {
  content  = "hello"
  filename = "./output/hello.txt"
}
```

**Data sources** read things that already exist — created by another system, another Terraform workspace, or manually:

```hcl
data "local_file" "existing" {
  filename = "./existing-data/source.txt"
}
```

### Data Source Syntax

```hcl
data "<provider_type>" "<local_name>" {
  # arguments to identify the existing resource
  filename = "./existing-data/source.txt"
}
```

Compare to resource syntax:

```hcl
resource "<provider_type>" "<local_name>" {
  # arguments to configure the new resource
}
```

### Referencing Data Sources

Reference data source attributes using `data.<type>.<name>.<attribute>`:

```hcl
data "local_file" "source_data" {
  filename = var.source_file_path
}

# Reference the content read from the file
locals {
  content   = data.local_file.source_data.content
  file_hash = data.local_file.source_data.content_md5
}

resource "local_file" "processed" {
  content  = "Processed from: ${data.local_file.source_data.filename}\n${local.content}"
  filename = "./output/processed.txt"
}
```

Terraform automatically understands that `local_file.processed` depends on `data.local_file.source_data` and reads the data source first.

---

## Step-by-Step

### 1. Inspect the Source File

The file `existing-data/source.txt` already exists before Terraform runs. This simulates real-world scenarios where you read configuration created outside of Terraform.

```bash
cat existing-data/source.txt
```

### 2. Initialize

```bash
cd /path/to/lab-08
terraform init
```

### 3. Preview

```bash
terraform plan
```

Notice: the plan shows `data.local_file.source_data` will be **read** (not created), and the two `local_file` resources will be created.

### 4. Apply

```bash
terraform apply
```

Type `yes` when prompted.

### 5. Inspect Outputs

```bash
terraform output line_count
terraform output content_md5
terraform output processed_file
```

### 6. Inspect Created Files

```bash
cat output/processed-output.txt
cat output/processed-metadata.txt
```

The processed file contains the original source content plus metadata (MD5, line count).

---

## What Happens If the Source File Changes

Data sources are re-read on every `terraform plan` and `terraform apply`. If the source file content changes, Terraform will detect a difference and update the downstream resources.

### Try It

1. Edit `existing-data/source.txt` — change the `version` line:

   ```
   version=2.2.0
   ```

2. Run `terraform apply`.

3. Terraform re-reads the data source, computes a new MD5, and recreates the output files with the updated content and hash.

### Other Common Data Source Use Cases

In real Terraform configurations, data sources are used to:

- Look up an AWS AMI ID by name/filter (`data "aws_ami"`)
- Read an IAM policy document (`data "aws_iam_policy_document"`)
- Fetch outputs from another Terraform state file (`data "terraform_remote_state"`)
- Look up a VPC by tag (`data "aws_vpc"`)

---

## Expected Outcomes

After `terraform apply`:

```
output/
  processed-output.txt    # contains source content + MD5 + line count
  processed-metadata.txt  # contains key=value metadata about the processing
```

The `existing-data/source.txt` file is **not** modified — it is only read.

---

## Grading

```bash
bash grade.sh
```
