# Artesanias Andinas

Aplicacion Flutter academica para catalogo y cotizacion inteligente de artesanias andinas. El proyecto conserva la estructura existente de Clean Architecture y agrega el modulo final `features/cotizacion`, que integra autenticacion biometrica, camara, Gemini Vision, GPS, mapa, chatbot Tupac y Firestore.

## Objetivo General

Implementar un flujo funcional para cotizar una pieza artesanal andina a partir de una imagen, generando analisis con IA, ubicacion GPS, consulta contextual al asistente Tupac, guardado en Firestore e historial de cotizaciones.

## Objetivos Especificos

- Reutilizar los laboratorios previos sin duplicar servicios.
- Proteger el modulo de cotizacion con biometria.
- Capturar o seleccionar una foto de artesania.
- Analizar la imagen con Gemini Vision usando prompt de tasacion.
- Extraer tipo, tecnica, origen, materiales y precio estimado en USD/PEN.
- Capturar ubicacion GPS y mostrarla en un mapa.
- Consultar a Tupac con el contexto de la cotizacion.
- Guardar y listar el historial en la coleccion `cotizaciones`.
- Validar el modulo con pruebas unitarias y `flutter analyze`.

## Arquitectura

El proyecto sigue Clean Architecture por feature:

```text
lib/
  core/
    database/          Drift y tablas locales
    di/                GetIt e inyeccion de dependencias
    providers/         Providers globales de Firebase
    router/            GoRouter
    theme/             Material 3
  features/
    auth/              Firebase Auth y biometria
    camera/            Camara y galeria
    location/          GPS y mapa
    ai_chat/           Chatbot Tupac
    vision_analysis/   Gemini Vision
    cotizacion/        Modulo del examen final
```

Cada feature separa `domain`, `data` y `presentation`. El modulo `cotizacion` orquesta casos de uso existentes desde su controller, manteniendo repositorios y datasources desacoplados.

## Tecnologias

- Flutter y Dart
- Material 3
- Riverpod
- GetIt
- Firebase Core
- Firebase Authentication
- Cloud Firestore
- Firebase AI / Gemini Vision
- Drift y SQLite
- Geolocator
- Flutter Map / OpenStreetMap
- Image Picker
- Local Auth
- Flutter Markdown
- Mockito y Flutter Test

## Modulos

- Lab 15: Firebase Authentication, login, registro y persistencia de sesion.
- Lab 16: Drift, SQLite, tablas, DAOs y persistencia local; Firestore para sincronizacion e historial.
- Lab 17: GPS, geolocalizacion, tracking y mapas.
- Lab 18: camara, seleccion de imagenes y biometria.
- Lab 19: chatbot Gemini Tupac con streaming.
- Lab 20: Gemini Vision para analisis de imagenes.
- Examen Final: cotizacion inteligente de artesanias.

## Modulo Cotizacion

Ruta principal:

```text
/cotizacion
```

Archivos principales:

```text
lib/features/cotizacion/
  domain/entities/cotizacion_entity.dart
  domain/repositories/cotizacion_repository.dart
  data/datasources/cotizacion_datasource.dart
  data/models/cotizacion_model.dart
  data/repositories/cotizacion_repository_impl.dart
  presentation/controllers/cotizacion_controller.dart
  presentation/pages/cotizacion_page.dart
  presentation/widgets/cotizacion_card.dart
  presentation/widgets/cotizacion_map.dart
```

Flujo implementado:

1. El usuario entra a `/cotizacion`.
2. La app solicita biometria.
3. El usuario toma foto o elige imagen de galeria.
4. Gemini Vision analiza la imagen en modo `AnalysisMode.cotizacion`.
5. El controller extrae tipo, tecnica, origen, material y precios.
6. Se captura ubicacion GPS.
7. Se muestra mapa con marcador y precision.
8. Tupac responde preguntas usando el contexto de la cotizacion.
9. La cotizacion se guarda en Firestore.
10. El historial se muestra desde la coleccion `cotizaciones`.

## Firestore

Coleccion:

```text
cotizaciones
```

Campos guardados:

```text
id
imagePath
imageUrl
analysisText
tipo
tecnica
origen
material
precioEstimadoUsd
precioEstimadoSoles
latitud
longitud
accuracy
altitude
speed
locationTimestamp
createdAt
esPublica
userId
```

CRUD implementado:

- `create`
- `update`
- `getById`
- `getHistorial`
- `delete`

## Configuracion

### Firebase

El proyecto inicializa Firebase en `lib/main.dart` usando `DefaultFirebaseOptions.currentPlatform`. Debe existir configuracion valida en `lib/firebase_options.dart` y el proyecto Firebase debe tener habilitados Authentication, Firestore y Firebase AI.

### Gemini

Gemini Vision se integra en `lib/features/vision_analysis/data/datasources/vision_datasource.dart` mediante `FirebaseAI.googleAI`. El modo de cotizacion usa un prompt especializado para tasacion de artesanias andinas.

### Android

`android/app/src/main/AndroidManifest.xml` incluye permisos para:

- GPS fino y aproximado
- Camara
- Lectura de imagenes
- Biometria

`MainActivity.kt` extiende `FlutterFragmentActivity`, requerido para `local_auth`.

### iOS

`ios/Runner/Info.plist` incluye descripciones de uso para ubicacion, camara, galeria y Face ID.

## Ejecucion

```bash
flutter pub get
flutter run
```

## Pruebas

Pruebas del modulo de examen:

```bash
flutter test test/features/cotizacion
```

Pruebas completas:

```bash
flutter test
```

Analisis estatico:

```bash
flutter analyze
```

Resultado validado:

- `flutter analyze`: sin issues.
- `flutter test`: 78 pruebas pasando.

## Documentacion Academica

- `docs/INFORME_ACADEMICO.md`
- `docs/GUIA_SUSTENTACION.md`
- `docs/REPORTE_FINAL_EXAMEN.md`

## Autor

Grupo Flutter

## Licencia

Uso academico.
