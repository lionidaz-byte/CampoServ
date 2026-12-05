import { redirect } from '@sveltejs/kit';
import type { LayoutServerLoad } from './$types';

export const load: LayoutServerLoad = async ({ parent }) => {
	const { session, perfil } = await parent();
	if (!session || !perfil) redirect(303, '/login');
	if (perfil.rol !== 'coordinador') {
		redirect(303, '/login');
	}
	return { perfil };
};
