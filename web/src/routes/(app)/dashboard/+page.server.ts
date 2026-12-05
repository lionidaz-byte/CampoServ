import type { PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ locals }) => {
	const { data: ordenes } = await locals.supabase
		.from('ordenes')
		.select('id, estado, hora_llegada, hora_cierre, created_at');

	const rows = ordenes ?? [];
	const completadas = rows.filter((o) => o.estado === 'COMPLETADA').length;
	const abiertas = rows.filter((o) => o.estado === 'ASIGNADA' || o.estado === 'EN_SITIO').length;
	const canceladas = rows.filter((o) => o.estado === 'CANCELADA').length;

	const tiempos = rows
		.filter((o) => o.hora_llegada && o.hora_cierre)
		.map((o) => {
			const ms = new Date(o.hora_cierre!).getTime() - new Date(o.hora_llegada!).getTime();
			return ms / 60000;
		})
		.filter((m) => m >= 0);

	const promedioMin =
		tiempos.length > 0 ? Math.round(tiempos.reduce((a, b) => a + b, 0) / tiempos.length) : null;

	const porEstado = {
		ASIGNADA: rows.filter((o) => o.estado === 'ASIGNADA').length,
		EN_SITIO: rows.filter((o) => o.estado === 'EN_SITIO').length,
		COMPLETADA: completadas,
		CANCELADA: canceladas
	};

	return { completadas, abiertas, canceladas, promedioMin, porEstado, total: rows.length };
};
