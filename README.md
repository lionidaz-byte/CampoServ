# CampoServ v1.0

Sistema de gestión de servicio técnico en campo para **Servicios Industriales del Norte (SINSA)**, Chihuahua.

Panel web (coordinación) + app Android (técnicos) sobre el mismo backend **Supabase**.

## Arquitectura

```text
┌─────────────────┐     ┌──────────────────┐
│  Panel Web      │     │  App Android     │
│  SvelteKit      │     │  Flutter         │
│  (Vercel)       │     │  (APK Releases)  │
└────────┬────────┘     └────────┬─────────┘
         │   Auth + REST + Realtime + Storage
         └────────────┬────────────────────┘
                      ▼
              ┌───────────────┐
              │   Supabase    │
              │ PostgreSQL    │
              │ Auth / RLS    │
              │ Storage       │
              │ Realtime      │
              └───────┬───────┘
                      │
        Nominatim · Open-Meteo · OSM · Resend
```

## Stack

| Capa | Tecnología |
|------|------------|
| Web | SvelteKit + Tailwind CSS + adapter Vercel |
| Móvil | Flutter (Android 10+) |
| Backend | Supabase (PostgreSQL, Auth, Storage, Realtime) |
| Mapas | Leaflet / flutter_map + OpenStreetMap |
| Clima | Open-Meteo |
| Geocodificación | Nominatim |
| Correo | Resend (capa gratuita) |

Sin cambios de costo respecto al stack de referencia del documento (solo se justifica el uso de Resend como proveedor de correo gratuito).

## Estructura del monorepo

```text
/web          Panel SvelteKit
/mobile       App Flutter
/supabase     Migraciones SQL + seed
BITACORA_IA.md
README.md
```

## Historias implementadas

### Obligatorias (MVP)
- [x] HU-01 Despliegue web automático (listo para Vercel ← GitHub `main`)
- [ ] HU-02 APK en GitHub Releases *(compilar cuando Flutter esté instalado)*
- [x] HU-03 Inicio de sesión y roles
- [x] HU-04 Plantas con geocodificación y geocerca
- [x] HU-05 Crear orden con pronóstico
- [x] HU-06 Tablero y detalle
- [x] HU-07 Mis órdenes (app)
- [x] HU-08 Check-in por geocerca (app)
- [x] HU-09 Fotos y cierre (app)
- [x] HU-10 Enviar reporte por correo
- [x] HU-11 Tablero en tiempo real

### Extras
- [x] HU-15 Dashboard de indicadores
- [x] HU-17 Aviso de día feriado
- [x] HU-18 Cancelar órdenes
- [x] HU-19 Cómo llegar (app)
- [x] HU-12 Mapa en la app *(si el código móvil lo incluye)*

## Variables de entorno

### Web (`web/.env` — no subir secretos)

```env
PUBLIC_SUPABASE_URL=
PUBLIC_SUPABASE_ANON_KEY=
RESEND_API_KEY=
RESEND_FROM=CampoServ <onboarding@resend.dev>
```

En Vercel: mismas variables. Solo `PUBLIC_*` llega al navegador.

### Móvil (dart-define al compilar)

```bash
--dart-define=SUPABASE_URL=...
--dart-define=SUPABASE_ANON_KEY=...
```

## Setup local

### 1. Supabase
1. Crea un proyecto gratis en [supabase.com](https://supabase.com).
2. SQL Editor → ejecuta `supabase/migrations/001_init.sql`.
3. Authentication → Users: crea `laura@…` (coordinadora) y dos técnicos.
4. En SQL:
   ```sql
   update public.perfiles set rol = 'coordinador', nombre = 'Laura Méndez' where email = 'laura@...';
   update public.perfiles set rol = 'tecnico', nombre = 'Miguel Torres' where email = 'miguel@...';
   ```
5. Ejecuta el seed de plantas en `supabase/seed.sql` y crea 8 órdenes de prueba.
6. Database → Replication: confirma que `ordenes` está en Realtime.

### 2. Web
```bash
cd web
cp .env.example .env   # completa valores reales
npm install
npm run dev
```

### 3. Móvil
Ver `mobile/README.md`. Resumen (requiere Flutter en PATH):
```powershell
cd mobile
.\setup_android.ps1   # flutter create + permisos + minSdk 29
flutter run --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...
flutter build apk --release --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...
```

## Despliegue (último paso)

1. Crear repo en GitHub y `git remote add origin …`
2. Importar en Vercel el directorio `web` (Root Directory = `web`)
3. Pegar env vars
4. Push a `main` → deploy automático (HU-01)
5. Subir APK a GitHub Releases (HU-02)

## Usuarios de prueba

Credenciales **fuera del repositorio** (entrégalas por separado al profesor):
- 1 Coordinador (panel web)
- 2 Técnicos (app)

## Licencia / curso

Proyecto Final — Programación Asistida con IA — FCA UACH — 2026.
