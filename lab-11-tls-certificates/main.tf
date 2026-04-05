terraform {
  required_providers {
    tls = {
      source  = "hashicorp/tls"
      version = "~> 4.0"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.4"
    }
  }
}

# ── Certificate Authority ──────────────────────────────────────────────────

resource "tls_private_key" "ca_key" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "tls_self_signed_cert" "ca_cert" {
  private_key_pem   = tls_private_key.ca_key.private_key_pem
  is_ca_certificate = true

  validity_period_hours = var.validity_days * 24

  subject {
    common_name  = "${var.org_name} Root CA"
    organization = var.org_name
  }

  allowed_uses = [
    "cert_signing",
    "key_encipherment",
    "digital_signature",
    "crl_signing",
  ]
}

# ── Server Certificate ─────────────────────────────────────────────────────

resource "tls_private_key" "server_key" {
  algorithm = "RSA"
  rsa_bits  = 2048
}

resource "tls_cert_request" "server_csr" {
  private_key_pem = tls_private_key.server_key.private_key_pem

  subject {
    common_name  = var.server_dns
    organization = var.org_name
  }

  dns_names    = [var.server_dns, "localhost"]
  ip_addresses = ["127.0.0.1"]
}

resource "tls_locally_signed_cert" "server_cert" {
  cert_request_pem   = tls_cert_request.server_csr.cert_request_pem
  ca_private_key_pem = tls_private_key.ca_key.private_key_pem
  ca_cert_pem        = tls_self_signed_cert.ca_cert.cert_pem

  validity_period_hours = var.validity_days * 24

  allowed_uses = [
    "key_encipherment",
    "digital_signature",
    "server_auth",
  ]
}

# ── Write PEM Files ────────────────────────────────────────────────────────

resource "local_file" "ca_key_pem" {
  content         = tls_private_key.ca_key.private_key_pem
  filename        = "${path.module}/output/ca.key"
  file_permission = "0600"
}

resource "local_file" "ca_cert_pem" {
  content  = tls_self_signed_cert.ca_cert.cert_pem
  filename = "${path.module}/output/ca.crt"
}

resource "local_file" "server_key_pem" {
  content         = tls_private_key.server_key.private_key_pem
  filename        = "${path.module}/output/server.key"
  file_permission = "0600"
}

resource "local_file" "server_csr_pem" {
  content  = tls_cert_request.server_csr.cert_request_pem
  filename = "${path.module}/output/server.csr"
}

resource "local_file" "server_cert_pem" {
  content  = tls_locally_signed_cert.server_cert.cert_pem
  filename = "${path.module}/output/server.crt"
}
