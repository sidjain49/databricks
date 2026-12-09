
targetScope = 'subscription'

@allowed([
  'dev'
  'uat'
  'prod'
])
param environment string

param location string
@description('Reuse existing Databricks NSG')
param useExistingNsg bool = false
@description('Expiration timestamp for the Databricks encryption key')
param keyExpiration int

var rgName = 'rg-dbx-${environment}'

var networkConfig = {
  dev: '10.10'
  uat: '10.20'
  prod: '10.30'
}

var prefix = networkConfig[environment]

var tags = {
  Environment: environment
  Project: 'Azure-Databricks'
  ManagedBy: 'Bicep'
}

// Resource Group
module rgdetails './modules/rg.bicep' = {
  name: 'rg-deployment-${environment}'
  params: {
    rgName: rgName
    location: location
    tags: tags
  }
}

// Network Security Group

// Network Security Group
module nsgdetails './modules/nsg.bicep' = {
  name: 'nsg-deployment-${environment}'
  scope: resourceGroup(rgName)

  params: {
    nsgName: 'nsg-dbx-${environment}'
    location: location
    tags: tags
    useExistingNsg: useExistingNsg
  }

  dependsOn: [
    rgdetails
  ]
}


// Virtual Network and Subnets

// Virtual Network and Subnets
module vnetdetails './modules/vnet.bicep' = {
  name: 'vnet-deployment-${environment}'
  scope: resourceGroup(rgName)
  params: {
    vnetName: 'vnet-dbx-${environment}'
    location: location
    addressSpace: '${prefix}.0.0/16'
    hostSubnetPrefix: '${prefix}.1.0/24'
    containerSubnetPrefix: '${prefix}.2.0/24'
    privateEndpointSubnetPrefix: '${prefix}.3.0/24'
    nsgId: nsgdetails.outputs.nsgId
    natGatewayId: natgatewaydetails.outputs.natGatewayId
    tags: tags
  }
}



// Storage Account
module storagedetails './modules/storage.bicep' = {
  name: 'storage-deployment-${environment}'
  scope: resourceGroup(rgName)
  params: {
    storageAccountName: 'stdbx${environment}${uniqueString(subscription().id, rgName)}'
    location: location
    tags: tags
  }
  dependsOn: [
    rgdetails
  ]
}

// Key Vault
module keyvaultdetails './modules/keyvault.bicep' = {
  name: 'keyvault-deployment-${environment}'
  scope: resourceGroup(rgName)
  params: {
    keyVaultName: 'kv-${environment}-${uniqueString(subscription().id, rgName)}'
    location: location
    tags: tags
    keyExpiration: keyExpiration
  }
  dependsOn: [
    rgdetails
  ]
}

// Databricks Access Connector
module accessconnectordetails './modules/accessconnector.bicep' = {
  name: 'accessconnector-deployment-${environment}'
  scope: resourceGroup(rgName)
  params: {
    accessConnectorName: 'ac-dbx-${environment}'
    location: location
    tags: tags
  }
  dependsOn: [
    rgdetails
  ]
}


// Storage RBAC
module rbacdetails './modules/rbac.bicep' = {
  name: 'rbac-deployment-${environment}'
  scope: resourceGroup(rgName)
  params: {
    storageAccountName: storagedetails.outputs.storageAccountName
    principalId: accessconnectordetails.outputs.principalId
  }
}

// Azure Databricks Workspace
module databricksdetails './modules/databricks.bicep' = {
  name: 'databricks-deployment-${environment}'
  scope: resourceGroup(rgName)
  params: {
    workspaceName: 'dbw-dbx-${environment}-01'
    location: location
    managedResourceGroupName: 'rg-dbx-managed-${environment}'
    vnetId: vnetdetails.outputs.vnetId
    hostSubnetName: vnetdetails.outputs.hostSubnetName
    containerSubnetName: vnetdetails.outputs.containerSubnetName
    tags: tags
  }
}
// Databricks CMK RBAC Permission
module cmkrbacdetails './modules/cmk-rbac.bicep' = {
  name: 'cmk-rbac-deployment-${environment}'
  scope: resourceGroup(rgName)

  params: {
    keyVaultName: keyvaultdetails.outputs.keyVaultName
    principalId: databricksdetails.outputs.storageEncryptionPrincipalId
  }
}

// Private DNS Zone configuration




var dnsZoneNames = [
  'privatelink.blob.${az.environment().suffixes.storage}'
  'privatelink.dfs.${az.environment().suffixes.storage}'
  'privatelink.vaultcore.azure.net'
  'privatelink.azuredatabricks.net'
]



// Private DNS Zones
module dnsdetails './modules/privatedns.bicep' = [
  for (zoneName, i) in dnsZoneNames: {
    name: 'dns-${environment}-${i}'
    scope: resourceGroup(rgName)
    params: {
      privateDnsZoneName: zoneName
      vnetId: vnetdetails.outputs.vnetId
      tags: tags
    }
  }
]

// Storage Blob Private Endpoint
module blobpe './modules/privateendpoint.bicep' = {
  name: 'blob-pe-${environment}'
  scope: resourceGroup(rgName)
  params: {
    privateEndpointName: 'pe-blob-${environment}'
    location: location
    subnetId: vnetdetails.outputs.privateEndpointSubnetId
    targetResourceId: storagedetails.outputs.storageAccountId
    groupId: 'blob'
    privateDnsZoneId: dnsdetails[0].outputs.privateDnsZoneId
    tags: tags
  }
}

