# Bitácora de desarrollo con IA — CampoServ

## Herramientas
- Cursor (agente Auto / Composer) para scaffolding, schema Supabase, panel web SvelteKit y app Flutter.
- Documento de requerimientos PDF como única fuente de verdad funcional.

## Decisiones clave
1. **Monorepo** `/web` + `/mobile` + `/supabase` para un solo historial y README.
2. **Stack de referencia respetado**: SvelteKit + Tailwind + Supabase + Flutter; adapter Vercel.
3. **Seguridad en RLS**: técnico solo ve/actualiza sus órdenes; coordinador gestiona plantas y órdenes.
4. **APIs externas** Nominatim, Open-Meteo y mosaicos OSM; Nager.Date como extra (HU-17).
5. **Correo** vía Resend desde el servidor (ruta de acción SvelteKit), nunca desde el cliente.
6. **Priorización**: MVP HU-01…HU-11 + extras de bajo costo (HU-15, HU-17, HU-18, HU-19).

## Errores difíciles y resolución
- CLI `sv create` interactivo: se usaron flags `--add` / `--install` no interactivos.
- `create-svelte` deprecado → migrado a `npx sv create`.
- Flutter no instalado en la máquina de desarrollo: se generó el código de `/mobile` para compilar después con `flutter create` / `flutter build apk`.
- Env privados en build: Resend se lee con `$env/dynamic/private` para no romper el build sin secretos.

## Prompts / enfoques útiles
- “Implementar historias obligatorias del PDF priorizando flujo punta a punta en producción.”
- “Schema SQL con RLS equivalente a las reglas de la sección 8.”
- “Panel web usable en español MX con mapa Leaflet y tablero Realtime.”
