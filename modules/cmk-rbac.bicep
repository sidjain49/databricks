param keyVaultName string
param principalId string

// Existing Key Vault
resource keyvault 'Microsoft.KeyVault/vaults@2023-07-01' existing = {
  name: keyVaultName
}

// Key Vault Crypto Service Encryption User
var cryptoRoleId = subscriptionResourceId(
  'Microsoft.Authorization/roleDefinitions' ,
  'e147488a-f6f5-4113-8e2d-b22465e65bf6'
)

// RBAC Role Assignment
resource cmkRoleAssignment 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(keyvault.id, principalId, cryptoRoleId)
  scope: keyvault

  properties: {
    roleDefinitionId: cryptoRoleId
    principalId: principalId
    principalType: 'ServicePrincipal'
  }
}

output roleAssignmentId string = cmkRoleAssignment.id