// Storage DFS Private Endpoint
module dfspe './modules/privateendpoint.bicep' = {
  name: 'dfs-pe-${environment}'
  scope: resourceGroup(rgName)
  params: {
    privateEndpointName: 'pe-dfs-${environment}'
    location: location
    subnetId: vnetdetails.outputs.privateEndpointSubnetId
    targetResourceId: storagedetails.outputs.storageAccountId
    groupId: 'dfs'
    privateDnsZoneId: dnsdetails[1].outputs.privateDnsZoneId
    tags: tags
  }
}

// Key Vault Private Endpoint
module kvpe './modules/privateendpoint.bicep' = {
  name: 'kv-pe-${environment}'
  scope: resourceGroup(rgName)
  params: {
    privateEndpointName: 'pe-kv-${environment}'
    location: location
    subnetId: vnetdetails.outputs.privateEndpointSubnetId
    targetResourceId: keyvaultdetails.outputs.keyVaultId
    groupId: 'vault'
    privateDnsZoneId: dnsdetails[2].outputs.privateDnsZoneId
    tags: tags
  }
}

// Databricks Private Endpoint
module dbxpe './modules/privateendpoint.bicep' = {
  name: 'dbx-pe-${environment}'
  scope: resourceGroup(rgName)
  params: {
    privateEndpointName: 'pe-dbx-${environment}'
    location: location
    subnetId: vnetdetails.outputs.privateEndpointSubnetId
    targetResourceId: databricksdetails.outputs.workspaceId
    groupId: 'databricks_ui_api'
    privateDnsZoneId: dnsdetails[3].outputs.privateDnsZoneId
    tags: tags
  }
}

// NAT Gateway
module natgatewaydetails './modules/natgateway.bicep' = {
  name: 'nat-deployment-${environment}'
  scope: resourceGroup(rgName)
  params: {
    natGatewayName: 'nat-dbx-${environment}'
    publicIpName: 'pip-nat-dbx-${environment}'
    location: location
    tags: tags
  }
  dependsOn: [
    rgdetails
  ]
}

// Log Analytics Workspace
module monitoringdetails './modules/monitoring.bicep' = {
  name: 'monitoring-deployment-${environment}'
  scope: resourceGroup(rgName)
  params: {
    logAnalyticsName: 'law-dbx-${environment}'
    location: location
    tags: tags
  }
  dependsOn: [
    rgdetails
  ]
}

// Databricks Browser Authentication
module browserauthpe './modules/privateendpoint.bicep' = if (environment == 'dev') {
  name: 'browser-auth-pe-${environment}'
  scope: resourceGroup(rgName)
  dependsOn: [
    dbxpe
  ]
  params: {
    privateEndpointName: 'pe-dbx-browser-auth-${environment}'
    location: location
    subnetId: vnetdetails.outputs.privateEndpointSubnetId
    targetResourceId: databricksdetails.outputs.workspaceId
    groupId: 'browser_authentication'
    privateDnsZoneId: dnsdetails[3].outputs.privateDnsZoneId
    tags: tags
  }
}

// Databricks Diagnostic Settings
module diagnosticsdetails './modules/diagnostics.bicep' = {
  name: 'diagnostics-deployment-${environment}'
  scope: resourceGroup(rgName)
  params: {
    workspaceName: databricksdetails.outputs.workspaceName
    logAnalyticsId: monitoringdetails.outputs.logAnalyticsId
  }
}



output diagnosticSettingsId string = diagnosticsdetails.outputs.diagnosticSettingsId
output logAnalyticsId string = monitoringdetails.outputs.logAnalyticsId
output resourceGroupName string = rgdetails.outputs.rgName
output nsgId string = nsgdetails.outputs.nsgId
output vnetId string = vnetdetails.outputs.vnetId
output storageAccountName string = storagedetails.outputs.storageAccountName
output storageAccountId string = storagedetails.outputs.storageAccountId
output keyVaultId string = keyvaultdetails.outputs.keyVaultId
output accessConnectorId string = accessconnectordetails.outputs.accessConnectorId
output accessConnectorPrincipalId string = accessconnectordetails.outputs.principalId
output databricksWorkspaceId string = databricksdetails.outputs.workspaceId
output databricksWorkspaceName string = databricksdetails.outputs.workspaceName
output databricksWorkspaceUrl string = databricksdetails.outputs.workspaceUrl
output roleAssignmentId string = rbacdetails.outputs.roleAssignmentId
output blobPrivateEndpointId string = blobpe.outputs.privateEndpointId
output dfsPrivateEndpointId string = dfspe.outputs.privateEndpointId
output keyVaultPrivateEndpointId string = kvpe.outputs.privateEndpointId
output databricksPrivateEndpointId string = dbxpe.outputs.privateEndpointId
output natGatewayId string = natgatewaydetails.outputs.natGatewayId
output cmkRoleAssignmentId string = cmkrbacdetails.outputs.roleAssignmentId
// Databricks CMK configuration outputs
output cmkKeyName string = keyvaultdetails.outputs.cmkKeyName
output cmkKeyUri string = keyvaultdetails.outputs.cmkKeyUri
output keyVaultUri string = keyvaultdetails.outputs.keyVaultUri
