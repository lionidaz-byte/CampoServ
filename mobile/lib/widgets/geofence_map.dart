import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../config.dart';
import '../theme/app_theme.dart';

class GeofenceMap extends StatelessWidget {
  const GeofenceMap({
    super.key,
    required this.plantLat,
    required this.plantLng,
    this.techLat,
    this.techLng,
    this.height = 220,
  });

  final double plantLat;
  final double plantLng;
  final double? techLat;
  final double? techLng;
  final double height;

  @override
  Widget build(BuildContext context) {
    final plant = LatLng(plantLat, plantLng);
    final points = <LatLng>[plant];
    if (techLat != null && techLng != null) {
      points.add(LatLng(techLat!, techLng!));
    }

    final bounds = LatLngBounds.fromPoints(points);
    final center = bounds.center;

    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(
        height: height,
        child: FlutterMap(
          options: MapOptions(
            initialCenter: center,
            initialZoom: 16,
            interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.pinchZoom | InteractiveFlag.drag,
            ),
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.campo_serv.app',
            ),
            CircleLayer(
              circles: [
                CircleMarker(
                  point: plant,
                  radius: AppConfig.geofenceRadiusM.toDouble(),
                  useRadiusInMeter: true,
                  color: AppColors.safetyYellow.withValues(alpha: 0.25),
                  borderColor: AppColors.steelBlue,
                  borderStrokeWidth: 2,
                ),
              ],
            ),
            MarkerLayer(
              markers: [
                Marker(
                  point: plant,
                  width: 40,
                  height: 40,
                  child: const Icon(
                    Icons.factory,
                    color: AppColors.steelBlue,
                    size: 36,
                  ),
                ),
                if (techLat != null && techLng != null)
                  Marker(
                    point: LatLng(techLat!, techLng!),
                    width: 40,
                    height: 40,
                    child: const Icon(
                      Icons.person_pin_circle,
                      color: AppColors.safetyYellow,
                      size: 40,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}