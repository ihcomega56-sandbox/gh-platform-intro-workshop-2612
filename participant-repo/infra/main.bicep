targetScope = 'resourceGroup'

@description('世界で一意な Web アプリ名（azurewebsites.net のサブドメイン）。')
@minLength(2)
@maxLength(55)
param webAppName string

@description('リージョン。既定は事前に作成したデプロイ先リソースグループと同じ。')
param location string = resourceGroup().location

@description('App Service plan の SKU。')
@allowed([
  'F1'
  'B1'
  'B2'
  'S1'
])
param skuName string = 'B1'

resource plan 'Microsoft.Web/serverfarms@2023-12-01' = {
  name: 'plan-${webAppName}'
  location: location
  kind: 'linux'
  sku: {
    name: skuName
  }
  properties: {
    reserved: true
  }
}

resource webApp 'Microsoft.Web/sites@2023-12-01' = {
  name: webAppName
  location: location
  kind: 'app,linux'
  properties: {
    serverFarmId: plan.id
    httpsOnly: true
    siteConfig: {
      linuxFxVersion: 'DOTNETCORE|10.0'
      minTlsVersion: '1.2'
      ftpsState: 'Disabled'
      http20Enabled: true
      // F1 では always on を使えない
      alwaysOn: skuName != 'F1'
    }
  }
}

output webAppName string = webApp.name
output defaultHostName string = webApp.properties.defaultHostName
