import { PUBLIC_SUPABASE_URL } from '$app/env/public';

const tz = 'America/Chihuahua';

export function formatFecha(isoDate: string | null | undefined): string {
	if (!isoDate) return '—';
	const d = isoDate.length <= 10 ? new Date(`${isoDate}T12:00:00`) : new Date(isoDate);
	return new Intl.DateTimeFormat('es-MX', {
		day: '2-digit',
		month: '2-digit',
		year: 'numeric',
		timeZone: tz
	}).format(d);
}

export function formatFechaHora(iso: string | null | undefined): string {
	if (!iso) return '—';
	return new Intl.DateTimeFormat('es-MX', {
		day: '2-digit',
		month: '2-digit',
		year: 'numeric',
		hour: '2-digit',
		minute: '2-digit',
		timeZone: tz
	}).format(new Date(iso));
}

export function publicStorageUrl(path: string): string {
	return `${PUBLIC_SUPABASE_URL}/storage/v1/object/public/evidencias/${path}`;
}
