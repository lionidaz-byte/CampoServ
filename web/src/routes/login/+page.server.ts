import { fail, redirect } from '@sveltejs/kit';
import type { Actions, PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ parent }) => {
	const { session, perfil } = await parent();
	if (session && perfil?.rol === 'coordinador') {
		redirect(303, '/tablero');
	}
	return {};
};

export const actions: Actions = {
	default: async ({ request, locals }) => {
		const form = await request.formData();
		const email = String(form.get('email') ?? '').trim();
		const password = String(form.get('password') ?? '');

		if (!email || !password) {
			return fail(400, { error: 'Ingresa correo y contraseña.', email });
		}

		const { error } = await locals.supabase.auth.signInWithPassword({ email, password });
		if (error) {
			return fail(400, { error: 'Credenciales incorrectas. Intenta de nuevo.', email });
		}

		const { perfil } = await locals.safeGetSession();
		if (!perfil) {
			await locals.supabase.auth.signOut();
			return fail(400, { error: 'No se encontró el perfil del usuario.', email });
		}
		if (perfil.rol !== 'coordinador') {
			await locals.supabase.auth.signOut();
			return fail(403, {
				error: 'Esta cuenta es de técnico. Usa la app Android de CampoServ.',
				email
			});
		}

		redirect(303, '/tablero');
	}
};
