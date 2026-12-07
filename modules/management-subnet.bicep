param vnetName string
param subnetName string = 'snet-management'
param addressPrefix string = '10.10.4.0/24'
param nsgId string
param natGatewayName string = 'nat-dbx-dev'

resource vnet 'Microsoft.Network/virtualNetworks@2024-05-01' existing = {
  name: vnetName
}

resource natGateway 'Microsoft.Network/natGateways@2024-05-01' existing = {
  name: natGatewayName
}

resource managementSubnet 'Microsoft.Network/virtualNetworks/subnets@2024-05-01' = {
  parent: vnet
  name: subnetName
  properties: {
    addressPrefix: addressPrefix
    defaultOutboundAccess: false
    networkSecurityGroup: {
      id: nsgId
    }
    natGateway: {
      id: natGateway.id
    }
  }
}

output subnetId string = managementSubnet.id
output subnetName string = managementSubnet.name
