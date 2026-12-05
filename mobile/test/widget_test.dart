import 'package:campo_serv/config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('la geocerca de check-in es de 150 metros', () {
    expect(AppConfig.geofenceRadiusM, 150);
  });
}
