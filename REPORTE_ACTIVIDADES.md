# Reporte de actividades — publicación de CampoServ

Fecha: 4 de diciembre de 2026  
Proyecto: CampoServ (panel web SvelteKit, app Flutter y esquema Supabase)  
Cuenta de GitHub y Vercel: `lionidaz-byte`

## Resultado

| Destino | Estado | Dirección |
|---------|--------|-----------|
| GitHub | Publicado en `main` | https://github.com/lionidaz-byte/CampoServ |
| Vercel | Producción en línea (panel de acceso) | https://camposerv-three.vercel.app |
| Supabase | Conectado. Usuarios, plantas, órdenes y bucket `evidencias` | https://htniayghbrkxomshkdza.supabase.co |
| Deploy automático GitHub → Vercel | Pendiente: la app de Vercel no tiene acceso al repositorio | — |

El sitio responde: `/` redirige a `/login` y la página de inicio de sesión carga (HTTP 200) usando el proyecto real de Supabase. La clave publishable quedó en Vercel y en `web/.env`; ese archivo no se sube a GitHub. Las cuentas de prueba inician sesión, y el bucket `evidencias` acepta fotos.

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
   - Variables en Production, Preview y Development: `PUBLIC_SUPABASE_URL` apunta a `https://htniayghbrkxomshkdza.supabase.co` y `PUBLIC_SUPABASE_ANON_KEY` usa la clave publishable del proyecto. `RESEND_FROM` está definido. `RESEND_API_KEY` no se configuró.

4. **Comprobación del sitio.** `https://camposerv-three.vercel.app` devuelve 303 hacia `/login`. El HTML de login muestra “CampoServ” y el formulario de correo y contraseña.

5. **Ajuste de `.gitignore`.** Se ignoran `.vercel/`, `.env.local` y `supabase/.temp/` para no versionar metadatos ni tokens locales del CLI.

6. **Conexión a Supabase (5 de diciembre de 2026).** Se configuró la URL y la clave publishable en Vercel y en `web/.env`, y se volvió a desplegar producción. Tras ejecutar el SQL, las tres cuentas inician sesión. Laura ve 5 plantas y 8 órdenes; Miguel y Ana ven solo las suyas (4 cada uno).

## Lo que no se pudo cerrar

- **Deploy automático (HU-01).** `vercel git connect` falló: la instalación de GitHub de Vercel no tiene acceso a `lionidaz-byte/CampoServ`. Este despliegue se hizo con el CLI. Un push a `main` todavía no redespliega solo.

## Acceso de prueba

Las contraseñas se entregan fuera del repositorio. Cuentas: `laura@sinsa.mx` (coordinadora), `miguel@sinsa.mx` y `ana@sinsa.mx` (técnicos). Panel: https://camposerv-three.vercel.app/login
