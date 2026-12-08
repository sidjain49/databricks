
param keyVaultName string
param location string
param tags object

@description('Expiration timestamp for the Databricks encryption key')
param keyExpiration int = dateTimeToEpoch(dateTimeAdd(utcNow(), 'P1Y'))

resource keyvault 'Microsoft.KeyVault/vaults@2023-07-01' = {
  name: keyVaultName
  location: location
  tags: tags
  properties: {
    tenantId: tenant().tenantId
    sku: {
      family: 'A'
      name: 'premium'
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
    kty: 'RSA-HSM'
    keySize: 2048

    keyOps: [
      'wrapKey'
      'unwrapKey'
    ]

    attributes: {
      enabled: true
      exp: keyExpiration
    }
  }
}


output cmkKeyName string = dbfsKey.name
output cmkKeyUri string = dbfsKey.properties.keyUriWithVersion
output keyVaultId string = keyvault.id
output keyVaultName string = keyvault.name
output keyVaultUri string = keyvault.properties.vaultUri
