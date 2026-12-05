-- Datos semilla CampoServ (ejecutar DESPUÉS de crear usuarios en Auth)
-- 1) Crea en Supabase Auth:
--    laura@sinsa.mx (coordinadora)
--    miguel@sinsa.mx (técnico)
--    ana@sinsa.mx (técnica)
-- 2) Actualiza roles:
-- update public.perfiles set rol = 'coordinador', nombre = 'Laura Méndez' where email = 'laura@sinsa.mx';
-- update public.perfiles set rol = 'tecnico', nombre = 'Miguel Torres' where email = 'miguel@sinsa.mx';
-- update public.perfiles set rol = 'tecnico', nombre = 'Ana Ruiz' where email = 'ana@sinsa.mx';
-- 3) Luego ejecuta este seed (ajusta los UUIDs de técnicos abajo).

-- Plantas reales / representativas de Chihuahua
insert into public.plantas (id, nombre, cliente, correo_contacto, direccion, latitud, longitud)
values
  ('a1000001-0000-4000-8000-000000000001', 'Planta Ensamble Oriente', 'Foxconn Chihuahua', 'contacto@foxconn-demo.mx', 'Av. Homero 4501, Complejo Industrial Chihuahua', 28.6615, -106.0390),
  ('a1000001-0000-4000-8000-000000000002', 'Centro de Compresores Sur', 'Honeywell México', 'mantenimiento@honeywell-demo.mx', 'Blvd. Orienté Sur 2200, Parque Industrial Sur', 28.6050, -106.0880),
  ('a1000001-0000-4000-8000-000000000003', 'Subestación Saucito', 'Leoni Wiring Systems', 'plantas@leoni-demo.mx', 'Calle Saucito 180, Chihuahua, Chih.', 28.6720, -106.1205),
  ('a1000001-0000-4000-8000-000000000004', 'Nave HVAC Aeropuerto', 'ZF Group Chihuahua', 'servicio@zf-demo.mx', 'Carretera Aeropuerto Km 8.5, Chihuahua', 28.7055, -105.9680),
  ('a1000001-0000-4000-8000-000000000005', 'Planta Demo Revisión', 'SINSA Demo', 'miguel@sinsa.mx', 'Av. Universidad 3301, Chihuahua, Chih.', 28.6520, -106.0850)
on conflict (id) do nothing;

-- NOTA: reemplaza TECNICO_MIGUEL_UUID y TECNICO_ANA_UUID por los id reales de perfiles
-- Ejemplo de órdenes (descomenta y sustituye UUIDs):
/*
insert into public.ordenes (folio, planta_id, tecnico_id, descripcion, fecha_programada, estado, temp_max, temp_min, prob_lluvia, clima_disponible)
values
  ('CS-20261203-0001', 'a1000001-0000-4000-8000-000000000001', 'TECNICO_MIGUEL_UUID', 'Mantenimiento preventivo a chillers de sala limpia', current_date + 1, 'ASIGNADA', 32, 12, 10, true),
  ('CS-20261203-0002', 'a1000001-0000-4000-8000-000000000002', 'TECNICO_ANA_UUID', 'Revisión de compresor de tornillo #3', current_date, 'ASIGNADA', 30, 10, 5, true),
  ('CS-20261203-0003', 'a1000001-0000-4000-8000-000000000003', 'TECNICO_MIGUEL_UUID', 'Inspección visual de subestación y termografía', current_date - 1, 'EN_SITIO', 28, 8, 0, true),
  ('CS-20261203-0004', 'a1000001-0000-4000-8000-000000000004', 'TECNICO_ANA_UUID', 'Cambio de filtros HVAC nave A', current_date - 2, 'COMPLETADA', 29, 9, 15, true),
  ('CS-20261203-0005', 'a1000001-0000-4000-8000-000000000005', 'TECNICO_MIGUEL_UUID', 'Orden de prueba para demo de geocerca', current_date, 'ASIGNADA', 31, 11, 20, true),
  ('CS-20261202-0006', 'a1000001-0000-4000-8000-000000000001', 'TECNICO_ANA_UUID', 'Ajuste de setpoints de clima industrial', current_date - 5, 'COMPLETADA', 27, 7, 0, true),
  ('CS-20261202-0007', 'a1000001-0000-4000-8000-000000000002', 'TECNICO_MIGUEL_UUID', 'Diagnóstico de vibración en motor auxiliar', current_date + 2, 'ASIGNADA', 34, 14, 40, true),
  ('CS-20261201-0008', 'a1000001-0000-4000-8000-000000000003', 'TECNICO_ANA_UUID', 'Limpieza de tableros y apriete de bornes', current_date - 3, 'COMPLETADA', 26, 6, 5, true);
*/
