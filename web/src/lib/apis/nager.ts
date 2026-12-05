/** E4 — Nager.Date (opcional HU-17). Feriados México. */
export async function esFeriadoMexico(fecha: string): Promise<string | null> {
	const year = fecha.slice(0, 4);
	const controller = new AbortController();
	const timer = setTimeout(() => controller.abort(), 5000);

	try {
		const res = await fetch(`https://date.nager.at/api/v3/PublicHolidays/${year}/MX`, {
			signal: controller.signal
		});
		if (!res.ok) return null;
		const holidays = (await res.json()) as Array<{ date: string; localName: string }>;
		const hit = holidays.find((h) => h.date === fecha);
		return hit ? hit.localName : null;
	} catch {
		return null;
	} finally {
		clearTimeout(timer);
	}
}
