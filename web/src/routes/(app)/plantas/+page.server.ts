import { fail } from '@sveltejs/kit';
import { geocodeAddress } from '#lib/apis/nominatim';
import type { Actions, PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ locals }) => {
	const { data: plantas } = await locals.supabase.from('plantas').select('*').order('nombre');
	return { plantas: plantas ?? [] };
};

export const actions: Actions = {
	crear: async ({ request, locals }) => {
		const form = await request.formData();
		const nombre = String(form.get('nombre') ?? '').trim();
		const cliente = String(form.get('cliente') ?? '').trim();
		const correo_contacto = String(form.get('correo_contacto') ?? '').trim();
		const direccion = String(form.get('direccion') ?? '').trim();
		let latitud = form.get('latitud') ? Number(form.get('latitud')) : null;
		let longitud = form.get('longitud') ? Number(form.get('longitud')) : null;
		const ubicar = form.get('ubicar') === '1';

		if (!nombre || !cliente || !correo_contacto || !direccion) {
			return fail(400, { error: 'Completa todos los campos obligatorios.' });
		}

		if (ubicar || (latitud == null && longitud == null)) {
			const geo = await geocodeAddress(direccion);
			if (geo) {
				latitud = geo.lat;
				longitud = geo.lon;
			}
		}

		const { error } = await locals.supabase.from('plantas').insert({
			nombre,
			cliente,
			correo_contacto,
			direccion,
			latitud,
			longitud
		});

		if (error) return fail(500, { error: error.message });
		return { success: true, geocoded: latitud != null };
	},

	editar: async ({ request, locals }) => {
		const form = await request.formData();
		const id = String(form.get('id') ?? '');
		const nombre = String(form.get('nombre') ?? '').trim();
		const cliente = String(form.get('cliente') ?? '').trim();
		const correo_contacto = String(form.get('correo_contacto') ?? '').trim();
		const direccion = String(form.get('direccion') ?? '').trim();
		let latitud = form.get('latitud') ? Number(form.get('latitud')) : null;
		let longitud = form.get('longitud') ? Number(form.get('longitud')) : null;
		const ubicar = form.get('ubicar') === '1';

		if (!id || !nombre || !cliente || !correo_contacto || !direccion) {
			return fail(400, { error: 'Datos incompletos para editar.' });
		}

		if (ubicar) {
			const geo = await geocodeAddress(direccion);
			if (geo) {
				latitud = geo.lat;
				longitud = geo.lon;
			}
		}

		const { error } = await locals.supabase
			.from('plantas')
			.update({ nombre, cliente, correo_contacto, direccion, latitud, longitud })
			.eq('id', id);

		if (error) return fail(500, { error: error.message });
		return { success: true };
	}
};
