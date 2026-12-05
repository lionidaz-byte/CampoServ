# Setup rápido de Supabase (CampoServ)

1. Crea un proyecto gratis en https://supabase.com (sin tarjeta).
2. **SQL Editor** → pega y ejecuta `supabase/migrations/001_init.sql`.
3. **Authentication → Users → Add user** (correo + contraseña):
   - Coordinadora (panel web)
   - Técnico 1
   - Técnico 2
4. En SQL Editor:
   ```sql
   update public.perfiles
   set rol = 'coordinador', nombre = 'Laura Méndez'
   where email = 'CORREO_COORDINADORA';

   update public.perfiles
   set rol = 'tecnico', nombre = 'Miguel Torres'
   where email = 'CORREO_TECNICO_1';

   update public.perfiles
   set rol = 'tecnico', nombre = 'Ana Ruiz'
   where email = 'CORREO_TECNICO_2';
   ```
5. Ejecuta el insert de plantas de `supabase/seed.sql`.
6. Inserta al menos 8 órdenes (descomenta el bloque del seed y sustituye los UUID de técnicos).
7. **Database → Publications → supabase_realtime**: confirma que `ordenes` está habilitada.
8. Copia **Project URL** y **anon public key** a `web/.env`.
9. (Opcional correo) Crea cuenta en Resend, verifica dominio o usa `onboarding@resend.dev`, y pon `RESEND_API_KEY` en `.env` / Vercel.

## Variables en Vercel
- `PUBLIC_SUPABASE_URL`
- `PUBLIC_SUPABASE_ANON_KEY`
- `RESEND_API_KEY`
- `RESEND_FROM`
