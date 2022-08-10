targetScope = 'resourceGroup'

@description('Azure region for SQL Managed Instance')
param location string = resourceGroup().location

@description('Managed Instance name')
param miName string = 'sqlmi-corp-erp-prod-01'

@description('Delegated /27 or larger subnet Resource ID for SQL MI')
param sqlMiSubnetId string

@description('Entra ID Admin group display name')
param entraAdminLogin string = 'SG-SQL-DBAs'

@description('Entra ID Admin group Object ID')
param entraAdminSid string

@description('vCore count (4, 8, 16, 24, 32)')
param vCores int = 8

@description('Storage size in GB (multiples of 32)')
param storageSizeInGB int = 512

resource sqlMi 'Microsoft.Sql/managedInstances@2023-08-01-preview' = {
  name: miName
  location: location
  identity: {
    type: 'SystemAssigned'
  }
  sku: {
    name: 'GP_Gen5'
    tier: 'GeneralPurpose'
    family: 'Gen5'
    capacity: vCores
  }
  properties: {
    subnetId: sqlMiSubnetId
    vCores: vCores
    storageSizeInGB: storageSizeInGB
    licenseType: 'BasePrice'
    minimalTlsVersion: '1.2'
    publicDataEndpointEnabled: false
    proxyOverride: 'Proxy'
    timezoneId: 'Egypt Standard Time'
    requestedBackupStorageRedundancy: 'Zone'
    administrators: {
      administratorType: 'ActiveDirectory'
      principalType: 'Group'
      login: entraAdminLogin
      sid: entraAdminSid
      tenantId: subscription().tenantId
      azureADOnlyAuthentication: true
    }
  }
}

output managedInstanceFqdn string = sqlMi.properties.fullyQualifiedDomainName
