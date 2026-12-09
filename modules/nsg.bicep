
param nsgName string
param location string
param tags object

@description('Reuse existing NSG without modifying Databricks managed rules')
param useExistingNsg bool = false

// Create NSG for first-time deployment
resource nsg 'Microsoft.Network/networkSecurityGroups@2024-05-01' = if (!useExistingNsg) {
  name: nsgName
  location: location
  tags: tags
}

// Reference existing NSG
resource existingNsg 'Microsoft.Network/networkSecurityGroups@2024-05-01' existing = {
  name: nsgName
}

// Outputs
output nsgId string = useExistingNsg ? existingNsg.id : nsg!.id
output nsgName string = nsgName
