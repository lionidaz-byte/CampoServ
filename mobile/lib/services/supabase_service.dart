import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config.dart';
import '../models/evidencia.dart';
import '../models/orden.dart';
import '../models/perfil.dart';

class SupabaseService {
  SupabaseClient get client => Supabase.instance.client;

  User? get currentUser => client.auth.currentUser;

  Stream<AuthState> get authStateChanges => client.auth.onAuthStateChange;

  Future<void> signIn(String email, String password) async {
    await client.auth.signInWithPassword(email: email, password: password);
  }

  Future<void> signOut() async {
    await client.auth.signOut();
  }

  Future<Perfil?> fetchPerfil(String userId) async {
    final data = await client
        .from('perfiles')
        .select()
        .eq('id', userId)
        .maybeSingle();
    if (data == null) return null;
    return Perfil.fromJson(Map<String, dynamic>.from(data));
  }

  Future<List<Orden>> fetchOrdenesAbiertas(String tecnicoId) async {
    final rows = await client
        .from('ordenes')
        .select('*, plantas(*)')
        .eq('tecnico_id', tecnicoId)
        .or('estado.eq.ASIGNADA,estado.eq.EN_SITIO')
        .order('fecha_programada', ascending: true);

    return (rows as List)
        .map((e) => Orden.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<Orden?> fetchOrdenById(String ordenId) async {
    final data = await client
        .from('ordenes')
        .select('*, plantas(*)')
        .eq('id', ordenId)
        .maybeSingle();
    if (data == null) return null;
    return Orden.fromJson(Map<String, dynamic>.from(data));
  }

  Future<void> registrarLlegada({
    required String ordenId,
    required double lat,
    required double lng,
  }) async {
    await client.from('ordenes').update({
      'estado': 'EN_SITIO',
      'lat_llegada': lat,
      'lng_llegada': lng,
      'hora_llegada': DateTime.now().toUtc().toIso8601String(),
    }).eq('id', ordenId);
  }

  Future<List<Evidencia>> fetchEvidencias(String ordenId) async {
    final rows = await client
        .from('evidencias')
        .select()
        .eq('orden_id', ordenId)
        .order('created_at');

    return (rows as List)
        .map((e) => Evidencia.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<Uint8List> _compressImage(File file) async {
    final result = await FlutterImageCompress.compressWithFile(
      file.absolute.path,
      minWidth: 1280,
      minHeight: 1280,
      quality: 75,
      format: CompressFormat.jpeg,
    );
    if (result != null) return result;
    return await file.readAsBytes();
  }

  String _etiquetaFileToken(String etiqueta) {
    return etiqueta.replaceAll('ó', 'o').replaceAll(' ', '_');
  }

  Future<Evidencia> subirEvidencia({
    required String ordenId,
    required String etiqueta,
    required File imageFile,
  }) async {
    final bytes = await _compressImage(imageFile);
    final ts = DateTime.now().millisecondsSinceEpoch;
    final token = _etiquetaFileToken(etiqueta);
    final path = '$ordenId/${token}_$ts.jpg';

    await client.storage.from(AppConfig.evidenciasBucket).uploadBinary(
          path,
          bytes,
          fileOptions: const FileOptions(
            contentType: 'image/jpeg',
            upsert: false,
          ),
        );

    final inserted = await client
        .from('evidencias')
        .insert({
          'orden_id': ordenId,
          'etiqueta': etiqueta,
          'storage_path': path,
        })
        .select()
        .single();

    return Evidencia.fromJson(Map<String, dynamic>.from(inserted));
  }

  Future<void> cerrarOrden({
    required String ordenId,
    required String notas,
  }) async {
    await client.from('ordenes').update({
      'estado': 'COMPLETADA',
      'notas': notas,
      'hora_cierre': DateTime.now().toUtc().toIso8601String(),
    }).eq('id', ordenId);
  }
}