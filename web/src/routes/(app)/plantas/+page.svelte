<script lang="ts">
	import MapaPlanta from '#lib/components/MapaPlanta.svelte';
	import type { Planta } from '#lib/types';
	import type { PageProps } from './$types';

	let { data, form }: PageProps = $props();

	let editando = $state<Planta | null>(null);
	let previewLat = $state<number | null>(null);
	let previewLng = $state<number | null>(null);
	let previewNombre = $state('Nueva planta');

	function empezarEdicion(p: Planta) {
		editando = p;
		previewLat = p.latitud;
		previewLng = p.longitud;
		previewNombre = p.nombre;
	}

	function cancelarEdicion() {
		editando = null;
		previewLat = null;
		previewLng = null;
		previewNombre = 'Nueva planta';
	}
</script>

<div class="mb-5">
	<h1 class="text-2xl font-bold text-slate-900">Plantas</h1>
	<p class="text-sm text-slate-600">
		Geocodificación con Nominatim (E1) y geocerca de 150 m en mapa OSM (E3).
	</p>
</div>

{#if form?.error}
	<p class="mb-3 rounded-xl bg-rose-50 px-3 py-2 text-sm text-rose-700">{form.error}</p>
{/if}
{#if form?.success}
	<p class="mb-3 rounded-xl bg-emerald-50 px-3 py-2 text-sm text-emerald-800">
		Planta guardada{#if form.geocoded === false} (sin coordenadas automáticas; captura lat/lng
			manual){/if}.
	</p>
{/if}

<div class="grid gap-6 lg:grid-cols-2">
	<section class="card-panel p-5">
		<h2 class="mb-4 text-lg font-semibold">
			{editando ? 'Editar planta' : 'Registrar planta'}
		</h2>
		<form method="POST" action={editando ? '?/editar' : '?/crear'} class="space-y-3">
			{#if editando}
				<input type="hidden" name="id" value={editando.id} />
			{/if}
			<div>
				<label class="label-field" for="nombre">Nombre</label>
				<input
					id="nombre"
					name="nombre"
					required
					class="input-field"
					value={editando?.nombre ?? ''}
					oninput={(e) => (previewNombre = e.currentTarget.value || 'Planta')}
				/>
			</div>
			<div>
				<label class="label-field" for="cliente">Cliente</label>
				<input
					id="cliente"
					name="cliente"
					required
					class="input-field"
					value={editando?.cliente ?? ''}
				/>
			</div>
			<div>
				<label class="label-field" for="correo_contacto">Correo del contacto</label>
				<input
					id="correo_contacto"
					name="correo_contacto"
					type="email"
					required
					class="input-field"
					value={editando?.correo_contacto ?? ''}
				/>
			</div>
			<div>
				<label class="label-field" for="direccion">Dirección</label>
				<textarea
					id="direccion"
					name="direccion"
					required
					rows="2"
					class="input-field"
					placeholder="Calle, colonia, Chihuahua, Chih.">{editando?.direccion ?? ''}</textarea
				>
			</div>
			<div class="grid grid-cols-2 gap-3">
				<div>
					<label class="label-field" for="latitud">Latitud</label>
					<input
						id="latitud"
						name="latitud"
						type="number"
						step="any"
						class="input-field"
						value={editando?.latitud ?? previewLat ?? ''}
						oninput={(e) => {
							const v = e.currentTarget.value;
							previewLat = v === '' ? null : Number(v);
						}}
					/>
				</div>
				<div>
					<label class="label-field" for="longitud">Longitud</label>
					<input
						id="longitud"
						name="longitud"
						type="number"
						step="any"
						class="input-field"
						value={editando?.longitud ?? previewLng ?? ''}
						oninput={(e) => {
							const v = e.currentTarget.value;
							previewLng = v === '' ? null : Number(v);
						}}
					/>
				</div>
			</div>
			<p class="text-xs text-slate-500">
				Usa «Ubicar» para geocodificar con Nominatim. Si no encuentra la dirección, captura lat/lng a
				mano.
			</p>
			<div class="flex flex-wrap gap-2">
				<button type="submit" name="ubicar" value="1" class="btn-primary">
					{editando ? 'Ubicar y guardar' : 'Ubicar y registrar'}
				</button>
				<button type="submit" class="btn-secondary">Guardar sin ubicar</button>
				{#if editando}
					<button type="button" class="btn-secondary" onclick={cancelarEdicion}>Cancelar</button>
				{/if}
			</div>
		</form>

		<div class="mt-5">
			<MapaPlanta lat={previewLat} lng={previewLng} nombre={previewNombre} />
		</div>
	</section>

	<section class="space-y-3">
		{#each data.plantas as planta}
			<article class="card-panel p-4">
				<div class="flex items-start justify-between gap-3">
					<div>
						<h3 class="font-semibold text-slate-900">{planta.nombre}</h3>
						<p class="text-sm text-slate-600">{planta.cliente}</p>
						<p class="mt-1 text-xs text-slate-500">{planta.direccion}</p>
						<p class="mt-1 text-xs text-slate-500">{planta.correo_contacto}</p>
						{#if planta.latitud != null && planta.longitud != null}
							<p class="mt-1 text-xs text-emerald-700">
								{planta.latitud.toFixed(5)}, {planta.longitud.toFixed(5)}
							</p>
						{:else}
							<p class="mt-1 text-xs text-amber-700">Sin coordenadas</p>
						{/if}
					</div>
					<button
						type="button"
						class="btn-secondary py-1.5 text-xs"
						onclick={() => empezarEdicion(planta)}
					>
						Editar
					</button>
				</div>
				{#if planta.latitud != null && planta.longitud != null}
					<div class="mt-3">
						<MapaPlanta
							lat={planta.latitud}
							lng={planta.longitud}
							nombre={planta.nombre}
							height="180px"
						/>
					</div>
				{/if}
			</article>
		{:else}
			<p class="card-panel p-6 text-center text-slate-500">Aún no hay plantas registradas.</p>
		{/each}
	</section>
</div>
