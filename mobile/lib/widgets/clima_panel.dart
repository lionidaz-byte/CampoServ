import 'package:flutter/material.dart';

import '../models/orden.dart';
import '../theme/app_theme.dart';

class ClimaPanel extends StatelessWidget {
  const ClimaPanel({super.key, required this.orden});

  final Orden orden;

  @override
  Widget build(BuildContext context) {
    if (!orden.climaDisponible) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'Clima no disponible para esta orden.',
            style: TextStyle(fontSize: 15),
          ),
        ),
      );
    }

    final min = orden.tempMin?.toStringAsFixed(0) ?? '—';
    final max = orden.tempMax?.toStringAsFixed(0) ?? '—';
    final lluvia = orden.probLluvia != null
        ? '${orden.probLluvia!.toStringAsFixed(0)}%'
        : '—';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Clima programado',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: AppColors.steelBlue,
              ),
            ),
            const SizedBox(height: 8),
            Text('Temp. mín / máx: $min°C / $max°C'),
            Text('Prob. lluvia: $lluvia'),
          ],
        ),
      ),
    );
  }
}