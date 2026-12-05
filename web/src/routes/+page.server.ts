import { redirect } from '@sveltejs/kit';
import type { PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ parent }) => {
	const { session, perfil } = await parent();
	if (session && perfil?.rol === 'coordinador') {
		redirect(303, '/tablero');
	}
	redirect(303, '/login');
};
