import { error, fail } from '@sveltejs/kit';
import { RESEND_API_KEY, RESEND_FROM } from '$app/env/private';
import { formatFecha, formatFechaHora, publicStorageUrl } from '#lib/format';
import type { Actions, PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ params, locals, url }) => {
	const { data: orden, error: err } = await locals.supabase
		.from('ordenes')
		.select(
			`
      *,
      plantas (*),
      perfiles:tecnico_id ( id, nombre, email ),
      evidencias (*)
    `
		)
		.eq('id', params.id)
		.maybeSingle();

	if (err || !orden) error(404, 'Orden no encontrada');

	return {
		orden,
		creada: url.searchParams.get('creada') === '1',
		alertaClima: url.searchParams.get('alerta') === '1'
	};
};

export const actions: Actions = {
	cancelar: async ({ request, params, locals }) => {
		const form = await request.formData();
		const motivo = String(form.get('motivo') ?? '').trim();
		if (!motivo) return fail(400, { error: 'Indica el motivo de cancelación.' });

		const { data: orden } = await locals.supabase
			.from('ordenes')
			.select('estado')
			.eq('id', params.id)
			.single();

		if (!orden || orden.estado !== 'ASIGNADA') {
			return fail(400, { error: 'Solo se pueden cancelar órdenes en estado ASIGNADA.' });
		}

		const { error: updErr } = await locals.supabase
			.from('ordenes')
			.update({ estado: 'CANCELADA', motivo_cancelacion: motivo })
			.eq('id', params.id);

		if (updErr) return fail(500, { error: updErr.message });
		return { cancelada: true };
	},

	enviar_reporte: async ({ params, locals }) => {
		const { data: orden } = await locals.supabase
			.from('ordenes')
			.select(
				`
        *,
        plantas (*),
        perfiles:tecnico_id ( id, nombre, email ),
        evidencias (*)
      `
			)
			.eq('id', params.id)
			.single();

		if (!orden || orden.estado !== 'COMPLETADA') {
			return fail(400, { error: 'Solo se envía reporte de órdenes COMPLETADAS.' });
		}

		const to = orden.plantas?.correo_contacto;
		if (!to) return fail(400, { error: 'La planta no tiene correo de contacto.' });

		if (!RESEND_API_KEY) {
			return fail(500, {
				error:
					'Falta RESEND_API_KEY en el servidor. Configúrala en Vercel / .env para enviar correos.'
			});
		}

		const fotosHtml = (orden.evidencias ?? [])
			.map(
				(e: { etiqueta: string; storage_path: string }) =>
					`<li><strong>${e.etiqueta}:</strong> <a href="${publicStorageUrl(e.storage_path)}">${publicStorageUrl(e.storage_path)}</a></li>`
			)
			.join('');

		const html = `
      <div style="font-family:Segoe UI,Arial,sans-serif;max-width:560px;margin:0 auto;color:#0f172a">
        <h1 style="color:#1b4f72">Reporte de servicio · CampoServ</h1>
        <p>Estimado contacto de <strong>${orden.plantas?.cliente}</strong>,</p>
        <p>Adjuntamos el resumen del servicio realizado en <strong>${orden.plantas?.nombre}</strong>.</p>
        <table style="width:100%;border-collapse:collapse;font-size:14px">
          <tr><td style="padding:6px 0"><strong>Folio</strong></td><td>${orden.folio}</td></tr>
          <tr><td style="padding:6px 0"><strong>Planta</strong></td><td>${orden.plantas?.nombre}</td></tr>
          <tr><td style="padding:6px 0"><strong>Técnico</strong></td><td>${orden.perfiles?.nombre}</td></tr>
          <tr><td style="padding:6px 0"><strong>Fecha programada</strong></td><td>${formatFecha(orden.fecha_programada)}</td></tr>
          <tr><td style="padding:6px 0"><strong>Hora de llegada</strong></td><td>${formatFechaHora(orden.hora_llegada)}</td></tr>
          <tr><td style="padding:6px 0"><strong>Hora de cierre</strong></td><td>${formatFechaHora(orden.hora_cierre)}</td></tr>
        </table>
        <p><strong>Notas del técnico:</strong><br/>${(orden.notas ?? '—').replace(/\n/g, '<br/>')}</p>
        <p><strong>Evidencias:</strong></p>
        <ul>${fotosHtml || '<li>Sin fotos</li>'}</ul>
        <p style="color:#64748b;font-size:12px">Servicios Industriales del Norte (SINSA) · CampoServ</p>
      </div>
    `;

		const res = await fetch('https://api.resend.com/emails', {
			method: 'POST',
			headers: {
				Authorization: `Bearer ${RESEND_API_KEY}`,
				'Content-Type': 'application/json'
			},
			body: JSON.stringify({
				from: RESEND_FROM || 'CampoServ <onboarding@resend.dev>',
				to: [to],
				subject: `Reporte de servicio ${orden.folio} — ${orden.plantas?.nombre}`,
				html
			})
		});

		if (!res.ok) {
			const body = await res.text();
			return fail(502, { error: `No se pudo enviar el correo: ${body}` });
		}

		await locals.supabase
			.from('ordenes')
			.update({ reporte_enviado_at: new Date().toISOString() })
			.eq('id', params.id);

		return { enviado: true };
	}
};
