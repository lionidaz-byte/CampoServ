# CampoServ — App móvil (Flutter / Android)

Aplicación para **técnicos de campo**: órdenes abiertas, check-in con geocerca (150 m), evidencias Antes/Después y cierre de orden. Backend **Supabase** (mismo que la web).

## Requisitos

- Flutter SDK 3.16+ (stable)
- Android SDK, JDK 17
- Cuenta y proyecto Supabase con tablas `perfiles`, `plantas`, `ordenes`, `evidencias` y bucket Storage `evidencias`

## Primera vez en este repositorio (sin carpeta `android/` completa)

Este repo incluye **`lib/`**, `pubspec.yaml` y tema listos. El scaffolding Gradle de Flutter se genera con la CLI:

```powershell
cd mobile
.\setup_android.ps1
```

O manualmente:

```bash
cd mobile
flutter create . --platforms=android --org com.camposerv --project-name campo_serv
flutter pub get
```

### AndroidManifest y minSdk

En `android/app/src/main/AndroidManifest.xml`, agrega **antes** de `<application>`:

```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
<uses-permission android:name="android.permission.CAMERA"/>
```

En `android/app/build.gradle` o `build.gradle.kts`, en `defaultConfig`:

```kotlin
minSdk = 29
```

Ver también `android/overlay/AndroidManifest.snippet.xml`.

## Variables de entorno (compilación)

No hay `.env` en el cliente. Pasa credenciales en **compile time**:

```bash
flutter pub get
flutter build apk --release \
  --dart-define=SUPABASE_URL=https://TU_PROYECTO.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=TU_ANON_KEY
```

Para depuración:

```bash
flutter run --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...
```

## Funcionalidades (MVP)

| HU | Descripción |
|----|-------------|
| HU-03 | Login email/contraseña; solo `perfiles.rol = tecnico` |
| HU-07 | Lista órdenes `ASIGNADA` / `EN_SITIO`, pull-to-refresh, detalle con clima |
| HU-08 | Check-in dentro de 150 m → `EN_SITIO`, lat/lng y `hora_llegada` |
| HU-09 | En sitio: fotos Antes/Después, notas, cierre → `COMPLETADA` |
| HU-19 | Botón **Cómo llegar** (geo / Google Maps) |
| HU-12 | Mapa `flutter_map` con planta, geocerca y técnico |

## Estructura `lib/`

```
lib/
  main.dart
  config.dart
  theme/app_theme.dart
  models/
  services/
  screens/
  utils/
  widgets/
```

## Tema

Azul acero `#1B4F72`, acentos amarillo seguridad `#F1C40F`, fondo blanco, texto oscuro. Botones mínimo 48 dp.

## Notas

- `url_launcher` se usa para navegación externa (HU-19); incluido en `pubspec.yaml`.
- Sin Flutter instalado en la máquina de scaffolding: instala Flutter y ejecuta los pasos anteriores para generar `android/` y compilar.