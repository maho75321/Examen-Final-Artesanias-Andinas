# Guia de Sustentacion

## 1. Que hace el proyecto?

Artesanias Andinas permite visualizar productos artesanales y, en el modulo de examen, cotizar una artesania a partir de una foto. La app analiza la imagen con Gemini Vision, estima tipo, tecnica, origen, materiales y precio, registra GPS, permite preguntar a Tupac y guarda la cotizacion en Firestore.

## 2. Que tecnologias utiliza?

Flutter, Dart, Clean Architecture, Riverpod, GetIt, Firebase Auth, Firestore, Drift, geolocator, flutter_map, image_picker, local_auth, Firebase AI/Gemini Vision y flutter_markdown.

## 3. Que parte corresponde al examen?

El modulo `lib/features/cotizacion` y la ruta `/cotizacion`. Tambien se modifico Vision para agregar `AnalysisMode.cotizacion`, se registraron dependencias en `injection_container.dart`, se agrego ruta en `app_router.dart` y se crearon tests en `test/features/cotizacion`.

## 4. Como funciona la biometria?

El modulo usa `AuthenticateBiometricUseCase`, que consulta `BiometricDataSource` y `local_auth`. Primero valida disponibilidad y luego solicita autenticacion con una razon visible para el usuario. Se ejecuta al entrar y antes de acciones sensibles como capturar, guardar o preguntar a Tupac.

## 5. Como funciona Gemini Vision?

La imagen se lee como bytes y se envia a `AnalyzeImageUseCase`. El datasource de Vision usa `FirebaseAI.googleAI` y un prompt especializado de cotizacion. La respuesta llega por streaming y se muestra progresivamente en Markdown.

## 6. Como funciona el GPS?

El modulo reutiliza `GetCurrentLocationUseCase` del Lab 17. Este obtiene latitud, longitud, precision y timestamp. La ubicacion se guarda en la entidad y se muestra con `CotizacionMap`.

## 7. Como funciona el mapa?

`CotizacionMap` reutiliza `GpsTrackMap`, que internamente usa `flutter_map` y OpenStreetMap. Se centra en la ubicacion capturada y muestra un marcador.

## 8. Como funciona Tupac?

Tupac usa `SendMessageStreamingUseCase`. El controller construye un contexto con el analisis, tipo, tecnica, origen, materiales y precios. Ese contexto se envia junto con la pregunta para obtener respuestas relevantes.

## 9. Como funciona Firestore?

`CotizacionFirestoreDataSource` guarda documentos en la coleccion `cotizaciones`. El modelo implementa `toFirestore` y `fromFirestore`, y el repositorio expone create, update, getById, getHistorial y delete.

## 10. Como funciona la cotizacion inteligente?

El usuario toma o selecciona una foto. Gemini Vision analiza la pieza con prompt de tasacion. El controller parsea la respuesta para obtener campos estructurados y crea `CotizacionEntity`. Luego agrega GPS, permite chat contextual y guarda el resultado.

## 11. Que patron arquitectonico utiliza?

Clean Architecture con Repository Pattern, DataSource Pattern, StateNotifier con Riverpod e inyeccion de dependencias con GetIt.

## 12. Que ventajas aporta Clean Architecture?

Permite separar UI, negocio y datos; facilita pruebas unitarias; evita duplicacion de logica; permite cambiar Firestore o Gemini sin romper la pantalla; y mantiene el codigo organizado por features.

## 13. Que pruebas se implementaron?

Se agregaron `cotizacion_test.dart`, `cotizacion_entity_test.dart`, `cotizacion_repository_test.dart` y `cotizacion_controller_test.dart`. Validan entidad, parser, repositorio y flujo principal del controller con fakes.

## 14. Que mejoras futuras se podrian implementar?

Subida de imagenes a Firebase Storage, respuesta JSON estructurada de Gemini, reglas Firestore por usuario, pruebas widget, modo offline con Drift para cotizaciones y exportacion PDF del reporte.
