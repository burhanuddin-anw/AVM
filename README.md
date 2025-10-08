# Azure Verified Modules (AVM) Infrastructure

This Terraform configuration sets up an Azure infrastructure using Azure Verified Modules (AVM) with the following components:

- **Virtual Network** with multiple subnets for different workloads
- **Windows 10 Virtual Machine** for desktop workloads
- **Ubuntu Linux Virtual Machine** for server workloads
- **Azure Kubernetes Service (AKS)** cluster for containerized applications
- **Azure Key Vault** for securely storing secrets

## Prerequisites

- [Terraform](https://www.terraform.io/downloads.html) v1.0.0 or later
- [Azure CLI](https://docs.microsoft.com/en-us/cli/azure/install-azure-cli) installed and logged in
- Sufficient permissions on your Azure subscription

## Configuration

Edit the `terraform.tfvars` file to customize the deployment:

```hcl
# Windows VM Configuration
vm_admin_username   = "azureuser"
vm_size             = "Standard_B2ms"
windows_10_sku      = "win10-22h2-pro-g2"
vm_disk_size_gb     = 128

# Linux VM Configuration
linux_vm_admin_username = "azureuser"
linux_vm_ssh_public_key = "your-ssh-public-key"
linux_vm_size         = "Standard_B2s"
linux_vm_disk_size_gb = 30

# Network Configuration
vnet_address_space = ["10.0.0.0/16"]
subnet_address_prefixes = {
  default = ["10.0.1.0/24"]
  vm      = ["10.0.2.0/24"]
  aks     = ["10.0.3.0/24"]
  vm-sub  = ["10.0.4.0/24"]
}

# AKS Configuration
aks_kubernetes_version = "1.31.10"
aks_node_count        = 2
aks_vm_size           = "Standard_D2s_v3"
```

## Deployment

1. Initialize Terraform:
   ```bash
   terraform init
   ```

2. Review the execution plan:
   ```bash
   terraform plan
   ```

3. Apply the configuration:
   ```bash
   terraform apply
   ```

## Accessing the VMs

### Windows VM
- **RDP**: Use the RDP connection information output after deployment
- **Username**: As specified in `vm_admin_username`
- **Password**: Stored in Azure Key Vault

### Linux VM
- **SSH**: Use the SSH connection information output after deployment
- **Username**: As specified in `linux_vm_admin_username`
- **Authentication**: SSH key authentication

## Outputs

After deployment, the following outputs will be available:

- Windows VM public IP and RDP connection details
- Linux VM public IP and SSH connection details
- AKS cluster details
- Key Vault information

## Cleanup

To remove all created resources:

```bash
terraform destroy
```

## Security Notes

- The Windows VM password is stored in Azure Key Vault
- SSH key authentication is enforced for the Linux VM
- Network Security Groups (NSGs) are configured to allow only necessary traffic
- All resources are tagged with appropriate metadata
