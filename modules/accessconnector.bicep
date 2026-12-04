
param accessConnectorName string
param location string
param tags object

resource accessConnector 'Microsoft.Databricks/accessConnectors@2023-05-01' = {
  name: accessConnectorName
  location: location
  tags: tags
  identity: {
    type: 'SystemAssigned'
  }
  properties: {}
}

output accessConnectorId string = accessConnector.id
output principalId string = accessConnector.identity.principalId
output accessConnectorName string = accessConnector.name
