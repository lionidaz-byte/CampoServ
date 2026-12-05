import 'package:flutter/material.dart';

import '../models/orden.dart';
import '../theme/app_theme.dart';
import '../utils/date_format.dart';

class OrdenCard extends StatelessWidget {
  const OrdenCard({super.key, required this.orden, required this.onTap});

  final Orden orden;
  final VoidCallback onTap;

  String _estadoLabel(EstadoOrden e) {
    switch (e) {
      case EstadoOrden.asignada:
        return 'ASIGNADA';
      case EstadoOrden.enSitio:
        return 'EN SITIO';
      case EstadoOrden.completada:
        return 'COMPLETADA';
      case EstadoOrden.cancelada:
        return 'CANCELADA';
    }
  }

  @override
  Widget build(BuildContext context) {
    final planta = orden.planta?.nombre ?? 'Planta';
    final folio = orden.folio ?? orden.id.substring(0, 8);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      folio,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                      ),
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: orden.estado == EstadoOrden.enSitio
                          ? AppColors.safetyYellow
                          : AppColors.steelBlue,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      _estadoLabel(orden.estado),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        color: orden.estado == EstadoOrden.enSitio
                            ? AppColors.darkText
                            : Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                planta,
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 4),
              Text(
                'Programada: ${formatFecha(orden.fechaProgramada)}',
                style: const TextStyle(color: AppColors.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}