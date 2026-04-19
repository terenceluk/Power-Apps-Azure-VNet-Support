# Power Apps Azure VNet Support

Terraform configurations for building Azure networking required for Power Platform VNet injection and for creating the associated Power Platform enterprise policy.

This repository covers two related concerns:

- Azure network resources used by Power Platform workloads, including VNets, delegated subnets, route tables, NSGs, and private DNS zone links.
- A Power Platform enterprise policy created through the `azapi` provider to enable `NetworkInjection` against those VNets and subnets.

## Repository Layout

### `Dev/`

End-to-end deployment for a development environment. This stack provisions the Azure network resources and then creates the Power Platform enterprise policy using outputs from the deployed VNets and subnets.

Use this folder when you want Terraform to manage both the Azure networking layer and the enterprise policy in one deployment.

### `Enterprise-Policy/`

Policy-only deployment. This stack assumes the VNets and delegated subnets already exist and only creates the Power Platform enterprise policy using explicit VNet IDs and subnet names supplied through variables.

Use this folder when networking is managed elsewhere and you only need the enterprise policy.

### `Enterprise-Policy-Single-TF/`

Single-file example of the Power Platform enterprise policy resource. This is useful as a reference implementation or for quick prototyping, but it is less reusable than the parameterized configuration in `Enterprise-Policy/`.

### `networking-modules_v2/`

Reusable Terraform modules for core Azure networking resources:

- `vnet`
- `subnet`
- `nsg`
- `nsg-assignment`
- `route-table`
- `route-table-assignment`
- `ip-group`

### `modules/vnet_dns_link/`

Helper module for linking VNets to existing private DNS zones, including cross-subscription scenarios.

## What The `Dev` Stack Deploys

The `Dev` configuration orchestrates the following flow:

1. Create or import resource groups based on `resource_group_mode`.
2. Create VNets from `vnet_configs`.
3. Create delegated subnets from `assignments`.
4. Create route tables and attach them to subnets when configured.
5. Create NSGs and attach them to subnets when configured.
6. Link VNets to private DNS zones.
7. Create the Power Platform enterprise policy that references the deployed VNets and delegated subnets.

The subnet delegation used here is `Microsoft.PowerPlatform/enterprisePolicies`, which is required for Power Platform VNet injection scenarios.

## Prerequisites

- Terraform 1.x
- Azure access with permission to manage:
  - Resource groups
  - Virtual networks and subnets
  - Route tables
  - Network security groups
  - Private DNS zone virtual network links
  - Power Platform enterprise policies
- The Terraform providers declared by the repo:
  - `hashicorp/azurerm` `4.2.0`
  - `Azure/azapi` `~> 2.0`
- Existing private DNS zones if you plan to use `dns_links`
- Correct Azure subscription IDs and backend configuration for your environment

## Provider Model

The repository uses two `azurerm` provider configurations in the multi-resource stacks:

- Default `azurerm` provider for the primary subscription where VNets and the enterprise policy are created.
- Aliased `azurerm.cross_sub` provider for resources that may live in a different subscription, such as shared private DNS zones.

This pattern allows VNet resources to be created in one subscription while linking them to DNS zones hosted in a shared hub subscription.

## How To Use

### Option 1: Deploy Network And Policy Together

Run Terraform from `Dev/` if you want one stack to manage both the Azure networking resources and the Power Platform enterprise policy.

```bash
cd Dev
terraform init
terraform plan -var-file="dev.tfvars"
terraform apply -var-file="dev.tfvars"
```

### Option 2: Deploy Only The Enterprise Policy

Run Terraform from `Enterprise-Policy/` if the VNets and delegated subnets already exist.

```bash
cd Enterprise-Policy
terraform init
terraform plan -var-file="dev.tfvars"
terraform apply -var-file="dev.tfvars"
```

### Option 3: Use The Single-File Reference

Review `Enterprise-Policy-Single-TF/main.tf` for a compact example of the `azapi_resource` required to create a Power Platform enterprise policy for network injection.

## Key Input Variables

### `Dev/`

- `vnet_configs`: VNet definitions, including address space, location, resource group name, and whether the resource group should be created or imported.
- `assignments`: Subnet definitions and optional NSG and route table associations.
- `route_table_configs`: Route table definitions and routes.
- `nsg_configs`: NSG definitions and security rules.
- `dns_links`: Private DNS zone links for the deployed VNets.
- `enterprise_policy_name`: Name of the Power Platform enterprise policy.
- `policy_kind`: Enterprise policy kind. This repo is configured for `NetworkInjection`.
- `health_status`: Initial health value sent to the Power Platform resource.

### `Enterprise-Policy/`

- `subscription_id`: Subscription that will host the enterprise policy.
- `resource_group_name`: Resource group that will contain the policy.
- `location`: Azure region for the policy resource.
- `virtual_networks`: List of VNet resource IDs and subnet names exposed to Power Platform.
- `enterprise_policy_name`: Policy name.

## Example Scenario In This Repo

The sample development configuration shows a dual-region pattern:

- One VNet in Canada Central
- One VNet in Canada East
- One delegated subnet per VNet
- Route table and NSG attached to each subnet
- Private DNS links into shared hub-hosted zones
- A single Power Platform enterprise policy referencing both VNets

This is a useful model when Power Platform needs controlled outbound connectivity and name resolution into existing Azure private networking patterns.

## State And Secrets

The Terraform configurations use an `azurerm` backend. Before using this repository in a real environment, review and update:

- Backend storage account settings
- State file key names
- Subscription IDs
- Any credentials or secrets handling approach

For production use, prefer environment-based authentication and avoid committing live secrets or access keys into source control.

## Notes And Caveats

- The Power Platform enterprise policy resource is created through `Microsoft.PowerPlatform/enterprisePolicies@2020-10-30-preview` using the `azapi` provider.
- `schema_validation_enabled` is disabled in the configurations to accommodate preview API behavior.
- The policy-only configuration is the safer choice when networking is managed by a separate platform team.
- The full `Dev` stack is the better fit when application and network provisioning are owned together.

## Contributing

When extending this repo:

- Keep reusable networking logic in modules.
- Prefer parameterized `.tfvars` files over hardcoded environment values.
- Keep the enterprise policy inputs aligned with the delegated subnets that Power Platform will use.
- Validate changes with `terraform plan` in the relevant folder before applying.

## Next Improvements

Useful follow-up enhancements for this repository would be:

- Replace hardcoded backend and provider values with variables or documented environment configuration.
- Add example `tfvars` files with sanitized values.
- Add CI validation for `terraform fmt`, `terraform validate`, and `terraform plan`.
- Document required Azure RBAC roles for networking and Power Platform policy deployment.