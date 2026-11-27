# Idiomas y países

La aplicación incluye español, inglés y portugués sin servicios de traducción externos. El idioma se cambia en Perfil > Idioma y se guarda por cuenta. La sincronización existente permite recuperarlo en otro equipo con esta versión de la aplicación.

Las traducciones están en `assets/data/translations.json`; `lib/l10n/app_strings.dart` resuelve textos y parámetros sin modificar nombres de personas, empresas, importes ni identificadores. Los diálogos de Flutter utilizan sus traducciones integradas. El comprobante PDF recibe el idioma seleccionado. Para agregar un idioma hay que traducir el catálogo y añadirlo a los idiomas admitidos; no existe traducción automática.

El selector de país incluye 249 países y territorios, con búsqueda sin distinguir tildes y nombres en los tres idiomas. Por compatibilidad se conserva el nombre español en el perfil y se localiza su presentación. Los datos previos no se eliminan.

Los nombres territoriales proceden de Unicode CLDR: https://github.com/unicode-org/cldr-json . Datos obtenidos el 30 de octubre de 2026. Se incluyen los códigos ISO de dos letras, excluyendo regiones especiales y códigos desconocidos. Véase `licenses/UNICODE-LICENSE.txt`.

La base local pasa a la versión 8 y agrega `profiles.language_code` con valor inicial `es`. La migración conserva perfiles, reservas y preferencias previas. No requiere nuevas APIs, claves, Functions ni cambios de permisos de Firebase.

Verificación: `flutter test test/preferences_test.dart` comprueba idiomas, búsqueda de países, contraste del perfil, persistencia y migración. `test/cloud_account_test.dart` comprueba la transferencia del idioma junto con los datos de cuenta entre repositorios de prueba.
