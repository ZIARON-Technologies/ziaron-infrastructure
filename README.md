# ziaron-infrastructure

Infraestructura de ZIARON Technologies en Azure, escrita como código en **Bicep**. Nada se crea a mano en el portal
(salvo la cuenta, la suscripción y el primer acceso): todo recurso sale de este repositorio, revisado por pull request.

El plan completo, las decisiones y la convención de nombres están en
[`ziaron-foundation/08-infrastructure/PLAN-DESPLIEGUE-AZURE.md`](https://github.com/ZIARON-Technologies/ziaron-foundation/blob/main/08-infrastructure/PLAN-DESPLIEGUE-AZURE.md).

Cambios por pull request según el [flujo de Git](https://github.com/ZIARON-Technologies/ziaron-foundation/blob/main/07-engineering/FLUJO-GIT.md)
de ZIARON.

## Estructura

```
bicep/
  platform/     plataforma de cada ambiente (lo que comparten todos los productos)
  modules/      piezas reutilizables (Log Analytics, entorno de Container Apps, registro de imágenes…)
  parameters/   valores por ambiente y producto (platform.dev, isp.dev, …)
github/
  rulesets/     reglas de GitHub que se importan en cada repositorio de ZIARON
```

## Convención

- Nombres `<tipo>-zrn-<producto>-<ambiente>` (por ejemplo `rg-zrn-isp-dev`, `cae-zrn-dev`). Códigos de producto:
  `isp` (InvoiceSystemPE), `hss` (Hardware Store System), `ros`, `idp`, `aip`; lo compartido usa `zrn`.
- Región: **East US 2** para todo. Ambientes: `dev`, `test`, `prod`.
- Etiquetas obligatorias en todo recurso: `empresa`, `producto`, `ambiente`, `responsable`, `costo`.
- Sin secretos en el repositorio: van en Key Vault; las apps entran con identidades administradas.

## Desplegar la plataforma de un ambiente

Desde Azure Cloud Shell (Bash) o con Azure CLI en tu PC (`az login`), en la carpeta del repositorio:

```bash
# 1. Vista previa: muestra qué se va a crear, cambiar o borrar (no toca nada).
az deployment sub what-if --location eastus2 --name plataforma-dev \
  --template-file bicep/platform/main.bicep --parameters bicep/parameters/platform.dev.bicepparam

# 2. Aplicar (solo después de revisar la vista previa).
az deployment sub create --location eastus2 --name plataforma-dev \
  --template-file bicep/platform/main.bicep --parameters bicep/parameters/platform.dev.bicepparam
```

Volver a ejecutarlo es seguro: Bicep deja cada recurso como lo describe el código.

## Qué crea la plataforma

| Grupo de recursos | Recurso | Costo aproximado |
|---|---|---|
| `rg-zrn-compartido` | Registro de imágenes `crzrn` (Basic), compartido por todos los ambientes | ~US$5 al mes |
| `rg-zrn-plataforma-<amb>` | Log Analytics `log-zrn-<amb>` (30 días, límite diario 0.5 GB en dev) | Por GB ingerido; casi cero sin apps |
| `rg-zrn-plataforma-<amb>` | Entorno de Container Apps `cae-zrn-<amb>` (perfil de consumo) | Cero sin apps encendidas |

Más adelante, en el mismo grupo `rg-zrn-plataforma-<amb>`, irá el servidor de Azure SQL del ambiente (`sql-zrn-<amb>`)
con las bases de cada producto (decisión 26 de ZIARON Foundation).

## Reglas de GitHub

Cada repositorio de ZIARON protege `main` y `develop` con el ruleset
[`github/rulesets/proteger-ramas-principales.json`](github/rulesets/proteger-ramas-principales.json): no se pueden
borrar ni reescribir, y todo cambio entra por pull request (squash hacia `develop`, merge commit hacia `main`). Se
importa en **Settings → Rules → Rulesets → New ruleset → Import a ruleset**. En repositorios privados GitHub solo lo
hace cumplir con el plan GitHub Team; mientras tanto, es un acuerdo del equipo.
