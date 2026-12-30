// Entorno de Container Apps de un ambiente (perfil de consumo): ahí corren la ui, la api y el worker de todos los
// productos de ese ambiente. Sin aplicaciones encendidas no tiene costo.

@description('Nombre del entorno, por ejemplo cae-zrn-dev.')
param nombre string

@description('Región de Azure.')
param ubicacion string

@description('Nombre del espacio de Log Analytics del mismo ambiente (debe existir en el mismo grupo de recursos).')
param logAnalyticsNombre string

@description('Etiquetas obligatorias (empresa, producto, ambiente, responsable, costo).')
param etiquetas object

resource logs 'Microsoft.OperationalInsights/workspaces@2023-09-01' existing = {
  name: logAnalyticsNombre
}

resource entorno 'Microsoft.App/managedEnvironments@2024-03-01' = {
  name: nombre
  location: ubicacion
  tags: etiquetas
  properties: {
    appLogsConfiguration: {
      destination: 'log-analytics'
      logAnalyticsConfiguration: {
        customerId: logs.properties.customerId
        sharedKey: logs.listKeys().primarySharedKey
      }
    }
    workloadProfiles: [
      {
        name: 'Consumption'
        workloadProfileType: 'Consumption'
      }
    ]
    zoneRedundant: false
  }
}

@description('Identificador del entorno.')
output id string = entorno.id

@description('Dominio por defecto del entorno (…azurecontainerapps.io).')
output dominioPorDefecto string = entorno.properties.defaultDomain

@description('IP de entrada (para el registro DNS de dominios propios).')
output ipEstatica string = entorno.properties.staticIp
