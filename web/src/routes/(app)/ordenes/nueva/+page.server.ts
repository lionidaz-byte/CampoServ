import { fail, redirect } from '@sveltejs/kit';
import { alertaClimaExtremo, fetchPronostico } from '#lib/apis/openmeteo';
import { esFeriadoMexico } from '#lib/apis/nager';
import type { Actions, PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ locals, url }) => {
	const [{ data: plantas }, { data: tecnicos }] = await Promise.all([
		locals.supabase.from('plantas').select('*').order('nombre'),
		locals.supabase
			.from('perfiles')
			.select('id, nombre, email, rol')
			.eq('rol', 'tecnico')
			.order('nombre')
	]);

	const fecha = url.searchParams.get('fecha');
	let feriado: string | null = null;
	if (fecha) {
		feriado = await esFeriadoMexico(fecha);
	}

	return {
		plantas: plantas ?? [],
		tecnicos: tecnicos ?? [],
		feriado
	};
};

export const actions: Actions = {
	default: async ({ request, locals }) => {
		const form = await request.formData();
		const planta_id = String(form.get('planta_id') ?? '');
		const tecnico_id = String(form.get('tecnico_id') ?? '');
		const fecha_programada = String(form.get('fecha_programada') ?? '');
		const descripcion = String(form.get('descripcion') ?? '').trim();

		if (!planta_id || !tecnico_id || !fecha_programada || !descripcion) {
			return fail(400, { error: 'Completa planta, técnico, fecha y descripción.' });
		}

		const { data: planta } = await locals.supabase
			.from('plantas')
			.select('latitud, longitud')
			.eq('id', planta_id)
			.single();

		let clima_disponible = false;
		let temp_max: number | null = null;
		let temp_min: number | null = null;
		let prob_lluvia: number | null = null;
		let alerta: string | null = null;

		if (planta?.latitud != null && planta?.longitud != null) {
			const pron = await fetchPronostico(planta.latitud, planta.longitud, fecha_programada);
			if (pron) {
				clima_disponible = true;
				temp_max = pron.temp_max;
				temp_min = pron.temp_min;
				prob_lluvia = pron.prob_lluvia;
				alerta = alertaClimaExtremo(pron);
			}
		}

		const { data: orden, error } = await locals.supabase
			.from('ordenes')
			.insert({
				planta_id,
				tecnico_id,
				fecha_programada,
				descripcion,
				estado: 'ASIGNADA',
				clima_disponible,
				temp_max,
				temp_min,
				prob_lluvia
			})
			.select('id')
			.single();

		if (error || !orden) {
			return fail(500, {
				error: error?.message ?? 'No se pudo crear la orden.',
				alerta
			});
		}

		redirect(303, `/ordenes/${orden.id}?creada=1${alerta ? '&alerta=1' : ''}`);
	}
};
