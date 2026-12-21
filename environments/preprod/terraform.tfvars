rgs = {
  rg1 = {
    name     = "rg-preprod"
    location = "East US"

  }

  rg2 = {
    name     = "rg-azadi"
    location = "Central India"
  }

  rg3 = {
    name     = "rg-devopsinsiders"
    location = "East US"

  }
  rg4 = {
    name     = "rg-preprod-spoke"
    location = "East US"
    
  }

}

storage_accounts = {
  sa1 = {
    name                     = "stpreprod7567"
    resource_group_name      = "rg-preprod"
    location                 = "East US"
    account_tier             = "Standard"
    account_replication_type = "LRS"
  }
}
