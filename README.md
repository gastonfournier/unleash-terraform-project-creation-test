# Unleash Terraform Project Creation Test

This repository demonstrates how to create Unleash projects using Terraform with automated service account setup.

## 🚀 Quick Start

### Option 1: Manual Setup (Recommended for Enterprise Users)

If you already have an Unleash Enterprise instance and admin token:

1. **Edit `provider.tf`** and update the configuration:
   ```terraform
   provider "unleash" {
     base_url      = "https://your-unleash-instance.com"
     authorization = "your-admin-token-here"
   }
   ```

2. **Run Terraform**:
   ```bash
   terraform init
   terraform apply
   ```

### Option 2: Automated Service Account Setup

For testing or if you want to create dedicated service accounts:

1. **Set environment variables** (optional, defaults work with Docker setup):
   ```bash
   export UNLEASH_URL="https://your-unleash-instance.com"
   export UNLEASH_API_TOKEN="your-admin-token"
   ```

2. **Create service account and update provider**:
   ```bash
   make setup-service-account
   ```

3. **Run Terraform**:
   ```bash
   terraform init
   terraform apply
   ```

### Option 3: Local Testing with Docker

1. **Get a trial license** from [Unleash Enterprise](https://www.getunleash.io/plans/enterprise-payg-self-hosted)

2. **Start Unleash locally**:
   ```bash
   export UNLEASH_DEV_LICENSE="your-trial-license"
   docker-compose up -d
   ```

3. **Setup and run**:
   ```bash
   make setup-service-account
   terraform init
   terraform apply
   ```

## 🛠️ Available Commands

| Command | Description |
|---------|-------------|
| `make setup-service-account` | Create service account and update provider.tf |
| `make test-connection` | Test connection to Unleash |
| `make help` | Show all commands |

## 📝 What This Does

After running `terraform apply`, you'll see Unleash projects created in your instance. The Terraform configuration uses the Unleash provider to manage resources programmatically.

## � Links

- [Unleash Enterprise Trial](https://www.getunleash.io/plans/enterprise-payg-self-hosted)
- [Terraform Unleash Provider](https://registry.terraform.io/providers/Unleash/unleash/latest/docs)
