<script lang="ts">
	import MapaPlanta from '#lib/components/MapaPlanta.svelte';
	import { formatFecha, formatFechaHora, publicStorageUrl } from '#lib/format';
	import { ESTADO_COLOR, type EstadoOrden } from '#lib/types';
	import type { PageProps } from './$types';

	let { data, form }: PageProps = $props();
	const orden = $derived(data.orden);
	const estadoColor = $derived(
		ESTADO_COLOR[(orden.estado as EstadoOrden) ?? 'ASIGNADA'] ?? ESTADO_COLOR.ASIGNADA
	);
</script>

<div class="mb-5 flex flex-wrap items-start justify-between gap-3">
	<div>
		<p class="text-sm text-slate-500">Detalle de orden</p>
		<h1 class="text-2xl font-bold text-slate-900">{orden.folio}</h1>
		<span class={`mt-2 inline-flex rounded-full px-2.5 py-1 text-xs font-semibold ring-1 ${estadoColor}`}>
			{orden.estado.replace('_', ' ')}
		</span>
	</div>
	<a href="/tablero" class="btn-secondary">Volver al tablero</a>
</div>

{#if data.creada}
	<p class="mb-3 rounded-xl bg-emerald-50 px-3 py-2 text-sm text-emerald-800">
		Orden creada correctamente.
		{#if !orden.clima_disponible}
			Pronóstico no disponible.
		{/if}
	</p>
{/if}
{#if data.alertaClima && orden.clima_disponible}
	<p class="mb-3 rounded-xl bg-amber-50 px-3 py-2 text-sm text-amber-900 ring-1 ring-amber-200">
		Alerta de clima extremo: máx {orden.temp_max} °C / mín {orden.temp_min} °C.
	</p>
{/if}
{#if form?.error}
	<p class="mb-3 rounded-xl bg-rose-50 px-3 py-2 text-sm text-rose-700">{form.error}</p>
{/if}
{#if form?.enviado}
	<p class="mb-3 rounded-xl bg-emerald-50 px-3 py-2 text-sm text-emerald-800">
		Reporte enviado al cliente.
	</p>
{/if}
{#if form?.cancelada}
	<p class="mb-3 rounded-xl bg-slate-100 px-3 py-2 text-sm text-slate-700">Orden cancelada.</p>
{/if}

<div class="grid gap-5 lg:grid-cols-2">
	<section class="card-panel space-y-3 p-5">
		<h2 class="text-lg font-semibold">Datos</h2>
		<dl class="grid grid-cols-[140px_1fr] gap-y-2 text-sm">
			<dt class="text-slate-500">Planta</dt>
			<dd>{orden.plantas?.nombre}</dd>
			<dt class="text-slate-500">Cliente</dt>
			<dd>{orden.plantas?.cliente}</dd>
			<dt class="text-slate-500">Dirección</dt>
			<dd>{orden.plantas?.direccion}</dd>
			<dt class="text-slate-500">Técnico</dt>
			<dd>{orden.perfiles?.nombre}</dd>
			<dt class="text-slate-500">Fecha</dt>
			<dd>{formatFecha(orden.fecha_programada)}</dd>
			<dt class="text-slate-500">Descripción</dt>
			<dd>{orden.descripcion}</dd>
		</dl>

		<div class="rounded-xl bg-sky-50 p-3 text-sm text-sky-900 ring-1 ring-sky-100">
			<p class="font-semibold">Pronóstico</p>
			{#if orden.clima_disponible}
				<p>
					Máx {orden.temp_max} °C · Mín {orden.temp_min} °C · Lluvia {orden.prob_lluvia}%
				</p>
			{:else}
				<p>Pronóstico no disponible</p>
			{/if}
		</div>

		{#if orden.estado === 'ASIGNADA'}
			<form method="POST" action="?/cancelar" class="space-y-2 border-t border-slate-100 pt-4">
				<label class="label-field" for="motivo">Cancelar orden (HU-18)</label>
				<input id="motivo" name="motivo" required class="input-field" placeholder="Motivo" />
				<button type="submit" class="btn-danger">Cancelar orden</button>
			</form>
		{/if}
	</section>

	<section class="card-panel space-y-3 p-5">
		<h2 class="text-lg font-semibold">Ejecución en campo</h2>
		<dl class="grid grid-cols-[140px_1fr] gap-y-2 text-sm">
			<dt class="text-slate-500">Llegada</dt>
			<dd>{formatFechaHora(orden.hora_llegada)}</dd>
			<dt class="text-slate-500">Coords llegada</dt>
			<dd>
				{#if orden.lat_llegada != null}
					{orden.lat_llegada.toFixed(5)}, {orden.lng_llegada?.toFixed(5)}
				{:else}
					—
				{/if}
			</dd>
			<dt class="text-slate-500">Cierre</dt>
			<dd>{formatFechaHora(orden.hora_cierre)}</dd>
			<dt class="text-slate-500">Notas</dt>
			<dd class="whitespace-pre-wrap">{orden.notas ?? '—'}</dd>
			<dt class="text-slate-500">Reporte</dt>
			<dd>
				{#if orden.reporte_enviado_at}
					Enviado {formatFechaHora(orden.reporte_enviado_at)}
				{:else}
					No enviado
				{/if}
			</dd>
		</dl>

		{#if orden.estado === 'COMPLETADA'}
			<form method="POST" action="?/enviar_reporte">
				<button type="submit" class="btn-primary">Enviar reporte al cliente</button>
			</form>
		{/if}

		<div class="pt-2">
			<MapaPlanta
				lat={orden.plantas?.latitud ?? null}
				lng={orden.plantas?.longitud ?? null}
				nombre={orden.plantas?.nombre ?? 'Planta'}
				height="220px"
			/>
		</div>
	</section>
</div>

<section class="card-panel mt-5 p-5">
	<h2 class="mb-3 text-lg font-semibold">Evidencias</h2>
	<div class="grid gap-4 sm:grid-cols-2">
		{#each orden.evidencias ?? [] as ev}
			<figure class="overflow-hidden rounded-xl border border-slate-200">
				<img
					src={publicStorageUrl(ev.storage_path)}
					alt={`Evidencia ${ev.etiqueta}`}
					class="h-56 w-full object-cover"
				/>
				<figcaption class="px-3 py-2 text-sm font-medium text-slate-700">
					{ev.etiqueta} · {formatFechaHora(ev.created_at)}
				</figcaption>
			</figure>
		{:else}
			<p class="text-sm text-slate-500">Aún no hay fotos de evidencia.</p>
		{/each}
	</div>
</section>
