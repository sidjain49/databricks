targetScope = 'resourceGroup'

param location string = 'centralindia'
param vnetName string = 'vnet-dbx-dev'
param natGatewayName string = 'nat-dbx-dev'
param vmSize string = 'Standard_D2s_v3'
param adminUsername string = 'azureadmin'
param sshPublicKey string

var tags = {
  Environment: 'dev'
  ManagedBy: 'Bicep'
  Project: 'Azure-Databricks'
  Purpose: 'Management-Runner'
}

module nsg './modules/management-nsg.bicep' = {
  name: 'management-nsg-deployment'
  params: {
    nsgName: 'nsg-management-dev'
    location: location
    tags: tags
  }
}

module subnet './modules/management-subnet.bicep' = {
  name: 'management-subnet-deployment'
  params: {
    vnetName: vnetName
    subnetName: 'snet-management'
    addressPrefix: '10.10.4.0/24'
    nsgId: nsg.outputs.nsgId
    natGatewayName: natGatewayName
  }
}

module vm './modules/management-vm.bicep' = {
  name: 'management-vm-deployment'
  params: {
    vmName: 'vm-dbx-runner-dev'
    location: location
    vmSize: vmSize
    subnetId: subnet.outputs.subnetId
    adminUsername: adminUsername
    sshPublicKey: sshPublicKey
    tags: tags
  }
}

output vmName string = vm.outputs.vmName
output vmId string = vm.outputs.vmId
output privateIp string = vm.outputs.privateIp
