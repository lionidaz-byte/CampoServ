import type { PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ locals }) => {
	const { data: ordenes, error } = await locals.supabase
		.from('ordenes')
		.select(
			`
      *,
      plantas ( id, nombre, cliente, direccion ),
      perfiles:tecnico_id ( id, nombre, email )
    `
		)
		.order('created_at', { ascending: false });

	if (error) {
		return { ordenes: [], error: error.message };
	}

	return { ordenes: ordenes ?? [], error: null };
};
