import { defineEnvVars } from '@sveltejs/kit/env';

export const variables = defineEnvVars({
	PUBLIC_SUPABASE_URL: {
		public: true,
		description: 'URL del proyecto Supabase'
	},
	PUBLIC_SUPABASE_ANON_KEY: {
		public: true,
		description: 'Anon/public key de Supabase'
	},
	RESEND_API_KEY: {
		schema: (value) => value ?? '',
		description: 'API key de Resend para reportes por correo'
	},
	RESEND_FROM: {
		schema: (value) => value ?? 'CampoServ <onboarding@resend.dev>',
		description: 'Remitente del correo de reportes'
	}
});
