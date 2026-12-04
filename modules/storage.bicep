
@minLength(3)
@maxLength(24)
@description('Globally unique lowercase alphanumeric storage account name')
param storageAccountName string
param location string
param tags object

// Storage Account - ADLS Gen2
resource storage 'Microsoft.Storage/storageAccounts@2023-05-01' = {
  name: storageAccountName
  location: location
  tags: tags

  sku: {
    name: 'Standard_GRS'
  }

  kind: 'StorageV2'

  properties: {

    // Enable ADLS Gen2
    isHnsEnabled: true

    // Security configuration
    supportsHttpsTrafficOnly: true
    minimumTlsVersion: 'TLS1_2'
    allowBlobPublicAccess: false
    allowSharedKeyAccess: false

    // Disable public network access
    publicNetworkAccess: 'Disabled'

    // Explicit network security rules
    networkAcls: {
      bypass: 'AzureServices'
      defaultAction: 'Deny'
      ipRules: []
      virtualNetworkRules: []
    }
  }
}

// Blob Service
resource blobService 'Microsoft.Storage/storageAccounts/blobServices@2023-05-01' = {
  parent: storage
  name: 'default'
}

// Databricks Medallion Architecture Containers
resource containers 'Microsoft.Storage/storageAccounts/blobServices/containers@2023-05-01' = [
  for containerName in [
    'bronze'
    'silver'
    'gold'
    'unitycatalog'
  ]: {
    parent: blobService
    name: containerName

    properties: {
      publicAccess: 'None'
    }
  }
]

// Outputs
output storageAccountId string = storage.id
output storageAccountName string = storage.name
output storageDfsEndpoint string = storage.properties.primaryEndpoints.dfs
