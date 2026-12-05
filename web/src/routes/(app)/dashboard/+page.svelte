<script lang="ts">
	import type { PageProps } from './$types';

	let { data }: PageProps = $props();

	const max = $derived(Math.max(...Object.values(data.porEstado), 1));
</script>

<div class="mb-5">
	<h1 class="text-2xl font-bold text-slate-900">Indicadores</h1>
	<p class="text-sm text-slate-600">Dashboard con datos reales (HU-15).</p>
</div>

<div class="grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
	<div class="card-panel p-4">
		<p class="text-xs tracking-wide text-slate-500 uppercase">Completadas</p>
		<p class="mt-1 text-3xl font-bold text-emerald-700">{data.completadas}</p>
	</div>
	<div class="card-panel p-4">
		<p class="text-xs tracking-wide text-slate-500 uppercase">Abiertas</p>
		<p class="mt-1 text-3xl font-bold text-sky-700">{data.abiertas}</p>
	</div>
	<div class="card-panel p-4">
		<p class="text-xs tracking-wide text-slate-500 uppercase">Canceladas</p>
		<p class="mt-1 text-3xl font-bold text-slate-600">{data.canceladas}</p>
	</div>
	<div class="card-panel p-4">
		<p class="text-xs tracking-wide text-slate-500 uppercase">Tiempo promedio en sitio</p>
		<p class="mt-1 text-3xl font-bold text-amber-700">
			{data.promedioMin != null ? `${data.promedioMin} min` : '—'}
		</p>
	</div>
</div>

<section class="card-panel mt-5 p-5">
	<h2 class="mb-4 text-lg font-semibold">Órdenes por estado</h2>
	<div class="space-y-3">
		{#each Object.entries(data.porEstado) as [estado, n]}
			<div>
				<div class="mb-1 flex justify-between text-sm">
					<span>{estado.replace('_', ' ')}</span>
					<span class="font-medium">{n}</span>
				</div>
				<div class="h-3 overflow-hidden rounded-full bg-slate-100">
					<div
						class="h-full rounded-full bg-[#1b4f72] transition-all"
						style="width: {(n / max) * 100}%"
					></div>
				</div>
			</div>
		{/each}
	</div>
	<p class="mt-4 text-xs text-slate-500">Total de órdenes: {data.total}</p>
</section>
