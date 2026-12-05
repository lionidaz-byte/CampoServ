<script lang="ts">
	import { page } from '$app/state';
	import type { LayoutProps } from './$types';

	let { data, children }: LayoutProps = $props();

	const links = [
		{ href: '/tablero', label: 'Tablero' },
		{ href: '/plantas', label: 'Plantas' },
		{ href: '/ordenes/nueva', label: 'Nueva orden' },
		{ href: '/dashboard', label: 'Indicadores' }
	];
</script>

<div class="min-h-screen">
	<header class="border-b border-slate-200/80 bg-white/80 backdrop-blur">
		<div class="mx-auto flex max-w-6xl flex-wrap items-center justify-between gap-3 px-4 py-3">
			<div>
				<a href="/tablero" class="text-lg font-bold text-[#1b4f72]">CampoServ</a>
				<p class="text-xs text-slate-500">Coordinación · {data.perfil.nombre}</p>
			</div>
			<nav class="flex flex-wrap items-center gap-1">
				{#each links as link}
					<a
						href={link.href}
						class="rounded-lg px-3 py-2 text-sm font-medium transition
              {page.url.pathname.startsWith(link.href)
							? 'bg-[#1b4f72] text-white'
							: 'text-slate-600 hover:bg-slate-100'}"
					>
						{link.label}
					</a>
				{/each}
				<form method="POST" action="/logout">
					<button type="submit" class="btn-secondary ml-1 py-2 text-xs">Salir</button>
				</form>
			</nav>
		</div>
	</header>
	<main class="mx-auto max-w-6xl px-4 py-6">
		{@render children()}
	</main>
</div>
