import { json } from '@sveltejs/kit';
import { esFeriadoMexico } from '#lib/apis/nager';
import type { RequestHandler } from './$types';

export const GET: RequestHandler = async ({ url, locals }) => {
	const { session, perfil } = await locals.safeGetSession();
	if (!session || perfil?.rol !== 'coordinador') {
		return json({ error: 'No autorizado' }, { status: 401 });
	}

	const fecha = url.searchParams.get('fecha');
	if (!fecha) return json({ feriado: null });
	const feriado = await esFeriadoMexico(fecha);
	return json({ feriado });
};
