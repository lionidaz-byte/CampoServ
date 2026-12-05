# Reporte de actividades — publicación de CampoServ

Fecha: 4 de diciembre de 2026  
Proyecto: CampoServ (panel web SvelteKit, app Flutter y esquema Supabase)  
Cuenta de GitHub y Vercel: `lionidaz-byte`

## Resultado

| Destino | Estado | Dirección |
|---------|--------|-----------|
| GitHub | Publicado en `main` | https://github.com/lionidaz-byte/CampoServ |
| Vercel | Producción en línea (panel de acceso) | https://camposerv-three.vercel.app |
| Supabase | Pendiente de inicio de sesión | — |
| Deploy automático GitHub → Vercel | Pendiente: la app de Vercel no tiene acceso al repositorio | — |

El sitio responde: `/` redirige a `/login` y la página de inicio de sesión de CampoServ carga (HTTP 200). El inicio de sesión todavía no funciona porque la base de datos no está creada: el proyecto local solo tenía valores de ejemplo (`placeholder.supabase.co`).

## Actividades realizadas

1. **Revisión del monorepo.** Panel en `web/` (SvelteKit, adapter de Vercel), app en `mobile/` y esquema en `supabase/migrations/001_init.sql` más `supabase/seed.sql`. `web/.env` no se subió: contiene solo placeholders y está en `.gitignore`.

2. **Git y GitHub.** El repositorio local no tenía commits. Se creó el commit inicial en `main` (77 archivos) y el repositorio público `CampoServ`. Remote `origin` apunta a GitHub y `main` quedó publicado.

3. **Proyecto en Vercel `camposerv`.**
   - Directorio raíz: `web`
   - Framework: SvelteKit
   - Node.js: 22.x
   - Comando de build: `npm run build`
   - Se desactivó Vercel Authentication para que el panel sea público.
   - Build de producción correcto (adapter Vercel, aproximadamente 12 s en la máquina de build).
   - Variables guardadas en Production, Preview y Development: `PUBLIC_SUPABASE_URL`, `PUBLIC_SUPABASE_ANON_KEY` y `RESEND_FROM`. Hoy apuntan al placeholder; hay que sustituirlas cuando exista el proyecto de Supabase. `RESEND_API_KEY` no se configuró (no hay clave de Resend).

4. **Comprobación del sitio.** `https://camposerv-three.vercel.app` devuelve 303 hacia `/login`. El HTML de login muestra “CampoServ” y el formulario de correo y contraseña.

5. **Ajuste de `.gitignore`.** Se ignoran `.vercel/`, `.env.local` y `supabase/.temp/` para no versionar metadatos ni tokens locales del CLI.

## Lo que no se pudo cerrar

- **Base de datos.** No hay sesión ni token de Supabase en esta máquina. Al abrir el panel, Supabase pidió “Continue with GitHub” y GitHub mostró el formulario de contraseña. No se escribió ninguna contraseña ni se creó una cuenta ajena. Sin eso no se puede ejecutar `001_init.sql`, el seed de plantas, el bucket `evidencias` ni los usuarios de prueba.
- **Deploy automático (HU-01).** `vercel git connect` falló: la instalación de GitHub de Vercel no tiene acceso a `lionidaz-byte/CampoServ`. Los otros proyectos de la misma cuenta tampoco están conectados a Git; este despliegue se hizo con el CLI. Un push a `main` todavía no redespliega solo.

## Siguiente paso para terminar la base y el deploy automático

Iniciar sesión en GitHub en el navegador (la pestaña “Sign in to GitHub to continue to Supabase” ya está abierta). Con esa sesión se puede:

1. Crear el proyecto Supabase y aplicar el SQL.
2. Crear coordinadora y dos técnicos, cargar plantas y órdenes de prueba.
3. Sustituir las variables en Vercel y volver a desplegar a producción.
4. Autorizar la app de Vercel en el repositorio para que cada push a `main` despliegue solo.

Las contraseñas de prueba se entregan fuera del repositorio.
