
param workspaceName string
param location string
param managedResourceGroupName string
param vnetId string
param hostSubnetName string
param containerSubnetName string
param tags object

resource databricks 'Microsoft.Databricks/workspaces@2024-05-01' = {
  name: workspaceName
  location: location
  tags: tags

  sku: {
    name: 'premium'
  }

  properties: {
    managedResourceGroupId: subscriptionResourceId(
      'Microsoft.Resources/resourceGroups' ,
      managedResourceGroupName
    )

    publicNetworkAccess: 'Disabled'

    requiredNsgRules: 'NoAzureDatabricksRules'

    parameters: {

      prepareEncryption: {
    value: true
  }
      enableNoPublicIp: {
        value: true
      }

      customVirtualNetworkId: {
        value: vnetId
      }

      customPublicSubnetName: {
        value: hostSubnetName
      }

      customPrivateSubnetName: {
        value: containerSubnetName
      }
    }
  }
}

output workspaceId string = databricks.id
output workspaceName string = databricks.name
output workspaceUrl string = databricks.properties.workspaceUrl
output storageEncryptionPrincipalId string = databricks.properties.storageAccountIdentity.principalId
