import 'package:url_launcher/url_launcher.dart';

Future<void> abrirNavegacionPlanta({
  required double lat,
  required double lng,
  String? nombre,
}) async {
  final label = Uri.encodeComponent(nombre ?? 'Planta');
  final geo = Uri.parse('geo:$lat,$lng?q=$lat,$lng($label)');
  final google = Uri.parse(
    'https://www.google.com/maps/search/?api=1&query=$lat,$lng',
  );

  if (await canLaunchUrl(geo)) {
    await launchUrl(geo, mode: LaunchMode.externalApplication);
    return;
  }
  await launchUrl(google, mode: LaunchMode.externalApplication);
}