import type { LayoutServerLoad } from './$types';

export const load: LayoutServerLoad = async ({ locals }) => {
	const { session, perfil } = await locals.safeGetSession();
	return { session, perfil };
};
