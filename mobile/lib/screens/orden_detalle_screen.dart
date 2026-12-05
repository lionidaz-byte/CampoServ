import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

import '../config.dart';
import '../models/evidencia.dart';
import '../models/orden.dart';
import '../services/location_service.dart';
import '../services/supabase_service.dart';
import '../theme/app_theme.dart';
import '../utils/date_format.dart';
import '../utils/geo.dart';
import '../utils/maps_launcher.dart';
import '../widgets/clima_panel.dart';
import '../widgets/geofence_map.dart';
import '../widgets/large_button.dart';

class OrdenDetalleScreen extends StatefulWidget {
  const OrdenDetalleScreen({super.key, required this.ordenId});

  final String ordenId;

  @override
  State<OrdenDetalleScreen> createState() => _OrdenDetalleScreenState();
}

class _OrdenDetalleScreenState extends State<OrdenDetalleScreen> {
  final _supabase = SupabaseService();
  final _location = LocationService();
  final _notasController = TextEditingController();
  final _picker = ImagePicker();

  Orden? _orden;
  List<Evidencia> _evidencias = [];
  bool _loading = true;
  bool _busy = false;
  String? _error;

  double? _distanciaM;
  double? _techLat;
  double? _techLng;
  Timer? _posTimer;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _posTimer?.cancel();
    _notasController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final orden = await _supabase.fetchOrdenById(widget.ordenId);
      final evs = await _supabase.fetchEvidencias(widget.ordenId);
      setState(() {
        _orden = orden;
        _evidencias = evs;
        if (orden?.notas != null) {
          _notasController.text = orden!.notas!;
        }
      });
      if (orden != null && orden.esAbierta) {
        await _startLocationUpdates(orden);
      }
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _startLocationUpdates(Orden orden) async {
    _posTimer?.cancel();
    await _refreshPosition(orden);
    _posTimer = Timer.periodic(const Duration(seconds: 8), (_) {
      if (_orden != null) _refreshPosition(_orden!);
    });
  }

  Future<void> _refreshPosition(Orden orden) async {
    final planta = orden.planta;
    if (planta == null || !planta.tieneCoordenadas) return;

    final pos = await _location.getCurrentPosition();
    if (pos == null || !mounted) return;

    final d = haversineDistanceMeters(
      pos.latitude,
      pos.longitude,
      planta.latitud!,
      planta.longitud!,
    );

    setState(() {
      _techLat = pos.latitude;
      _techLng = pos.longitude;
      _distanciaM = d;
    });
  }

  bool get _dentroGeocerca =>
      _distanciaM != null && _distanciaM! <= AppConfig.geofenceRadiusM;

  int _countEtiqueta(String etiqueta) =>
      _evidencias.where((e) => e.etiqueta == etiqueta).length;

  bool get _puedeCerrar {
    if (_orden?.estado != EstadoOrden.enSitio) return false;
    if (_notasController.text.trim().isEmpty) return false;
    return _countEtiqueta('Antes') >= 1 && _countEtiqueta('Después') >= 1;
  }

