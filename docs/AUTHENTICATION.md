# Cuentas personales: Android y web

La entrada real de `main.dart` muestra `AuthShell`. Permite crear cuenta con nombre,
correo y contraseña, iniciar sesión, recuperar contraseña y cerrar sesión desde Perfil.
Firebase Authentication administra las contraseñas; no se guardan en Drift ni Firestore.

## Activación necesaria en la consola

1. Abrir el proyecto `vehiculogestoralquiler` en Firebase.
2. Authentication > Comenzar > Proveedores de acceso > Correo/contraseña: habilitar
   el acceso con contraseña (no se necesita enlace por correo).
3. Authentication > Configuración > Dominios autorizados: comprobar
   `vehiculogestoralquiler.web.app`. Para desarrollo web agregar `localhost` si falta.
4. Firestore ya tiene creada la base `(default)` y las reglas revisadas ya fueron publicadas el 28 de octubre de 2026. Para volver a publicarlas tras cambios:
   `firebase.cmd deploy --only firestore:rules --project vehiculogestoralquiler`.
   Las reglas conservan la colección existente `rental_users` y agregan `users`.
5. Probar localmente con `flutter run -d chrome` o el dispositivo Android.
6. Tras verificar el acceso, `flutter build web` y
   `firebase.cmd deploy --only hosting --project vehiculogestoralquiler`.

## Datos y separación

- Authentication asigna un UID permanente a cada cuenta.
- Firestore guarda `users/{uid}` con `uid`, `name`, `email` y `updatedAt`.
  Solo el propietario puede leer o escribir su documento; no se permite listar cuentas.
- Antes de entrar se confirma la escritura del perfil en Firestore. Ante error hay
  reintento y cierre de sesión; la app no informa un guardado que falló.
- El controlador se crea con `DriftRentalRepository(ownerId: user.uid)` y un usuario real.
- Drift conserva un archivo local con registros separados por `ownerId`.
  Es separación lógica por cuenta, no un servidor o archivo distinto por persona.
- Reservas, favoritos, licencias y preferencias permanecen locales y NO se sincronizan
  entre dispositivos en esta etapa. La cuenta sí permite autenticarse en ambos.
- Los datos anteriores `guest` se conservan. No se adjudican a la primera cuenta.
- Cerrar sesión elimina de la interfaz el controlador y el navegador de la cuenta.
  No borra sus registros locales. La siguiente cuenta obtiene otro controlador.
- La separación local protege el uso normal de la app; no sustituye los permisos
  de Firestore ni el bloqueo de un equipo compartido.

## Prueba manual de aceptación

1. Crear cuenta A; comprobar usuario en Authentication y `users/UID_A` en Firestore.
2. Añadir un favorito, licencia y solicitud en A.
3. Cerrar sesión desde Perfil; verificar que Atrás no muestra la sesión anterior.
4. Crear cuenta B; comprobar que no ve los datos de A.
5. Volver a A en el mismo dispositivo: comprobar que conserva sus datos.
6. Abrir A en otro dispositivo: autentica, pero no muestra los registros locales del primero.
7. Probar contraseña equivocada, recuperación de contraseña y pérdida de conexión.

No se han creado cuentas reales automáticamente ni se ha publicado esta versión web.
