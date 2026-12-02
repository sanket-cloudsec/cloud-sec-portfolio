# Hardened Cloud Infrastructure & Automated DevSecOps Pipeline

[![DevSecOps Container & IaC Security Gate](https://github.com/sanket-cloudsec/cloud-sec-portfolio/actions/workflows/devsecops-gate.yml/badge.svg)](https://github.com/sanket-cloudsec/cloud-sec-portfolio/actions/workflows/devsecops-gate.yml)

An end-to-end hardened AWS EC2 deployment and automated CI/CD container security pipeline built to enforce defense-in-depth across cloud IAM, Linux host configuration, container runtime privileges, and automated vulnerability gating.

---

## Architecture & Defense-in-Depth Layers
---

## Key Security Controls Implemented

### 1. AWS Cloud & Host Hardening
- **Identity & Access Management:** Locked down the AWS Root account with MFA and isolated daily operations to a dedicated IAM administrator account.
- **Network Perimeter & Host Firewall:** Restricted inbound SSH (`22/tcp`) strictly to a single trusted IP via AWS Security Groups and configured `ufw` to default-deny all incoming traffic.
- **SSH & Brute-Force Defense:** Disabled root login and password authentication in `/etc/ssh/sshd_config` and deployed `fail2ban` to automatically ban repeated failed SSH attempts.

### 2. Container Runtime & Image Hardening
- **Non-Root Execution (`UID 101`):** Built on `nginxinc/nginx-unprivileged:alpine` so the web server runs as an unprivileged user rather than `root`.
- **Immutable Runtime Flags:** Launched with `--read-only` root filesystem, isolated `tmpfs` mounts (`/tmp`, `/var/cache/nginx`, `/var/run`), `--cap-drop=ALL`, and `--security-opt=no-new-privileges`.
- **Container Health Monitoring:** Added an explicit `HEALTHCHECK` instruction in the `Dockerfile` to satisfy IaC security checks (`DS-0026`).

### 3. Automated CI/CD Security Gating (Shift-Left)
- Configured `.github/workflows/devsecops-gate.yml` using `aquasecurity/trivy-action` to scan both the `Dockerfile` and the built container image on every push and pull request, automatically failing the build (`exit-code: '1'`) if any `HIGH` or `CRITICAL` vulnerabilities are detected.

---

## Vulnerability Remediation Results (Before vs. After)

| Metric | Initial Build (`v1`) | Hardened Build (`v2`) | Remediation Applied |
| :--- | :---: | :---: | :--- |
| **Critical CVEs** | 1 (`CVE-2026-111497` in `brotli-libs`) | **0** | Patched Alpine base packages (`apk upgrade --no-cache`) |
| **High CVEs** | 26 (`libxml2`, `openssl`, `curl`, `musl`, `zlib`) | **0** | Updated Alpine 3.24 security repositories during build |
| **Dockerfile Misconfigs** | 1 (`DS-0026`: Missing `HEALTHCHECK`) | **0** | Added native HTTP `HEALTHCHECK` probe |
| **Container Runtime User** | `UID 101` (Unprivileged) | **`UID 101` (Unprivileged)** | Enforced `--read-only` + `--cap-drop=ALL` |

---

## Repository Structure

- `.github/workflows/devsecops-gate.yml` — Automated GitHub Actions CI/CD Trivy IaC and image vulnerability gate.
- `Dockerfile` — Hardened non-root Alpine Nginx image definition with package patching and `HEALTHCHECK`.
- `index.html` — Static web payload served from the read-only container.
- `trivy-after-report.txt` — Verified Trivy scan output confirming zero `HIGH` or `CRITICAL` findings.
