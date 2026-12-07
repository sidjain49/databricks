using '../management-main.bicep'

param location = 'centralindia'
param vnetName = 'vnet-dbx-dev'
param natGatewayName = 'nat-dbx-dev'
param vmSize = 'Standard_D2s_v3'
param adminUsername = 'azureadmin'
param sshPublicKey = readEnvironmentVariable('MANAGEMENT_SSH_PUBLIC_KEY')
