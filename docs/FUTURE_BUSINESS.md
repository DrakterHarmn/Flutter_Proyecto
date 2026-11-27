> Actualización: Gestión de empresa y el envío/seguimiento empresarial se retiraron de la aplicación por ahora. Se mantienen la sincronización de cuenta, la aceptación del cliente y el PDF. La documentación del módulo empresarial que aparece más abajo es una referencia futura, no una funcionalidad disponible.

# Cuenta, sincronización y operación empresarial

Proyecto: `D:\Exposicion\alquiler_vehiculos`. Firebase: `vehiculogestoralquiler`.

## Estado de esta entrega

Código implementado y probado localmente. Las reglas de Firestore se publicaron correctamente el 30/10/2026 (00:09, Lima) en `vehiculogestoralquiler`. No se han desplegado funciones ni Hosting, no se ha cambiado el plan de facturación y no se han creado usuarios reales: la prueba final se realizará con tus dos cuentas.
La nueva versión local puede usar `account_data`. La versión pública de Hosting todavía es la anterior: para comparar dos dispositivos hay que ejecutar la misma versión nueva en ambos o publicar posteriormente la nueva web.

## Qué se guarda y dónde

- Authentication: identidad, credenciales y sesión.
- `users/{uid}`: UID, nombre de Authentication, correo y fecha de actualización.
- `account_data/{uid}`: copia portable de perfil completo, reservas y aceptaciones, favoritos, licencias declaradas, referencias de métodos de pago, locales personales, preferencias y registros de soporte.
- Drift/SQLite: copia local cifrada y catálogo de referencia. Sigue siendo una base compartida con filas separadas por propietario.
- `business_requests/{uid}_{reservationId}`: operación enviada voluntariamente a una empresa conectada, con estado empresarial independiente.
- `business_members/{uid}`: empresa que puede administrar un operador. Solo el administrador puede asignarla desde la consola o Admin SDK.
- `business_settings/{companyId}`: habilitación administrativa para recibir solicitudes.
- `business_units/{hash}`: unidades reales o de demostración registradas por un operador autorizado y fechas ocupadas.

No se sincronizan fotos ni rutas de archivos del dispositivo. No se guardan números completos de tarjeta, CVV ni claves bancarias. Los datos personales se descifran para enviarlos mediante el SDK de Firestore; el cifrado local no es cifrado de extremo a extremo en la nube. Las reglas permiten leer la copia solo a su propietario; los administradores del proyecto conservan sus permisos de servidor.

## Cómo funciona la sincronización

1. La primera vez se publica la copia local de esa identidad si no hay una copia remota.
2. Si ya existe, se recupera la copia remota y se cifra con la clave del equipo receptor.
3. Antes de cada cambio se descarga la revisión actual; se guarda la siguiente revisión mediante una transacción.
4. Si otro dispositivo cambió la revisión, se rechaza la escritura y se restaura la copia anterior. El usuario debe actualizar y repetir su operación; no hay sobrescritura silenciosa.
5. Si falla la conexión antes de guardar, no se confirma el cambio. Esta versión requiere conexión al entrar y al escribir; no contiene una cola de cambios sin conexión.
6. Perfil → Sincronizar cuenta recupera cambios de otro equipo. También se intenta actualizar al volver a la app. No es un listener en vivo de todas las pantallas.

La copia usa un documento con JSON y un límite preventivo de 750 KB. Es suficiente para una demostración acotada; para historiales grandes se debe migrar a documentos por entidad y paginación. No se fusionan cambios simultáneos automáticamente.

## Activar la cuenta en Firebase real

En la consola de `vehiculogestoralquiler`:

1. Authentication → Método de acceso → habilitar Correo/contraseña.
2. Authentication → Configuración → Dominios autorizados: comprobar tu dominio de Hosting y `localhost` para desarrollo web.
3. Firestore Database: comprobar la base `(default)`.
4. Las reglas ya están publicadas. Para volver a publicarlas después de futuros cambios, desde PowerShell en la carpeta de `pubspec.yaml`:

```powershell
firebase.cmd login
firebase.cmd deploy --only firestore:rules --project vehiculogestoralquiler
flutter pub get
flutter run -d chrome
```

Ese despliegue actualiza reglas de acceso; no despliega funciones ni cambia el plan de facturación. Revisa y publica el archivo completo `firestore.rules`, sin sustituirlo por reglas abiertas.

## Activar el panel empresarial en la nube

El despliegue de Cloud Functions requiere Blaze y una cuenta de facturación vinculada. No se ha activado el plan ni se ha realizado pago alguno. Si no deseas habilitarlo, utiliza los emuladores del siguiente apartado.

Con Node.js 22 instalado:

```powershell
npm.cmd --prefix functions ci
firebase.cmd deploy --only functions:rental-business --project vehiculogestoralquiler
```

Las cuatro funciones están en `us-central1`: enviar solicitud, registrar/activar unidad, decidir solicitud y cancelar solicitud.

