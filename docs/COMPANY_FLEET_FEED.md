# Flota de empresas: contrato para un sistema aparte

La app de clientes **solo lee** la flota que publican las empresas. La carga de
vehículos queda para un sistema separado (panel web para empresas, importador
desde una hoja de cálculo, integración con su software, etc.).

## Colección `company_vehicles`

Un documento por vehículo publicado. Id libre (por ejemplo, el código interno
de la empresa). La app lo muestra con el id local `cv:<id>`.

| Campo | Tipo | Ejemplo | Notas |
|---|---|---|---|
| `companyId` | string | `provider:rental-car-peru` | Igual que en `assets/data/verified_fleet.json` |
| `branchId` | string | `branch:rental-car-la-victoria` | Debe existir en el catálogo de sedes de la app; si no, se ignora |
| `name` | string | `Hyundai Accent` | Modelo |
| `brand` | string | `Hyundai` | |
| `category` | string | `Sedán` | Se usa en los filtros de Inicio |
| `kind` | string | `car` o `motorcycle` | |
| `dailyRate` | number | `95` | Precio por día |
| `currency` | string | `PEN` o `USD` | |
| `seats` | int | `5` | Motos: `1` |
| `transmission` | string | `Automática` o `Manual` | |
| `fuel` | string | `Gasolina` | |
| `engineCc` | int (opcional) | `190` | Motos |
| `image` | string | `assets/autos/hyundai.jpg` | Hoy, una imagen incluida en la app; para fotos propias ver más abajo |
| `available` | bool | `true` | Solo los `true` se muestran a los clientes |

## Cómo lo usa la app

- Al abrir la app y al volver a ella, lee los documentos con `available == true`
  (`lib/services/company_fleet_store.dart`) y los guarda en la base local, para
  que se puedan reservar y marcar como favoritos.
- Los que dejan de estar disponibles se archivan en el dispositivo: desaparecen
  del catálogo, pero las reservas antiguas conservan sus datos.
- Sin conexión se muestra la última copia guardada.

## Seguridad

En `firestore.rules`, cualquier usuario con sesión puede **leer**
`company_vehicles` y **nadie puede escribir desde la app**. El sistema aparte
debe escribir con el **Admin SDK** de Firebase (cuenta de servicio en un
servidor), que no pasa por estas reglas. Si ese sistema fuera una app web para
empresas con sus propios usuarios, habría que añadir reglas de escritura por
empresa (por ejemplo, con `business_members/{uid}` creado por un administrador).

## Pendiente para el sistema aparte

- **Fotos propias:** subirlas a Firebase Storage y guardar la URL; la app tendría
  que mostrar `image` con `Image.network` cuando empiece por `https://`.
- **Sedes nuevas:** hoy las sedes vienen de `verified_fleet.json`. Para empresas
  nuevas convendría publicar también una colección de sedes.
- **Disponibilidad por fechas** y confirmación real de reservas.
