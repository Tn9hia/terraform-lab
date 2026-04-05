# Lab 11: TLS Certificates

## Objectives

- Understand Public Key Infrastructure (PKI) concepts
- Use the Terraform TLS provider to generate keys and certificates
- Create a Certificate Authority (CA) key and self-signed certificate
- Generate a server Certificate Signing Request (CSR) and sign it with the CA
- Write PEM-encoded files to disk using the local provider

## PKI Concepts

### What is a Certificate Authority (CA)?

A CA is a trusted entity that issues digital certificates. When you create a self-signed CA, you become your own root of trust. All certificates signed by this CA will be trusted by anything that trusts the CA certificate.

### What is a CSR (Certificate Signing Request)?

A CSR is a message sent from an applicant to a CA requesting a certificate. It contains:
- The public key to be certified
- Identity information (common name, organization, etc.)
- DNS names and IP addresses the certificate should cover

### Certificate Chain

```
Root CA Certificate (self-signed)
    └── Server Certificate (signed by Root CA)
```

When a client verifies the server certificate, it checks:
1. Is the server cert signed by a trusted CA?
2. Is the CA cert in the trust store (or is it the root)?
3. Are the DNS names/IPs valid for this connection?

## TLS Provider Resources

| Resource | Purpose |
|---|---|
| `tls_private_key` | Generates an RSA or ECDSA private key |
| `tls_self_signed_cert` | Creates a self-signed certificate (used for CA) |
| `tls_cert_request` | Generates a Certificate Signing Request (CSR) |
| `tls_locally_signed_cert` | Signs a CSR with a CA key to produce a certificate |

## Step-by-Step Lab

### 1. Initialize Terraform

```bash
terraform init
```

This downloads the `hashicorp/tls` and `hashicorp/local` providers.

### 2. Review the Configuration

The `main.tf` creates:
- A 4096-bit RSA CA private key
- A self-signed CA certificate (valid for 365 days, `is_ca_certificate = true`)
- A 2048-bit RSA server private key
- A server CSR with DNS SANs (`server.example.com`, `localhost`) and IP SAN (`127.0.0.1`)
- A server certificate signed by the CA

### 3. Apply

```bash
terraform apply
```

Terraform will create 9 resources. The `output/` directory will be created automatically.

### 4. Inspect Output Files

```bash
ls -la output/
```

You should see:
```
output/ca.key       (permissions: 0600 - private!)
output/ca.crt
output/server.key   (permissions: 0600 - private!)
output/server.csr
output/server.crt
```

## Verifying Certificates with openssl

### Inspect the CA Certificate

```bash
openssl x509 -in output/ca.crt -text -noout
```

Look for:
- `Issuer` and `Subject` are identical (self-signed)
- `CA:TRUE` in the Basic Constraints extension
- Key usage includes `Certificate Sign`

### Inspect the Server Certificate

```bash
openssl x509 -in output/server.crt -text -noout
```

Look for:
- `Subject Alternative Name` listing `server.example.com`, `localhost`, and `127.0.0.1`
- `Issuer` matches the CA's subject

### Verify the Certificate Chain

```bash
openssl verify -CAfile output/ca.crt output/server.crt
```

Expected output:
```
output/server.crt: OK
```

### Verify Certificate Matches Private Key

```bash
# These two commands should produce the same hash if the key matches the cert
openssl x509 -noout -modulus -in output/server.crt | openssl md5
openssl rsa  -noout -modulus -in output/server.key | openssl md5
```

## Sensitive Outputs

Private keys are marked `sensitive = true` in `outputs.tf`. This means:
- Terraform will NOT display them in plan/apply output
- They are still stored in `terraform.tfstate` (protect this file!)
- You can reveal them explicitly: `terraform output -raw ca_key_pem`

```bash
# View all outputs (sensitive values shown as "(sensitive value)")
terraform output

# Reveal a specific sensitive output
terraform output -raw server_key_pem
```

## Important Notes

- **Keys are regenerated on each `terraform apply`** if no keepers are used. This is intentional for learning purposes.
- In production, use `keepers` in `tls_private_key` to prevent unnecessary key rotation.
- Never commit `ca.key` or `server.key` to version control.
- The `terraform.tfstate` file contains all sensitive values in plaintext — protect it accordingly.

## Expected Outcomes

After `terraform apply`, the `output/` directory contains 5 PEM files:

| File | Description | Permissions |
|---|---|---|
| `ca.key` | CA private key (RSA 4096-bit) | 0600 |
| `ca.crt` | CA self-signed certificate | default |
| `server.key` | Server private key (RSA 2048-bit) | 0600 |
| `server.csr` | Server certificate signing request | default |
| `server.crt` | Server certificate (signed by CA) | default |

## Grading

```bash
bash grade.sh
```
