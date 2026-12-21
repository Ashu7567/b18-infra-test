# ☁️ b18-infra-test

Terraform infrastructure repository for provisioning Azure resources using reusable modules and environment-specific configurations.

## 📁 Repository Structure

```text
.
├── environments/
│   └── preprod/
│       ├── main.tf
│       ├── terraform.tfvars
│       └── variables.tf
└── modules/
    ├── azure_resource_group/
    │   ├── main.tf
    │   └── variable.tf
    └── azurerm_storage/
        ├── main.tf
        └── variable.tf
```

## 🧩 Modules

### 📦 `modules/azure_resource_group`

Creates Azure Resource Groups using `for_each` over `var.resource_groups`.

- **Input variable**: `resource_groups` — map of objects with:
  - `name`: Resource group name
  - `location`: Azure region

### 💾 `modules/azurerm_storage`

Creates Storage Accounts using `for_each` over `var.storage_accounts`.

- **Input variable**: `storage_accounts` — map of objects with:
  - `name`: Storage account name
  - `resource_group_name`: Target resource group name
  - `location`: Azure region
  - `account_tier`: Storage account tier (e.g., `Standard`)
  - `account_replication_type`: Replication type (e.g., `LRS`)

## 🌍 Environments

### 🧪 `environments/preprod`

Calls both `azure_resource_group` and `azurerm_storage` modules. The `terraform.tfvars` file currently defines:

- **Resource Group (`rg1`)**: `rg-preprod` in `East US`
- **Storage Account (`sa1`)**: `stpreprod7567` in `rg-preprod` (`East US`, `Standard`, `LRS`)

## 🚀 Usage

1. Navigate to the target environment directory:

   ```bash
   cd environments/preprod
   ```

2. Initialize Terraform:

   ```bash
   terraform init
   ```

3. Preview the execution plan:

   ```bash
   terraform plan
   ```

4. Apply the configuration:

   ```bash
   terraform apply
   ```

## 🛠️ Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/install)
- An authenticated Azure CLI session (`az login`) and an `azurerm` provider configuration for your subscription.