  Future<void> _registrarLlegada() async {
    final orden = _orden;
    if (orden == null || !_dentroGeocerca) return;

    setState(() => _busy = true);
    try {
      final pos = await _location.getCurrentPosition();
      if (pos == null) {
        throw Exception('No se pudo obtener la ubicación.');
      }
      await _supabase.registrarLlegada(
        ordenId: orden.id,
        lat: pos.latitude,
        lng: pos.longitude,
      );
      await _load();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Llegada registrada.')),
      );
    } catch (e) {
      _showError(e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _tomarFoto(String etiqueta) async {
    final orden = _orden;
    if (orden == null || orden.estado != EstadoOrden.enSitio) return;

    final cam = await Permission.camera.request();
    if (!cam.isGranted) {
      throw Exception('Se requiere permiso de cámara.');
    }

    final xfile = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 85,
    );
    if (xfile == null) return;

    setState(() => _busy = true);
    try {
      await _supabase.subirEvidencia(
        ordenId: orden.id,
        etiqueta: etiqueta,
        imageFile: File(xfile.path),
      );
      await _load();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Evidencia "$etiqueta" guardada.')),
      );
    } catch (e) {
      _showError(e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _cerrarOrden() async {
    final orden = _orden;
    if (orden == null || !_puedeCerrar) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmar cierre'),
        content: const Text(
          '¿Completar la orden? No podrás editarla después.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    setState(() => _busy = true);
    try {
      await _supabase.cerrarOrden(
        ordenId: orden.id,
        notas: _notasController.text.trim(),
      );
      _posTimer?.cancel();
      await _load();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Orden completada.')),
      );
    } catch (e) {
      _showError(e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _showError(Object e) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(e.toString().replaceFirst('Exception: ', '')),
        backgroundColor: Colors.red.shade800,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detalle')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final orden = _orden;
    if (orden == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detalle')),
        body: Center(child: Text(_error ?? 'Orden no encontrada')),
      );
    }

    final planta = orden.planta;
    final editable = orden.esEditable;

    return Scaffold(
      appBar: AppBar(
        title: Text(orden.folio ?? 'Orden'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            planta?.nombre ?? 'Planta',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          if (planta?.direccion != null)
            Text(
              planta!.direccion!,
              style: const TextStyle(fontSize: 16),
            ),
          const SizedBox(height: 8),
          Text(
            'Fecha programada: ${formatFecha(orden.fechaProgramada)}',
          ),
          if (orden.descripcion != null) ...[
            const SizedBox(height: 12),
            Text(orden.descripcion!),
          ],
          const SizedBox(height: 16),
          ClimaPanel(orden: orden),
          if (planta != null && planta.tieneCoordenadas) ...[
            const SizedBox(height: 16),
            LargeButton(
              secondary: true,
              label: 'Cómo llegar',
              icon: Icons.map,
              onPressed: () => abrirNavegacionPlanta(
                lat: planta.latitud!,
                lng: planta.longitud!,
                nombre: planta.nombre,
              ),
            ),
            const SizedBox(height: 12),
            GeofenceMap(
              plantLat: planta.latitud!,
              plantLng: planta.longitud!,
              techLat: _techLat,
              techLng: _techLng,
            ),
          ],
          if (orden.estado == EstadoOrden.asignada) ...[
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Check-in en planta',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                        color: AppColors.steelBlue,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _distanciaM != null
                          ? 'Distancia a la planta: ${_distanciaM!.toStringAsFixed(0)} m'
                          : 'Obteniendo ubicación…',
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Debes estar a ≤ ${AppConfig.geofenceRadiusM} m para registrar llegada.',
                      style: const TextStyle(color: AppColors.muted),
                    ),
                    const SizedBox(height: 16),
                    LargeButton(
                      label: 'Registrar llegada',
                      icon: Icons.location_on,
                      loading: _busy,
                      onPressed:
                          editable && _dentroGeocerca ? _registrarLlegada : null,
                    ),
                  ],
                ),
              ),
            ),
          ],
          if (orden.estado == EstadoOrden.enSitio) ...[
            const SizedBox(height: 20),
            const Text(
              'Evidencias fotográficas',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 17,
              ),
            ),
            const SizedBox(height: 8),
            LargeButton(
              label: 'Foto ANTES (${_countEtiqueta('Antes')})',
              icon: Icons.photo_camera,
              onPressed: editable && !_busy
                  ? () => _tomarFoto('Antes')
                  : null,
            ),
            const SizedBox(height: 8),
            LargeButton(
              label: 'Foto DESPUÉS (${_countEtiqueta('Después')})',
              icon: Icons.photo_camera_outlined,
              onPressed: editable && !_busy
                  ? () => _tomarFoto('Después')
                  : null,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _notasController,
              readOnly: !editable,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Notas de cierre (obligatorio)',
                alignLabelWithHint: true,
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),
            LargeButton(
              label: 'Cerrar orden',
              icon: Icons.check_circle,
              loading: _busy,
              onPressed: editable && _puedeCerrar && !_busy ? _cerrarOrden : null,
            ),
          ],
          if (orden.estado == EstadoOrden.completada) ...[
            const SizedBox(height: 20),
            Card(
              color: AppColors.safetyYellow.withValues(alpha: 0.35),
              child: const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Orden completada — solo lectura.',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
            if (orden.horaCierre != null)
              Text('Cierre: ${formatFecha(orden.horaCierre)}'),
            if (orden.notas != null) ...[
              const SizedBox(height: 8),
              Text(orden.notas!),
            ],
          ],
        ],
      ),
    );
  }
}