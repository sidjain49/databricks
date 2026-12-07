
param keyVaultName string
param location string
param tags object

resource keyvault 'Microsoft.KeyVault/vaults@2023-07-01' = {
  name: keyVaultName
  location: location
  tags: tags
  properties: {
    tenantId: tenant().tenantId
    sku: {
      family: 'A'
      name: 'standard'
    }
    enableRbacAuthorization: true
    enableSoftDelete: true
    softDeleteRetentionInDays: 90
    enablePurgeProtection: true
    publicNetworkAccess: 'Disabled'
    accessPolicies: []
    networkAcls: {
      bypass: 'AzureServices'
      defaultAction: 'Deny'
    }
  }
}

// Customer-Managed Key for Databricks DBFS
resource dbfsKey 'Microsoft.KeyVault/vaults/keys@2023-07-01' = {
  parent: keyvault
  name: 'databricks-dbfs-cmk'

  properties: {
    kty: 'RSA'
    keySize: 2048

    keyOps: [
      'wrapKey'
      'unwrapKey'
    ]

    attributes: {
      enabled: true
    }
  }
}


output cmkKeyName string = dbfsKey.name
output cmkKeyUri string = dbfsKey.properties.keyUriWithVersion
output keyVaultId string = keyvault.id
output keyVaultName string = keyvault.name
output keyVaultUri string = keyvault.properties.vaultUri
