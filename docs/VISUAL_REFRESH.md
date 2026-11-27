# Renovación visual

Implementada en `D:\Exposicion\alquiler_vehiculos` para Android y web.

- Tema claro: fondo gris suave, tarjetas blancas y acentos azules.
- Tema oscuro: superficies carbón y acentos coral. La preferencia existente de Perfil controla el tema.
- Navegación inferior flotante con contorno animado, selección visible y etiquetas para las cinco secciones. Respeta la preferencia del dispositivo de reducir animaciones.
- Inicio de sesión adaptable: fotografía de llaves, panel de formulario redondeado y distribución de dos columnas en escritorio. Conserva registro, validaciones y recuperación de contraseña con Firebase.
- Catálogo con tarjetas compactas en celular y cuadrícula en pantallas amplias; Favoritos y detalle conservan imágenes grandes. Precios, monedas y empresas proceden del catálogo existente.
- Reservas con fotografía, fechas, importe y acceso al comprobante. Las indicaciones siguen diferenciando solicitud, aceptación del cliente y pago por coordinar.
- Perfil con cabecera, datos personales, métodos de pago y preferencias. El editor admite foto opcional desde galería (web y Android) y cámara (Android), vista previa, eliminación, celular y aviso al salir sin guardar.

## Foto de perfil

`lib/services/profile_photo.dart` recorta y comprime la imagen a JPEG de 256 × 256 px. Rechaza archivos superiores a 8 MB, imágenes de más de 32 millones de píxeles y resultados demasiado grandes. No requiere Firebase Storage ni Cloud Functions: se conserva en el perfil privado y su copia sincronizada existente en `account_data/{uid}`. Firestore sigue sujeto a sus cuotas habituales.

El JSON de perfil admite el nuevo campo opcional `avatarData`; las cuentas anteriores siguen siendo válidas. No cambia la versión del esquema SQLite. Editar nombre, país, celular o foto preserva los demás campos.

## Imagen utilizada

Archivo incluido en el proyecto: `assets/branding/login_keys.png`. Generado con la herramienta integrada ImageGen (sin CLI ni claves adicionales). Instrucción visual: fotografía realista de un llavero de automóvil negro sobre un salpicadero azul marino, llaves hacia la derecha, luces urbanas desenfocadas al atardecer y espacio limpio a la izquierda para el texto; sin marcas, logotipos ni texto incorporado. La fotografía es decorativa; no representa vehículos ni empresas del catálogo.

## Ejecución

```powershell
cd D:\Exposicion\alquiler_vehiculos
flutter pub get
flutter run -d chrome
```

Para Android, usa `flutter devices` y después `flutter run -d ID_DEL_DISPOSITIVO`. Detén y vuelve a ejecutar la aplicación para cargar las fuentes y recursos nuevos. Los cambios son locales; no se publican en Hosting automáticamente.

## Verificación

Las pruebas cubren codificación y conservación de la foto, transferencia de perfil entre repositorios con claves locales distintas, navegación y colores de ambos temas, adaptación de pantallas, registro, reservas y comprobantes. Las capturas de comprobación se generan con `flutter test test/visual_refresh_test.dart` en `tmp/visual_qa/`. La prueba usa cuentas y bases de demostración; la comprobación final con las cuentas reales del propietario se realiza iniciando sesión en la aplicación.
