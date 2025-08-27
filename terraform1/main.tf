# Create a single Resource Group
resource "azurerm_resource_group" "rg" {
  name = "my-rg-v2"
  location = "Central India"
}

# create a Vnet
resource "azurerm_virtual_network" "vnet" {
  name = "Vnet-t-1"
  location = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  address_space = ["10.0.0.0/16"]
}

# create subnet
resource "azurerm_subnet" "subnet" {
  name = "subnet-1"
  resource_group_name = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes = ["10.0.1.0/24"]

  delegation {
    name = "delegation-for-appservice"
    service_delegation {
      name = "Microsoft.Web/serverFarms"

      actions = [
        "Microsoft.Network/virtualNetworks/subnets/action"
      ]
    }
  }
  
}

 # create an app service plan
resource "azurerm_app_service_plan" "app_plan" {
  name = "app_plan1"
  location = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  kind = "Linux"
  reserved = true

  sku{
    tier = "Basic"
    size = "B1"
  }
  
}

#create an app
resource "azurerm_linux_web_app" "webapp" {
  name = "app2-vini"
  resource_group_name = azurerm_resource_group.rg.name
  location = azurerm_resource_group.rg.location 
  service_plan_id = azurerm_app_service_plan.app_plan.id

  site_config  {
    linux_fx_version = "NODE|20-lts"
    always_on = false
  }

  https_only = true
}

# vnet integration with app
resource "azurerm_app_service_virtual_network_swift_connection" "vnet_int" {
  app_service_id = azurerm_linux_web_app.webapp.id
  subnet_id = azurerm_subnet.subnet.id
  
}


