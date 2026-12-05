export type Rol = 'coordinador' | 'tecnico';

export type EstadoOrden = 'ASIGNADA' | 'EN_SITIO' | 'COMPLETADA' | 'CANCELADA';

export interface Perfil {
	id: string;
	nombre: string;
	email: string;
	rol: Rol;
}

export interface Planta {
	id: string;
	nombre: string;
	cliente: string;
	correo_contacto: string;
	direccion: string;
	latitud: number | null;
	longitud: number | null;
	created_at?: string;
}

export interface Orden {
	id: string;
	folio: string;
	planta_id: string;
	tecnico_id: string;
	descripcion: string;
	fecha_programada: string;
	estado: EstadoOrden;
	temp_max: number | null;
	temp_min: number | null;
	prob_lluvia: number | null;
	clima_disponible: boolean;
	hora_llegada: string | null;
	lat_llegada: number | null;
	lng_llegada: number | null;
	hora_cierre: string | null;
	notas: string | null;
	reporte_enviado_at: string | null;
	motivo_cancelacion: string | null;
	created_at: string;
	plantas?: Planta;
	perfiles?: Perfil;
	evidencias?: Evidencia[];
}

export interface Evidencia {
	id: string;
	orden_id: string;
	etiqueta: 'Antes' | 'Después';
	storage_path: string;
	created_at: string;
}

export const GEOCERCA_METROS = 150;

export const ESTADO_COLOR: Record<EstadoOrden, string> = {
	ASIGNADA: 'bg-sky-100 text-sky-800 ring-sky-200',
	EN_SITIO: 'bg-amber-100 text-amber-900 ring-amber-200',
	COMPLETADA: 'bg-emerald-100 text-emerald-800 ring-emerald-200',
	CANCELADA: 'bg-slate-100 text-slate-600 ring-slate-200'
};
