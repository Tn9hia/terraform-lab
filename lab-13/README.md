# Lab 13: Built-in Functions

## Objectives

- Use 16 Terraform built-in functions across four categories
- Understand string manipulation functions
- Work with collection transformation functions
- Use encoding and decoding functions
- Generate dynamic file content with `templatefile()`

## Overview

Terraform provides a rich library of built-in functions. They can be called in any expression within your configuration. Functions are called with the syntax `function_name(arg1, arg2, ...)`.

## String Functions

| Function | Syntax | Example | Result |
|---|---|---|---|
| `upper` | `upper(string)` | `upper("hello")` | `"HELLO"` |
| `lower` | `lower(string)` | `lower("HELLO")` | `"hello"` |
| `replace` | `replace(string, search, replace)` | `replace("a-b", "-", "_")` | `"a_b"` |
| `format` | `format(spec, args...)` | `format("Hi %s", "world")` | `"Hi world"` |
| `trimspace` | `trimspace(string)` | `trimspace("  hi  ")` | `"hi"` |

## Collection Functions

| Function | Syntax | Description |
|---|---|---|
| `length` | `length(list)` | Count elements in a list, map, or string |
| `keys` | `keys(map)` | Return a sorted list of map keys |
| `values` | `values(map)` | Return a list of map values (same order as keys) |
| `merge` | `merge(map1, map2, ...)` | Merge maps; later maps override earlier ones |
| `flatten` | `flatten(list_of_lists)` | Flatten nested lists into a single list |
| `distinct` | `distinct(list)` | Remove duplicate elements |
| `concat` | `concat(list1, list2, ...)` | Combine multiple lists into one |

## Encoding Functions

| Function | Syntax | Description |
|---|---|---|
| `jsonencode` | `jsonencode(value)` | Convert any Terraform value to a JSON string |
| `jsondecode` | `jsondecode(string)` | Parse a JSON string into a Terraform value |
| `base64encode` | `base64encode(string)` | Encode a UTF-8 string to Base64 |

## Template Functions

### `templatefile(path, vars)`

Reads a file and renders it as a template, substituting variables. Useful for generating configuration files.

```hcl
resource "local_file" "config" {
  content  = templatefile("${path.module}/templates/server.tpl", {
    server_name = "my-server"
    port        = 8080
    features    = ["ssl", "compression"]
    tags        = { env = "prod" }
  })
  filename = "output/server.conf"
}
```

### Template Syntax Reference

| Syntax | Purpose | Example |
|---|---|---|
| `${variable}` | Variable interpolation | `name = ${server_name}` |
| `%{ for x in list }` | Loop over a list | `%{ for f in features }` |
| `%{ endfor }` | End a for loop | `%{ endfor }` |
| `%{~ }` | Trim whitespace/newline | `%{~ for f in features ~}` |
| `%{ for k, v in map }` | Loop over a map | `%{ for key, val in tags }` |

### The `~` Whitespace Trimmer

Adding `~` to a template directive strips whitespace (including newlines) before or after the directive:

```
%{ for feature in features ~}    <- trims newline after this line
${feature} = enabled
%{ endfor ~}                     <- trims newline after this line
```

Without `~`, each directive would add an extra blank line to the output.

## Step-by-Step Lab

### 1. Initialize and Apply

```bash
terraform init
terraform apply
```

### 2. Explore String Functions Output

```bash
cat output/01-string-functions.txt
```

You'll see the results of `upper`, `lower`, `replace`, `format`, and `trimspace`.

### 3. Explore Collection Functions Output

```bash
cat output/02-collection-functions.txt
```

Notice how `flatten` collapses `[["alpha","beta"],["gamma","delta"],["epsilon"]]` into a single list, and `distinct` removes duplicates from `["x","y","x","z","y","w"]`.

### 4. Explore Encoding Functions Output

```bash
cat output/03-encoding-functions.txt
```

See `jsonencode` producing a JSON string, `jsondecode` parsing it back, and `base64encode` encoding the server name.

### 5. Explore Template Output

```bash
cat output/04-template-output.txt
```

The `templates/server.tpl` file was rendered with the `template_vars` local, producing a real INI-style configuration file.

### 6. View the Summary

```bash
cat output/05-all-results.txt
```

### 7. Try Functions in the Terraform Console

```bash
terraform console
```

Then try:
```
> upper("hello world")
"HELLO WORLD"
> flatten([["a","b"],["c"]])
["a","b","c"]
> jsonencode({key = "value"})
"{\"key\":\"value\"}"
> exit
```

## Expected Outcomes

After `terraform apply`, the `output/` directory contains 5 files:

| File | Contents |
|---|---|
| `01-string-functions.txt` | Results of upper, lower, replace, format, trimspace |
| `02-collection-functions.txt` | Results of length, keys, values, merge, flatten, distinct, concat |
| `03-encoding-functions.txt` | Results of jsonencode, jsondecode, base64encode |
| `04-template-output.txt` | Rendered template from templates/server.tpl |
| `05-all-results.txt` | Summary of all 16 functions demonstrated |

## Grading

```bash
bash grade.sh
```
