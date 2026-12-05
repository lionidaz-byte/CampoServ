import type { Handle } from '@sveltejs/kit/hooks';
import { createSupabaseServerClient } from '#lib/supabase/server';

export const handle: Handle = async ({ event, resolve }) => {
	event.locals.supabase = createSupabaseServerClient(event.cookies);

	event.locals.safeGetSession = async () => {
		const {
			data: { session }
		} = await event.locals.supabase.auth.getSession();
		if (!session) return { session: null, user: null, perfil: null };

		const {
			data: { user },
			error
		} = await event.locals.supabase.auth.getUser();
		if (error || !user) return { session: null, user: null, perfil: null };

		const { data: perfil } = await event.locals.supabase
			.from('perfiles')
			.select('id, nombre, email, rol')
			.eq('id', user.id)
			.maybeSingle();

		return { session, user, perfil };
	};

	return resolve(event, {
		filterSerializedResponseHeaders(name) {
			return name === 'content-range' || name === 'x-supabase-api-version';
		}
	});
};
