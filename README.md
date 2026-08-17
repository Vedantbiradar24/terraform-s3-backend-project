# Infrastructure as Code with Terraform on AWS

This project provisions AWS infrastructure using Terraform with a secure, team-ready remote backend setup. It demonstrates core DevOps/IaC practices used in real-world environments.

## Architecture

- **VPC** with a public subnet, Internet Gateway, and route table
- **EC2 instance** deployed inside the public subnet
- **Security Group** allowing SSH (22) and HTTP (80) access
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

## Security Scanning

Ran a static analysis scan using Checkov before considering this deployment-ready:

```bash
checkov -d .
```

**Result:** 8 passed, 12 failed checks — findings included overly permissive security group rules (SSH/HTTP open to `0.0.0.0/0`), missing EBS encryption, IMDSv1 enabled instead of IMDSv2, and no VPC flow logging. These are common first-pass findings and reflect realistic hardening work needed before a production rollout.

## Tools Used

- **Terraform** — Infrastructure as Code
- **AWS** (VPC, EC2, S3, DynamoDB) — Cloud provider
- **Checkov** — Static security analysis for IaC

## Key Learnings

- Setting up and consuming a remote Terraform backend (S3 + DynamoDB locking)
- Structuring Terraform projects into reusable, logically separated components
- Interpreting and prioritizing static security scan findings
- Debugging real AWS provisioning errors (Free Tier instance eligibility, S3 bucket naming constraints, IAM/CLI credential setup)