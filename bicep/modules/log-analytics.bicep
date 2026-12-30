// Espacio de Log Analytics de un ambiente: recibe los logs de los contenedores y de Application Insights.
// El límite diario de ingesta evita la sorpresa de costo más común (logs sin control).

@description('Nombre del espacio, por ejemplo log-zrn-dev.')
param nombre string

@description('Región de Azure.')
param ubicacion string

@description('Días que se conservan los logs (30 está incluido en el precio).')
@minValue(30)
@maxValue(730)
param diasRetencion int = 30

@description('Límite diario de ingesta en GB; al llegar, se dejan de recibir logs hasta el día siguiente. -1 = sin límite.')
param limiteDiarioGb string = '0.5'

@description('Etiquetas obligatorias (empresa, producto, ambiente, responsable, costo).')
param etiquetas object

resource espacio 'Microsoft.OperationalInsights/workspaces@2023-09-01' = {
  name: nombre
  location: ubicacion
  tags: etiquetas
  properties: {
    sku: {
      name: 'PerGB2018'
    }
    retentionInDays: diasRetencion
    workspaceCapping: {
      dailyQuotaGb: json(limiteDiarioGb)
    }
  }
}

@description('Identificador del espacio.')
output id string = espacio.id

@description('Nombre del espacio.')
output nombre string = espacio.name
