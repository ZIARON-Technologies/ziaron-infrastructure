// Registro de imágenes de contenedor compartido por todos los productos y ambientes. La misma imagen pasa de dev a
// test y a prod (se compila una sola vez). Sin usuario administrador: GitHub sube y las apps descargan con identidades.

@description('Nombre global y único, solo letras y números (5 a 50), por ejemplo crzrn.')
@minLength(5)
@maxLength(50)
param nombre string

@description('Región de Azure.')
param ubicacion string

@description('Plan del registro. Basic alcanza mientras haya pocos productos.')
@allowed([
  'Basic'
  'Standard'
  'Premium'
])
param plan string = 'Basic'

@description('Etiquetas obligatorias (empresa, producto, ambiente, responsable, costo).')
param etiquetas object

resource registro 'Microsoft.ContainerRegistry/registries@2023-07-01' = {
  name: nombre
  location: ubicacion
  tags: etiquetas
  sku: {
    name: plan
  }
  properties: {
    adminUserEnabled: false
    publicNetworkAccess: 'Enabled'
  }
}

@description('Identificador del registro.')
output id string = registro.id

@description('Servidor de inicio de sesión, por ejemplo crzrn.azurecr.io.')
output servidor string = registro.properties.loginServer
