# Infrastructure as Code with Terraform on AWS

This project provisions AWS infrastructure using Terraform with a secure, team-ready remote backend setup. It demonstrates core DevOps/IaC practices used in real-world environments.

## Architecture

- **VPC** with a public subnet, Internet Gateway, route table, and flow logging enabled
- **EC2 instance** deployed inside the public subnet with a scoped IAM role, EBS encryption, IMDSv2 enforced, and detailed monitoring on
- **Security Group** allowing SSH (restricted to a single admin IP) and HTTP (80) access, with the VPC's default security group locked down
- **IAM roles** for the EC2 instance and for VPC Flow Logs, following least-privilege principles
- **Remote State Management** using S3 (versioned + encrypted) with **DynamoDB** for state locking
- **Security scanning** with Checkov to catch misconfigurations before deployment

## Project Structure

```
terraform-s3-backend-project/
├── backend-setup/     # Provisions S3 bucket + DynamoDB table for remote state
│   ├── main.tf
│   └── outputs.tf
├── infra/              # Main infrastructure (VPC, EC2, SG) using remote backend
│   ├── backend.tf
│   ├── main.tf
│   ├── variables.tf
│   └── outputs.tf
└── README.md
```

## Why Remote State?

By default, Terraform stores state locally — which breaks down the moment more than one person works on the same infrastructure. This project solves that by:
- Storing state in an **S3 bucket** (versioned + encrypted) so it's centralized and recoverable
- Using **DynamoDB** to lock the state file during `apply`, preventing two people from making conflicting changes at the same time

## How to Run

**1. Set up the backend (one-time):**
```bash
cd backend-setup
terraform init
terraform apply
```

**2. Deploy the infrastructure:**
```bash
cd ../infra
terraform init
terraform plan
terraform apply
```

## Security Scanning & Hardening

Ran a static analysis scan using Checkov before considering this deployment-ready:

```bash
checkov -d .
```

**Initial scan:** 8 passed, 12 failed checks — findings included overly permissive security group rules (SSH open to `0.0.0.0/0`), missing EBS encryption, IMDSv1 enabled instead of IMDSv2, no VPC flow logging, and no IAM role attached to the instance.

**Remediation applied:**
- Restricted SSH ingress to a single admin IP instead of the whole internet
- Added descriptions to every security group rule
- Enabled EC2 detailed monitoring, EBS encryption, and enforced IMDSv2
- Attached a scoped IAM role + instance profile to the EC2 instance
- Enabled VPC Flow Logs (via CloudWatch Logs) with a dedicated least-privilege IAM role and 365-day retention
- Locked down the VPC's default security group to deny all traffic
- Scoped the flow-log IAM policy's resource to the specific log group ARN instead of `*`

**Final scan:** 37 passed, 5 failed. The remaining 5 findings are deliberate trade-offs for a public-facing web server: an internet-reachable subnet and port 80 ingress (required for a web server to be reachable), unrestricted egress (needed for OS/package updates), EBS-optimization (auto-handled by modern instance types), and KMS encryption on the log group (skipped to avoid extra KMS key management overhead for a learning project).

## Tools Used

- **Terraform** — Infrastructure as Code
- **AWS** (VPC, EC2, S3, DynamoDB) — Cloud provider
- **Checkov** — Static security analysis for IaC

## Key Learnings

- Setting up and consuming a remote Terraform backend (S3 + DynamoDB locking)
- Structuring Terraform projects into reusable, logically separated components
- Interpreting and prioritizing static security scan findings
- Debugging real AWS provisioning errors (Free Tier instance eligibility, S3 bucket naming constraints, IAM/CLI credential setup)