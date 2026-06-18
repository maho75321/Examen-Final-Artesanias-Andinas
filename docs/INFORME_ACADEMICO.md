# Informe Academico - Artesanias Andinas

## Introduccion

Artesanias Andinas es una aplicacion movil construida en Flutter que aplica Clean Architecture para gestionar productos artesanales y, como evaluacion final, incorpora un modulo de cotizacion inteligente. Este modulo permite analizar una artesania mediante imagen, estimar su valor, registrar la ubicacion del taller o tienda, consultar al asistente Tupac y guardar la informacion en Firestore.

La implementacion integra los laboratorios previos de autenticacion, persistencia, geolocalizacion, camara, biometria, chatbot y vision artificial. El resultado es un flujo funcional orientado a compradores y artesanos que necesitan una tasacion rapida y contextualizada de piezas andinas.

## Objetivo General

Implementar un modulo funcional de cotizacion de artesanias andinas que integre GPS Tracking, autenticacion biometrica, Gemini Vision, chatbot Tupac y Firestore, cumpliendo la rubrica oficial del examen.

## Objetivos Especificos

- Proteger el acceso y acciones sensibles con autenticacion biometrica.
- Capturar o seleccionar imagenes de artesanias.
- Analizar imagenes con Gemini Vision y prompt especializado.
- Extraer datos relevantes: tipo, tecnica, origen, materiales y precio.
- Obtener ubicacion GPS y visualizarla en un mapa.
- Permitir preguntas al chatbot Tupac con contexto de cotizacion.
- Persistir cotizaciones en Firestore.
- Mostrar historial de cotizaciones.
- Validar la implementacion con pruebas unitarias.

## Marco Teorico

### Flutter

Flutter es el framework principal usado para construir la interfaz multiplataforma. Permite crear pantallas declarativas, reactivas y consistentes para Android, iOS, web y escritorio.

### Clean Architecture

La arquitectura separa responsabilidades en capas. `domain` contiene entidades y contratos, `data` contiene modelos, datasources y repositorios concretos, y `presentation` contiene controllers, paginas y widgets. Esto mejora mantenibilidad, pruebas y escalabilidad.

### Riverpod

Riverpod administra estado en la capa de presentacion. En el modulo de cotizacion, `cotizacionProvider` expone el estado del flujo: autenticacion, analisis, ubicacion, guardado, historial y chat contextual.

### Firebase y Firestore

Firebase se usa para autenticacion y servicios cloud. Firestore almacena la coleccion `cotizaciones`, permitiendo persistir historial y consultar registros guardados por usuario.

### Drift

Drift proporciona persistencia local con SQLite en los laboratorios previos del proyecto. Aunque el modulo de examen guarda cotizaciones en Firestore, Drift se mantiene como parte de la arquitectura existente.

### GPS

La geolocalizacion se implementa con `geolocator`. El modulo reutiliza `GetCurrentLocationUseCase` para obtener latitud, longitud y precision.

### Biometria

La autenticacion biometrica se implementa con `local_auth`. El modulo reutiliza `AuthenticateBiometricUseCase` para verificar identidad al ingresar y antes de acciones sensibles.

### Camara

La captura y seleccion de imagenes se implementan con `image_picker`. El modulo reutiliza `TakePhotoUseCase` y `PickFromGalleryUseCase`.

### Gemini Vision

Gemini Vision analiza la imagen de la artesania. Se agrego `AnalysisMode.cotizacion` y un prompt especializado para obtener datos de tasacion, materiales, origen y precio estimado.

### Chatbot Tupac

Tupac es el asistente IA del proyecto. El modulo usa `SendMessageStreamingUseCase` con el contexto generado por la cotizacion para responder preguntas sobre la pieza y su valor.

## Desarrollo

Se creo `features/cotizacion` con estructura Clean Architecture. En `domain` se definio `CotizacionEntity` y el contrato `CotizacionRepository`. En `data` se implemento `CotizacionModel`, `CotizacionFirestoreDataSource` y `CotizacionRepositoryImpl`. En `presentation` se creo `CotizacionNotifier`, `CotizacionPage`, `CotizacionCard` y `CotizacionMap`.

La ruta `/cotizacion` fue registrada en `app_router.dart`, y se agrego acceso desde la pantalla principal de productos. En `injection_container.dart` se registraron `CotizacionDataSource`, `CotizacionRepository` y `CotizacionNotifier`.

El flujo comienza con biometria. Luego el usuario captura o selecciona una imagen. Gemini Vision analiza la pieza con el prompt de cotizacion. El controller acumula streaming, extrae campos estructurados y captura ubicacion GPS. La UI muestra foto, analisis Markdown, tarjeta resumen, mapa y panel de Tupac. Finalmente, el usuario guarda la cotizacion en Firestore y puede consultar el historial.

## Resultados

- Modulo `/cotizacion` integrado al router.
- Biometria integrada al acceso y acciones sensibles.
- Captura por camara y galeria reutilizando Lab 18.
- Analisis Gemini Vision con prompt especifico de cotizacion.
- Extraccion de tipo, tecnica, origen, material y precios.
- GPS y mapa reutilizando Lab 17.
- Chatbot Tupac contextualizado reutilizando Lab 19.
- Guardado e historial en Firestore.
- Pruebas unitarias del modulo agregadas.
- `flutter analyze` sin issues.
- `flutter test` completo con 78 pruebas pasando.

## Conclusiones

1. El modulo de cotizacion cumple el objetivo del examen al integrar tecnologias de varios laboratorios en un flujo unico.
2. Clean Architecture facilito reutilizar casos de uso existentes sin duplicar logica.
3. Riverpod permitio manejar un estado complejo de forma clara y reactiva.
4. Gemini Vision aporta valor funcional al estimar caracteristicas y precio de una pieza artesanal.
5. Firestore permite persistir cotizaciones y construir historial cloud por usuario.

## Recomendaciones

1. Probar la demo en un dispositivo fisico con biometria, camara y GPS reales.
2. Validar reglas de seguridad Firestore antes de publicar el proyecto.
3. Agregar subida real de imagenes a Firebase Storage para completar `imageUrl`.
4. Mejorar la extraccion estructurada solicitando a Gemini una respuesta JSON adicional.
5. Agregar pruebas de widget para la pantalla `CotizacionPage`.

## Referencias

- Documentacion oficial de Flutter.
- Documentacion oficial de Firebase Authentication.
- Documentacion oficial de Cloud Firestore.
- Documentacion de Riverpod.
- Documentacion de Drift.
- Documentacion de geolocator.
- Documentacion de local_auth.
- Material de laboratorios 15, 16, 17, 18, 19 y 20.
