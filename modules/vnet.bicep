
param vnetName string
param location string
param addressSpace string
param hostSubnetPrefix string
param containerSubnetPrefix string
param privateEndpointSubnetPrefix string
param nsgId string
param natGatewayId string
param tags object

resource vnet 'Microsoft.Network/virtualNetworks@2024-05-01' = {
  name: vnetName
  location: location
  tags: tags

  properties: {
    addressSpace: {
      addressPrefixes: [
        addressSpace
      ]
    }

    subnets: [
      {
        name: 'snet-dbx-host'
        properties: {
          addressPrefix: hostSubnetPrefix

          networkSecurityGroup: {
            id: nsgId
          }

          natGateway: {
            id: natGatewayId
          }

          delegations: [
            {
              name: 'databricks-delegation'
              properties: {
                serviceName: 'Microsoft.Databricks/workspaces'
              }
            }
          ]
        }
      }
      {
        name: 'snet-dbx-container'
        properties: {
          addressPrefix: containerSubnetPrefix

          networkSecurityGroup: {
            id: nsgId
          }

          natGateway: {
            id: natGatewayId
          }

          delegations: [
            {
              name: 'databricks-delegation'
              properties: {
                serviceName: 'Microsoft.Databricks/workspaces'
              }
            }
          ]
        }
      }
      {
        name: 'snet-private-endpoint'
        properties: {
          addressPrefix: privateEndpointSubnetPrefix
          privateEndpointNetworkPolicies: 'Disabled'
        }
      }
    ]
  }
}

output vnetId string = vnet.id
output vnetName string = vnet.name
output hostSubnetName string = 'snet-dbx-host'
output containerSubnetName string = 'snet-dbx-container'
output privateEndpointSubnetId string = resourceId('Microsoft.Network/virtualNetworks/subnets', vnetName, 'snet-private-endpoint')
