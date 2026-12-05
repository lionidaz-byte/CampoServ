<script lang="ts">
	import type { PageProps } from './$types';

	let { form }: PageProps = $props();
</script>

<main class="mx-auto flex min-h-screen max-w-md flex-col justify-center px-4 py-10">
	<div class="card-panel p-8">
		<p class="text-sm font-semibold tracking-wide text-amber-700 uppercase">SINSA · Chihuahua</p>
		<h1 class="mt-1 text-3xl font-bold tracking-tight text-[#1b4f72]">CampoServ</h1>
		<p class="mt-2 text-sm text-slate-600">
			Panel de coordinación de servicio técnico en campo.
		</p>

		<form method="POST" class="mt-8 space-y-4">
			<div>
				<label class="label-field" for="email">Correo</label>
				<input
					id="email"
					name="email"
					type="email"
					required
					autocomplete="username"
					value={form?.email ?? ''}
					class="input-field"
					placeholder="laura@sinsa.mx"
				/>
			</div>
			<div>
				<label class="label-field" for="password">Contraseña</label>
				<input
					id="password"
					name="password"
					type="password"
					required
					autocomplete="current-password"
					class="input-field"
				/>
			</div>

			{#if form?.error}
				<p class="rounded-xl bg-rose-50 px-3 py-2 text-sm text-rose-700 ring-1 ring-rose-200">
					{form.error}
				</p>
			{/if}

			<button type="submit" class="btn-primary w-full">Iniciar sesión</button>
		</form>
	</div>
</main>
