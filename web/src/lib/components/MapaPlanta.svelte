<script lang="ts">
	import { onDestroy, onMount } from 'svelte';
	import { GEOCERCA_METROS } from '#lib/types';

	interface Props {
		lat: number | null;
		lng: number | null;
		nombre?: string;
		height?: string;
	}

	let { lat, lng, nombre = 'Planta', height = '280px' }: Props = $props();

	let mapEl: HTMLDivElement | undefined = $state();
	let map: import('leaflet').Map | null = null;
	let marker: import('leaflet').Marker | null = null;
	let circle: import('leaflet').Circle | null = null;

	async function ensureMap() {
		if (!mapEl || lat == null || lng == null) return;
		const L = await import('leaflet');

		if (!map) {
			map = L.map(mapEl).setView([lat, lng], 16);
			L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
				attribution: '© OpenStreetMap'
			}).addTo(map);
		} else {
			map.setView([lat, lng], 16);
		}

		if (marker) marker.remove();
		if (circle) circle.remove();

		marker = L.marker([lat, lng]).addTo(map).bindPopup(nombre);
		circle = L.circle([lat, lng], {
			radius: GEOCERCA_METROS,
			color: '#d97706',
			fillColor: '#fbbf24',
			fillOpacity: 0.2,
			weight: 2
		}).addTo(map);

		setTimeout(() => map?.invalidateSize(), 50);
	}

	onMount(() => {
		ensureMap();
	});

	$effect(() => {
		lat;
		lng;
		nombre;
		ensureMap();
	});

	onDestroy(() => {
		map?.remove();
		map = null;
	});
</script>

{#if lat != null && lng != null}
	<div class="overflow-hidden rounded-xl border border-slate-200" style="height: {height}">
		<div bind:this={mapEl} class="h-full w-full"></div>
	</div>
	<p class="mt-1 text-xs text-slate-500">Geocerca: {GEOCERCA_METROS} m · © OpenStreetMap</p>
{:else}
	<div
		class="flex items-center justify-center rounded-xl border border-dashed border-slate-300 bg-slate-50 text-sm text-slate-500"
		style="height: {height}"
	>
		Sin coordenadas para mostrar el mapa
	</div>
{/if}
