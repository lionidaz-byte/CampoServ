<script lang="ts">
	import type { PageProps } from './$types';

	let { data, form }: PageProps = $props();
	let fecha = $state('');
	let feriadoMsg = $state<string | null>(null);

	$effect(() => {
		feriadoMsg = data.feriado;
	});

	async function checarFeriado() {
		if (!fecha) {
			feriadoMsg = null;
			return;
		}
		try {
			const res = await fetch(`/api/feriado?fecha=${fecha}`);
			const json = await res.json();
			feriadoMsg = json.feriado;
		} catch {
			feriadoMsg = null;
		}
	}
</script>

<div class="mb-5">
	<h1 class="text-2xl font-bold text-slate-900">Nueva orden de servicio</h1>
	<p class="text-sm text-slate-600">
		Al guardar se consulta Open-Meteo (E2). Si falla, la orden se crea igual.
	</p>
</div>

{#if form?.error}
	<p class="mb-3 rounded-xl bg-rose-50 px-3 py-2 text-sm text-rose-700">{form.error}</p>
{/if}

<form method="POST" class="card-panel max-w-2xl space-y-4 p-5">
	<div>
		<label class="label-field" for="planta_id">Planta</label>
		<select id="planta_id" name="planta_id" required class="input-field">
			<option value="">Selecciona una planta</option>
			{#each data.plantas as p}
				<option value={p.id}>{p.nombre} — {p.cliente}</option>
			{/each}
		</select>
	</div>

	<div>
		<label class="label-field" for="tecnico_id">Técnico asignado</label>
		<select id="tecnico_id" name="tecnico_id" required class="input-field">
			<option value="">Selecciona un técnico</option>
			{#each data.tecnicos as t}
				<option value={t.id}>{t.nombre} ({t.email})</option>
			{/each}
		</select>
	</div>

	<div>
		<label class="label-field" for="fecha_programada">Fecha programada</label>
		<input
			id="fecha_programada"
			name="fecha_programada"
			type="date"
			required
			class="input-field"
			bind:value={fecha}
			onchange={checarFeriado}
		/>
		{#if feriadoMsg}
			<p class="mt-2 rounded-xl bg-amber-50 px-3 py-2 text-sm text-amber-900 ring-1 ring-amber-200">
				Aviso: {fecha} es feriado en México ({feriadoMsg}).
			</p>
		{/if}
	</div>

	<div>
		<label class="label-field" for="descripcion">Descripción del trabajo</label>
		<textarea id="descripcion" name="descripcion" required rows="4" class="input-field"></textarea>
	</div>

	<button type="submit" class="btn-primary">Crear orden (ASIGNADA)</button>
</form>
