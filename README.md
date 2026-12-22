# Mantralia

App Flutter basada en `mandaladiseñoazul.pen`. Referencia: iPhone 16 Plus, 430 × 932 puntos. El contenido adapta su ancho y permite desplazamiento con pantallas pequeñas, horizontal, texto ampliado y teclado abierto.

La revisión del 17 de octubre de 2026 adapta la dirección visual de [Luma, de Mikalai Haluza](https://www.behance.net/gallery/256074845/AI-Powered-Wellness-SaaS-UXUI-Design-Luma): fondos oscuros, acentos verdes, paneles claros y jerarquía limpia. Conserva el logotipo oficial, las fuentes y las imágenes propias de Mantralia; no incorpora activos de Luma. Ocho pantallas nuevas se diseñaron primero en Pen y se exportaron a `design/luma-ux-20261017/`.

La [propuesta de prácticas y acciones cotidianas](docs/PRACTICAS_Y_ACCIONES_COTIDIANAS.md) queda integrada como documento de producto. La implementación local se describe a continuación; sincronización por cuenta, acceso Full y piloto siguen pendientes.

## Ejecutar

SDK aislado de este proyecto: Flutter 3.47.7 y Dart 3.13.5.

```sh
./tool/flutter pub get
./tool/flutter run -d <dispositivo>
```

`MANTRALIA_FLUTTER_SDK` permite indicar otra instalación compatible. Los recursos y fuentes se incluyen localmente y conservan sus licencias.

## Versiones de Android

`pubspec.yaml` define la versión visible y el número de compilación en `version: X.Y.Z+N`. Para cada versión que distribuyas, incrementa `X.Y.Z` según el alcance del cambio y aumenta siempre `N`. Registra ambos valores en Git.

Compila con `./tool/flutter build apk --release` para tomar ambos valores del manifiesto. La APK se genera en `build/app/outputs/flutter-apk/app-release.apk`. Nombra la copia distribuida `Mantralia-X.Y.Z.apk` y usa la etiqueta de Git `vX.Y.Z` para identificar el commit de esa versión.

## Recorridos

- Splash «La realidad que quieres experimentar, ya existe» → bienvenida → primera práctica. Las visitas recurrentes abren Inicio.
- Personalización opcional, estado de ánimo, recomendaciones y guías escritas de meditación.
- Inicio y Prácticas → Metafísica: creencia → intención → pausa escrita → compromiso.
- Inicio y Prácticas → Ikigai: sentido cotidiano → preguntas abiertas → compromiso.
- Compromiso: acción y fecha/hora futura → guardado explícito → confirmación. Consulta, edición y eliminación desde Mi diario. Editar conserva el ID y no duplica registros.
- Navegación permanente: Hoy, Explorar, Progreso, Diario y Perfil. Explorar tiene búsqueda y filtros funcionales.
- Hoy ofrece un paso principal o permite retomar la única acción activa. Tres necesidades conducen a una propuesta editable con criterio de finalización, duración de 2–10 minutos y momento opcional («Cuando…, haré…»).
- Elegir → empezar → reconocer el avance. Ajustar, pausar y descartar conservan el historial. El temporizador es opcional y nunca completa una acción. La preparación escrita también es opcional.
- La comprobación permite «Lo hice», «Avancé una parte» y «Quiero ajustarlo». Omitir no crea eventos y evita repetirla durante la visita.
- Siete experiencias a ritmo propio. Progreso muestra por separado días de práctica guiada y pasos realizados declarados por la persona. No hay puntuación de bienestar ni obligación de días consecutivos.

Las respuestas se conservan al volver dentro del recorrido. Salir sin guardar no crea registros. Solo se muestran datos introducidos por la persona. Todo se guarda en este dispositivo; aún no hay sincronización remota. Los fallos de almacenamiento conservan el formulario para reintentar.

Las acciones y sesiones se guardan en el registro local versionado `engagement.v1`, separado del diario existente. Las escrituras se serializan y una finalización repetida con el mismo ID no añade otro evento. Los eventos conservan fecha local y origen declarado; no incluyen el texto privado de la acción ni su reflexión. No se envía analítica a ningún servicio. Los datos locales no se presentan como datos sincronizados o cifrados de una cuenta.

Los recordatorios están apagados inicialmente. Guardar con la opción activada pide permiso y programa una notificación local en la zona horaria del dispositivo. Editar la reprograma; eliminar el compromiso la cancela. Android usa programación aproximada, sin pedir acceso a alarmas exactas. La notificación no expone el contenido privado de la reflexión.

Las imágenes se copiaron de los nodos aprobados de Pen. `design/purpose-source.txt` conserva los textos y contextos del nuevo módulo.

## Comprobaciones

```sh
./tool/flutter analyze
./tool/flutter test test/widget_test.dart test/purpose_test.dart test/actions_test.dart
./tool/flutter drive --driver=test_driver/integration_test.dart --target=integration_test/app_test.dart -d <simulador-ios>
```

Los 52 casos de lógica y widgets prueban siete tamaños entre 320 × 568 y 932 × 430, con texto a escala 1 y 2 y teclado abierto. Cubren validación, navegación, persistencia, edición, eliminación, permisos denegados, escrituras rechazadas, acciones idempotentes, búsqueda, progreso parcial y separación entre práctica y acción. La integración recorre bienvenida, meditación, metafísica, ikigai, diario y el nuevo recorrido de acciones; también comprueba registro y cancelación de recordatorios locales en iOS. La primera ejecución puede requerir aceptar el permiso de notificaciones del simulador. Las capturas se guardan en `qa/iphone16plus/`. Los resultados actuales se documentan en `qa/luma-verification.json` al terminar la comprobación nativa.

En volúmenes externos se declaran assets y pruebas explícitamente para evitar que Flutter lea metadatos AppleDouble `._*` como recursos.

## Pendiente

Autenticación, recuperación de cuenta, sincronización remota y control de acceso Full aún no están conectados a un backend. Las guías son escritas; no hay generación de audio o voz clonada. El piloto y la utilidad del acompañamiento requieren evaluación con usuarios. La recomendación de arquitectura del proyecto es Go + PostgreSQL; no se ha desplegado un servidor desde este proyecto. Android requiere validación nativa aparte.
