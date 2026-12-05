export interface Pronostico {
	temp_max: number;
	temp_min: number;
	prob_lluvia: number;
}

/** E2 — Open-Meteo. Sin llave. Timeout 5s; no bloquea la orden. */
export async function fetchPronostico(
	lat: number,
	lon: number,
	fecha: string
): Promise<Pronostico | null> {
	const url =
		`https://api.open-meteo.com/v1/forecast` +
		`?latitude=${lat}&longitude=${lon}` +
		`&daily=temperature_2m_max,temperature_2m_min,precipitation_probability_max` +
		`&timezone=America%2FChihuahua` +
		`&start_date=${fecha}&end_date=${fecha}`;

	const controller = new AbortController();
	const timer = setTimeout(() => controller.abort(), 5000);

	try {
		const res = await fetch(url, { signal: controller.signal });
		if (!res.ok) return null;
		const data = await res.json();
		const daily = data?.daily;
		if (!daily?.time?.length) return null;
		return {
			temp_max: daily.temperature_2m_max[0],
			temp_min: daily.temperature_2m_min[0],
			prob_lluvia: daily.precipitation_probability_max?.[0] ?? 0
		};
	} catch {
		return null;
	} finally {
		clearTimeout(timer);
	}
}

export function alertaClimaExtremo(p: Pronostico | null): string | null {
	if (!p) return null;
	if (p.temp_max > 38) return `Alerta: temperatura máxima prevista ${p.temp_max} °C (> 38 °C).`;
	if (p.temp_min < 0) return `Alerta: temperatura mínima prevista ${p.temp_min} °C (< 0 °C).`;
	return null;
}