Después, un administrador del proyecto debe crear manualmente en Firestore:

- Documento `business_members/UID_DEL_OPERADOR`:
  - `companyId` (string): ID de la empresa.
  - `companyName` (string): nombre visible.
  - `active` (boolean): true.
- Documento `business_settings/ID_DE_EMPRESA`:
  - `acceptingRequests` (boolean): true.

IDs actuales del catálogo:
- `provider:rental-car-peru`
- `provider:peru-moto-tours`

Para una exposición, asigna únicamente cuentas del proyecto bajo tu control y usa unidades identificadas como DEMO. Los locales publicados no acreditan un convenio con esas empresas: no habilites recepción comercial en su nombre sin autorización. Los documentos de roles no pueden crearse desde la aplicación cliente.

El operador entra en Perfil → Gestión de empresa, registra una unidad del modelo correspondiente y atiende solicitudes. Puede activar/inactivar unidades. Inactivar no elimina reservas previas.

El cliente abre su comprobante y pulsa Enviar solicitud a la empresa, aceptando compartir nombre, país, modelo, fechas, importe y método. No se comparten la licencia ni los datos de la tarjeta/billetera con el panel.

Una transacción del servidor asigna la unidad y bloquea cada día del periodo [inicio, fin). Dos solicitudes solapadas no pueden confirmar la misma unidad. La cancelación libera el bloqueo. Rechazo, confirmación y finalización se gestionan por separado de la aceptación del cliente y del pago. Solo puede finalizarse un periodo confirmado que ya terminó.

## Probar sin facturación con emuladores

No cambia Firebase real. Usa un proyecto ficticio y una base local diferente (`alquiler_drift_demo`).

Terminal 1, en la raíz del proyecto:

```powershell
$env:JAVA_HOME = "C:\Program Files\Android\Android Studio\jbr"
$env:Path = "$env:JAVA_HOME\bin;$env:Path"
firebase.cmd emulators:start --only auth,firestore,functions --project demo-rental-acceptance
```

Terminal 2:

```powershell
flutter run -d chrome --dart-define=USE_FIREBASE_EMULATORS=true --dart-define=FIREBASE_EMULATOR_HOST=localhost
```

Para el emulador Android:

```powershell
flutter run -d ID_DEL_EMULADOR --dart-define=USE_FIREBASE_EMULATORS=true --dart-define=FIREBASE_EMULATOR_HOST=10.0.2.2
```

Las identidades creadas en este modo son del emulador; no utilizan las contraseñas ni cuentas reales. Para volver a producción ejecuta Flutter sin esos dos parámetros.

Pruebas automatizadas (solo emuladores, crean identidades ficticias locales):

```powershell
firebase.cmd emulators:exec --only auth,firestore,functions --project demo-rental-acceptance "npm.cmd --prefix functions run test:integration"
```

## Pagos y facturación: pendiente de proveedor

Se revisó el proyecto: contiene coordinación de Visa/Yape/Plin/efectivo y un comprobante interno. No contiene una pasarela ni integración tributaria. Ningún botón registra un pago como verificado y no hay claves comerciales configuradas.

Para incorporar cobros reales hace falta:
1. Elegir el proveedor y habilitar la cuenta comercial del negocio.
2. Probar su checkout con credenciales de prueba y pago tokenizado, sin recoger PAN/CVV en nuestros formularios.
3. Crear el pago en servidor a partir de una solicitud empresarial confirmada, su importe y moneda inmutables.
4. Verificar notificaciones del proveedor, firma, importe, moneda y referencia; hacer el procesamiento idempotente.
5. Solo entonces actualizar `paymentStatus`. La vuelta del navegador o una captura no acredita el pago.
6. Configurar cancelaciones, devoluciones y conciliación.

Para la factura/boleta electrónica hace falta identificar al emisor (RUC y razón social) y su sistema de emisión o proveedor de facturación. Se requieren datos fiscales del cliente, series/correlativos y respuesta de aceptación/rechazo del servicio tributario. El PDF actual no se convierte en factura por cambiar su título.

Las claves privadas, credenciales tributarias y certificados deben configurarse en el servidor/gestor de secretos, nunca en Flutter ni en GitHub. Se implementará el adaptador concreto una vez elegido el proveedor; esta entrega no incluye un adaptador ficticio que simule éxito.

Referencias:
- [Transacciones de Firestore](https://firebase.google.com/docs/firestore/manage-data/transactions).
- [Desplegar Functions y requisito de Blaze](https://firebase.google.com/docs/functions/get-started).
- [Pruebas y producción de Mercado Pago](https://www.mercadopago.com.pe/developers/es/docs/checkout-pro-orders/go-to-production?scope=prod) como ejemplo de proveedor, todavía sin seleccionar.
- [Sistema de emisión SUNAT](https://cpe.sunat.gob.pe/sistema_emision/see_sol).
