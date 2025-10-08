# Network Security Group for VMs
resource "azurerm_network_security_group" "windows_vm_nsg" {
  name                = "nsg-windows-vm-${var.suffix}"
  location            = var.location
  resource_group_name = var.resource_group_name
  
  lifecycle {
    prevent_destroy = false
    ignore_changes = [
      tags
    ]
  }

  security_rule {
    name                        = "AllowRDP"
    priority                    = 1001
    direction                   = "Inbound"
    access                      = "Allow"
    protocol                    = "Tcp"
    source_port_range           = "*"
    destination_port_range      = "3389"
    source_address_prefixes     = var.allowed_rdp_source_addresses
    destination_address_prefix  = "*"
  }

  security_rule {
    name                        = "AllowWinRM"
    priority                    = 1002
    direction                   = "Inbound"
    access                      = "Allow"
    protocol                    = "Tcp"
    source_port_range           = "*"
    destination_port_range      = "5985-5986"
    source_address_prefixes     = var.allowed_rdp_source_addresses
    destination_address_prefix  = "*"
  }
}

# Public IP for Windows VM
resource "azurerm_public_ip" "windows_vm_public_ip" {
  name                = "pip-win-${var.suffix}"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
  zones               = ["1"]
  
  tags = var.tags

  lifecycle {
    prevent_destroy = false
  }
}

# Public IP for Linux VM
resource "azurerm_public_ip" "linux_vm_public_ip" {
  name                = "pip-lnx-${var.suffix}"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
  zones               = ["2"]
  
  tags = var.tags

  lifecycle {
    prevent_destroy = false
  }
}

# Network Security Group for Linux VM
resource "azurerm_network_security_group" "linux_vm_nsg" {
  name                = "nsg-linux-vm-${var.suffix}"
  location            = var.location
  resource_group_name = var.resource_group_name
  
  lifecycle {
    prevent_destroy = false
    ignore_changes = [
      tags
    ]
  }

  security_rule {
    name                        = "AllowSSH"
    priority                    = 1001
    direction                   = "Inbound"
    access                      = "Allow"
    protocol                    = "Tcp"
    source_port_range           = "*"
    destination_port_range      = "22"
    source_address_prefix       = "*"
    destination_address_prefix  = "*"
  }

  security_rule {
    name                        = "AllowHTTP"
    priority                    = 1002
    direction                   = "Inbound"
    access                      = "Allow"
    protocol                    = "Tcp"
    source_port_range           = "*"
    destination_port_range      = "80"
    source_address_prefix       = "*"
    destination_address_prefix  = "*"
  }

  security_rule {
    name                        = "AllowHTTPS"
    priority                    = 1003
    direction                   = "Inbound"
    access                      = "Allow"
    protocol                    = "Tcp"
    source_port_range           = "*"
    destination_port_range      = "443"
    source_address_prefix       = "*"
    destination_address_prefix  = "*"
  }
}

# Unified Virtual Network for VM and AKS
resource "azurerm_virtual_network" "main" {
  name                = "vnet-${var.suffix}"
  location            = var.location
  resource_group_name = var.resource_group_name
  address_space       = var.vnet_address_space
  
  lifecycle {
    prevent_destroy = false
    ignore_changes = [
      tags,
      # Ignore changes to address space as it's managed by the module
      address_space
    ]
  }
}

# Subnets
resource "azurerm_subnet" "default" {
  name                 = "default"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.main.name
  address_prefixes     = var.subnet_address_prefixes.default
  service_endpoints    = ["Microsoft.Storage"]
  
  delegation {
    name = "Microsoft.Web.serverFarms"
    service_delegation {
      name    = "Microsoft.Web/serverFarms"
      actions = ["Microsoft.Network/virtualNetworks/subnets/join/action"]
    }
  }
  
  lifecycle {
    prevent_destroy = true
    ignore_changes = [
      service_endpoints,
      delegation
    ]
  }
}

# Windows VM Subnet
resource "azurerm_subnet" "windows_vm_subnet" {
  name                 = "windows-vm-subnet"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.main.name
  address_prefixes     = var.subnet_address_prefixes.windows_vm
  
  lifecycle {
    prevent_destroy = true
  }
}

# Linux VM Subnet
resource "azurerm_subnet" "linux_vm_subnet" {
  name                 = "linux-vm-subnet"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.main.name
  address_prefixes     = var.subnet_address_prefixes.linux_vm
  
  lifecycle {
    prevent_destroy = true
  }
}

# Associate NSGs with respective subnets
resource "azurerm_subnet_network_security_group_association" "windows_nsg_assoc" {
  subnet_id                 = azurerm_subnet.windows_vm_subnet.id
  network_security_group_id = azurerm_network_security_group.windows_vm_nsg.id
}

resource "azurerm_subnet_network_security_group_association" "linux_nsg_assoc" {
  subnet_id                 = azurerm_subnet.linux_vm_subnet.id
  network_security_group_id = azurerm_network_security_group.linux_vm_nsg.id
}

resource "azurerm_subnet" "aks" {
  name                 = "aks-subnet"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.main.name
  address_prefixes     = var.subnet_address_prefixes.aks
  
  lifecycle {
    prevent_destroy = true
    ignore_changes = [
      # Ignore changes to service endpoints as they might be managed by AKS
      service_endpoints,
      # Ignore delegation changes as they might be managed by AKS
      delegation
    ]
  }
}

# Associate the NSG with the AKS subnet
# resource "azurerm_subnet_network_security_group_association" "linux_vm_nsg" {
#   subnet_id                 = azurerm_subnet.aks.id
#   network_security_group_id = azurerm_network_security_group.linux_vm_nsg.id
# }