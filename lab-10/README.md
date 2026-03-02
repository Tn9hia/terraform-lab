# Lab 10: Provisioners

## Objectives

By the end of this lab you will be able to:

- Explain what provisioners are and when to use them
- Use `null_resource` to run side effects without cloud infrastructure
- Use the `local-exec` provisioner to run commands on the local machine
- Use `triggers` to control when provisioners re-run

---

## Background

### What are Provisioners?

Provisioners are a **last-resort mechanism** for executing scripts or commands as part of resource creation or destruction. Terraform's official guidance is to prefer native provider resources whenever possible, and only use provisioners when no provider resource exists for the task.

Use provisioners for:
- Running initialization scripts during CI/CD bootstrapping
- Writing local files with computed values after infrastructure is created
- Triggering external systems (webhooks, notifications) — though dedicated providers are better

Avoid provisioners when:
- A provider resource already exists for the action (e.g., use `aws_s3_object` instead of a `local-exec` to upload a file)
- You need reliable, idempotent behavior (provisioners can fail silently and leave partial state)

### null_resource

`null_resource` is a resource with no real cloud infrastructure. It exists purely to run provisioners and carry state about whether triggers have changed:

```hcl
resource "null_resource" "my_task" {
  triggers = {
    version = var.app_version   # re-run when version changes
  }

  provisioner "local-exec" {
    command = "echo 'Running setup for version ${var.app_version}'"
  }
}
```

The resource has no attributes that Terraform manages — its only purpose is the side effects from its provisioners.

### local-exec

The `local-exec` provisioner runs a command on the **machine where Terraform is running** (your laptop or CI runner), not on the remote server:

```hcl
provisioner "local-exec" {
  command = "echo 'Hello from local-exec' > ./output/hello.txt"
}
```

For multi-line scripts, use a heredoc:

```hcl
provisioner "local-exec" {
  command = <<-SCRIPT
    mkdir -p ./output
    echo "Task: ${var.task_name}" > ./output/result.txt
    echo "Done at: $(date)" >> ./output/result.txt
  SCRIPT
}
```

### triggers

The `triggers` map controls when Terraform replaces a `null_resource`. When **any trigger value changes**, Terraform destroys and recreates the resource, which re-runs all provisioners:

```hcl
resource "null_resource" "task" {
  triggers = {
    task_name = var.task_name   # re-run if task_name changes
    run_tag   = var.run_tag     # re-run if run_tag changes
  }

  provisioner "local-exec" {
    command = "..."
  }
}
```

If trigger values are **unchanged** between applies, Terraform considers the resource up-to-date and does **not** re-run the provisioners.

---

## Step-by-Step

### 1. Initialize

```bash
cd /path/to/lab-10
terraform init
```

### 2. Apply (Initial)

```bash
terraform apply
```

Type `yes` when prompted. Observe the provisioner output in the terminal.

### 3. Inspect Output Files

```bash
cat output/timestamp.txt
cat output/static-task.txt
cat output/task-config.txt
```

### 4. Re-run with Changed run_tag (Triggers Change)

```bash
terraform apply -var="run_tag=v2"
```

The `timestamp_writer` resource is replaced because `run_tag` is a trigger value. The provisioner re-runs and the timestamp in `output/timestamp.txt` is updated.

### 5. Apply Again with No Changes

```bash
terraform apply -var="run_tag=v2"
```

Triggers are unchanged, so Terraform reports "No changes" and the provisioner does **not** re-run. The timestamp in `output/timestamp.txt` remains from the previous run.

### 6. Change task_name

```bash
terraform apply -var="task_name=new-task" -var="run_tag=v2"
```

Both `timestamp_writer` and `static_task` are replaced (each has `task_name` as a trigger).

---

## Hands-On Exercises

### Exercise 1: Observe Trigger Behavior

1. `terraform apply` — record the timestamp in `output/timestamp.txt`
2. `terraform apply` again — timestamp is unchanged (no trigger change)
3. `terraform apply -var="run_tag=v2"` — timestamp updates (trigger changed)
4. `terraform apply -var="run_tag=v2"` again — timestamp unchanged (same trigger value)

### Exercise 2: Add a New Trigger

Edit the `triggers` block in `null_resource.timestamp_writer`:

```hcl
triggers = {
  task_name = var.task_name
  run_tag   = var.run_tag
  timestamp = timestamp()   # WARNING: this re-runs on EVERY apply
}
```

Run `terraform apply` twice. Notice the provisioner re-runs every time because `timestamp()` always returns a new value.

Revert this change before continuing.

### Exercise 3: Provisioner Failure Behavior

Edit the provisioner command to include a failing command:

```hcl
command = "false && echo 'This will not run'"
```

Run `terraform apply`. Observe that Terraform marks the resource as "tainted" on failure — the next apply will attempt to recreate it.

Run `terraform apply` again. Terraform recreates the tainted resource.

Revert the failing command before continuing.

---

## Best Practices

1. **Prefer native resources**: If a Terraform provider has a resource for your action, use it instead of a provisioner.
2. **Use remote-exec sparingly**: `remote-exec` requires SSH/WinRM access and is fragile. Use cloud-init or user data scripts instead.
3. **Idempotency**: Provisioner scripts should be safe to run multiple times with the same result.
4. **Error handling**: Add error handling to scripts (`set -e` in bash) so failures are caught.
5. **Avoid sensitive values in commands**: Command lines can appear in logs. Use environment variables or files for secrets.

---

## Expected Outcomes

After `terraform apply`:

```
output/
  task-config.txt     # created by local_file resource
  timestamp.txt       # created by null_resource.timestamp_writer provisioner
  static-task.txt     # created by null_resource.static_task provisioner
```

---

## Grading

```bash
bash grade.sh
```
