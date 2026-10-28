# Licencias de conducir

Abre **Perfil → Licencia de conducir**. Hay secciones para Auto, Moto y
Mototaxi. Pulsa «Agregar licencia» y registra número, categoría, entidad
emisora, fecha de emisión, vencimiento y restricciones opcionales.
No se piden ni se guardan fotos nuevas del frente o reverso.

- Auto particular: A-I o categorías superiores de clase A que la incluyen.
- Moto: B-IIb o B-IIc.
- Mototaxi: B-IIc. Un mismo documento B-IIc aparece en Moto y Mototaxi;
  se edita o elimina una sola vez, sin duplicarlo.

Para clase B, registra la municipalidad provincial que figura en el documento.
La categoría no se asigna por el vehículo: elige la que realmente tienes.
La aplicación no comprueba autenticidad ni reemplaza la consulta oficial.
Todos los documentos declarados quedan **pendientes de revisión por la empresa**.
La vigencia por fechas se muestra por separado, con aviso dentro de 30 días.

## Reservas

Después de seleccionar fechas, elige una licencia compatible que cubra desde
la salida hasta el día de entrega, incluido ese día. Puedes abrir «Gestionar
mis licencias» y volver al selector. Los documentos incompletos, vencidos o
que vencen antes de la entrega no permiten continuar. El repositorio también
valida estas condiciones al guardar, aunque se intente saltar la pantalla.

Cada solicitud conserva una copia cifrada de los datos declarados en ese
momento. Editar o eliminar una licencia no cambia las solicitudes anteriores.
En los listados se oculta parte del número; el formulario permite corregirlo.
Las reservas anteriores siguen visibles aunque no tengan una licencia asociada.
El catálogo actual sigue ofreciendo autos y motos: registrar una licencia de
mototaxi no añade vehículos ni empresas ficticias al catálogo.

## Datos anteriores y ejecución

La base local se actualiza automáticamente al esquema 3. La licencia anterior
se conserva con ID `legacy-<identidad>` y puede completarse desde el módulo;
por ejemplo, puede faltar la entidad emisora. Las referencias antiguas a fotos
no se muestran ni se utilizan en los registros nuevos. No se borran archivos
antiguos automáticamente. Editar una licencia reemplaza sus datos por el
formato nuevo sin campos de fotografías.

Los documentos pertenecen a la identidad local actual. Olvidar los datos del
cliente en una reserva conserva sus licencias. No hay verificación oficial,
sincronización entre dispositivos ni envío a la empresa.

Cierra y vuelve a ejecutar la aplicación después de actualizar; hot reload no
sustituye la reapertura de la conexión a la base. No desinstales ni borres datos.

```powershell
flutter pub get
flutter analyze
flutter test
flutter run -d ID_DEL_DISPOSITIVO
# Para web, conserva el mismo origen para recuperar tus datos locales:
flutter run -d web-server --web-hostname=localhost --web-port=7357
```

Referencia de categorías: [MTC: tipos de licencia](https://www.gob.pe/262-tipos-de-licencia-de-conducir-brevete).
