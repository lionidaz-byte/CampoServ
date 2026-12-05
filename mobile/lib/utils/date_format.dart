import 'package:intl/intl.dart';

final DateFormat fechaMx = DateFormat('dd/MM/yyyy', 'es_MX');
final DateFormat fechaHoraMx = DateFormat('dd/MM/yyyy HH:mm', 'es_MX');

String formatFecha(DateTime? dt) {
  if (dt == null) return '—';
  return fechaMx.format(dt.toLocal());
}