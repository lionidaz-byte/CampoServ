export interface GeocodeResult {
	lat: number;
	lon: number;
	display_name: string;
}

/** E1 — Nominatim OSM. Máx 1 req/s. Guarda coords en DB. */
export async function geocodeAddress(address: string): Promise<GeocodeResult | null> {
	const q = encodeURIComponent(`${address}, Chihuahua, Mexico`);
	const url = `https://nominatim.openstreetmap.org/search?q=${q}&format=json&limit=1`;

	const controller = new AbortController();
	const timer = setTimeout(() => controller.abort(), 5000);

	try {
		const res = await fetch(url, {
			signal: controller.signal,
			headers: {
				Accept: 'application/json',
				'User-Agent': 'CampoServ/1.0 (SINSA; proyecto-uach; contact@sinsa.local)'
			}
		});
		if (!res.ok) return null;
		const data = (await res.json()) as Array<{ lat: string; lon: string; display_name: string }>;
		if (!data?.length) return null;
		return {
			lat: parseFloat(data[0].lat),
			lon: parseFloat(data[0].lon),
			display_name: data[0].display_name
		};
	} catch {
		return null;
	} finally {
		clearTimeout(timer);
	}
}
