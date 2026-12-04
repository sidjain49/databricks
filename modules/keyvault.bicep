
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
      bypass: 'None'
      defaultAction: 'Deny'
    }
  }
}

output keyVaultId string = keyvault.id
output keyVaultName string = keyvault.name
output keyVaultUri string = keyvault.properties.vaultUri
