// Plataforma ZIARON de un ambiente (dev, test o prod): lo que comparten todos los productos.
//  - rg-zrn-compartido: registro de imágenes (uno solo para todos los ambientes).
//  - rg-zrn-plataforma-<ambiente>: Log Analytics y entorno de Container Apps del ambiente.
// Se despliega a nivel de suscripción porque también crea los grupos de recursos.

targetScope = 'subscription'

@description('Ambiente que se despliega.')
@allowed([
  'dev'
  'test'
  'prod'
])
param ambiente string

@description('Región de todos los recursos del ambiente.')
param ubicacion string = 'eastus2'

@description('Correo del responsable (etiqueta "responsable").')
param responsable string

@description('Nombre del registro de imágenes compartido (global y único).')
param registroNombre string = 'crzrn'

@description('Límite diario de ingesta de logs en GB (-1 = sin límite, solo en prod si hace falta).')
param limiteDiarioLogsGb string = '0.5'

var empresa = 'zrn'

var etiquetasCompartidas = {
  empresa: 'ziaron'
  producto: empresa
  ambiente: 'compartido'
  responsable: responsable
  costo: empresa
}

var etiquetasAmbiente = union(etiquetasCompartidas, {
  ambiente: ambiente
})

resource grupoCompartido 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-${empresa}-compartido'
  location: ubicacion
  tags: etiquetasCompartidas
}

resource grupoPlataforma 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-${empresa}-plataforma-${ambiente}'
  location: ubicacion
  tags: etiquetasAmbiente
}

module registro '../modules/container-registry.bicep' = {
  name: 'registro-${ambiente}'
  scope: grupoCompartido
  params: {
    nombre: registroNombre
    ubicacion: ubicacion
    etiquetas: etiquetasCompartidas
  }
}

module logs '../modules/log-analytics.bicep' = {
  name: 'logs-${ambiente}'
  scope: grupoPlataforma
  params: {
    nombre: 'log-${empresa}-${ambiente}'
    ubicacion: ubicacion
    limiteDiarioGb: limiteDiarioLogsGb
    etiquetas: etiquetasAmbiente
  }
}

module entorno '../modules/container-apps-environment.bicep' = {
  name: 'entorno-${ambiente}'
  scope: grupoPlataforma
  params: {
    nombre: 'cae-${empresa}-${ambiente}'
    ubicacion: ubicacion
    logAnalyticsNombre: logs.outputs.nombre
    etiquetas: etiquetasAmbiente
  }
}

@description('Servidor del registro de imágenes.')
output registroServidor string = registro.outputs.servidor

@description('Identificador del entorno de Container Apps del ambiente.')
output entornoId string = entorno.outputs.id

@description('Dominio por defecto del entorno.')
output entornoDominio string = entorno.outputs.dominioPorDefecto
