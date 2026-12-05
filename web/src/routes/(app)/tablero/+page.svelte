<script lang="ts">
	import { onDestroy, onMount } from 'svelte';
	import { createClient } from '#lib/supabase/client';
	import { formatFecha } from '#lib/format';
	import { ESTADO_COLOR, type Orden } from '#lib/types';
	import type { PageProps } from './$types';

	let { data }: PageProps = $props();
	let ordenes = $state<Orden[]>([]);
	let flash = $state<string | null>(null);
	let channel: ReturnType<ReturnType<typeof createClient>['channel']> | null = null;
	let supabase: ReturnType<typeof createClient> | null = null;

	$effect(() => {
		ordenes = (data.ordenes as Orden[]) ?? [];
	});

	onMount(() => {
		supabase = createClient();
		channel = supabase
			.channel('tablero-ordenes')
			.on(
				'postgres_changes',
				{ event: '*', schema: 'public', table: 'ordenes' },
				async () => {
					if (!supabase) return;
					const { data: rows } = await supabase
						.from('ordenes')
						.select(
							`
              *,
              plantas ( id, nombre, cliente, direccion ),
              perfiles:tecnico_id ( id, nombre, email )
            `
						)
						.order('created_at', { ascending: false });
					if (rows) {
						ordenes = rows as Orden[];
						flash = 'Tablero actualizado en tiempo real';
						setTimeout(() => (flash = null), 2500);
					}
				}
			)
			.subscribe();
	});

	onDestroy(() => {
		if (channel && supabase) supabase.removeChannel(channel);
	});
</script>

<div class="mb-5 flex flex-wrap items-end justify-between gap-3">
	<div>
		<h1 class="text-2xl font-bold text-slate-900">Tablero de órdenes</h1>
		<p class="text-sm text-slate-600">Actualización en tiempo real sin recargar (HU-11).</p>
	</div>
	<a href="/ordenes/nueva" class="btn-primary">Nueva orden</a>
</div>

{#if flash}
	<p class="mb-3 rounded-xl bg-emerald-50 px-3 py-2 text-sm text-emerald-800 ring-1 ring-emerald-200">
		{flash}
	</p>
{/if}

{#if data.error}
	<p class="mb-3 rounded-xl bg-rose-50 px-3 py-2 text-sm text-rose-700">{data.error}</p>
{/if}

<div class="card-panel overflow-x-auto">
	<table class="min-w-full text-left text-sm">
		<thead
			class="border-b border-slate-200 bg-slate-50/80 text-xs tracking-wide text-slate-500 uppercase"
		>
			<tr>
				<th class="px-4 py-3">Folio</th>
				<th class="px-4 py-3">Planta</th>
				<th class="px-4 py-3">Técnico</th>
				<th class="px-4 py-3">Fecha</th>
				<th class="px-4 py-3">Estado</th>
			</tr>
		</thead>
		<tbody>
			{#each ordenes as orden}
				<tr class="border-b border-slate-100 transition hover:bg-slate-50/80">
					<td class="px-4 py-3">
						<a class="font-semibold text-[#1b4f72] hover:underline" href={`/ordenes/${orden.id}`}>
							{orden.folio}
						</a>
					</td>
					<td class="px-4 py-3">{orden.plantas?.nombre ?? '—'}</td>
					<td class="px-4 py-3">{orden.perfiles?.nombre ?? '—'}</td>
					<td class="px-4 py-3 whitespace-nowrap">{formatFecha(orden.fecha_programada)}</td>
					<td class="px-4 py-3">
						<span
							class={`inline-flex rounded-full px-2.5 py-1 text-xs font-semibold ring-1 ${ESTADO_COLOR[orden.estado]}`}
						>
							{orden.estado.replace('_', ' ')}
						</span>
					</td>
				</tr>
			{:else}
				<tr>
					<td colspan="5" class="px-4 py-10 text-center text-slate-500">
						No hay órdenes todavía. Crea la primera.
					</td>
				</tr>
			{/each}
		</tbody>
	</table>
</div>
