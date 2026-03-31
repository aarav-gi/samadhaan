import 'package:flutter_test/flutter_test.dart';
import 'package:samadhaan_app/src/config/app_environment.dart';

void main() {
  test('default app environment exposes a non-empty app name', () {
    expect(AppEnvironment.appName, isNotEmpty);
    expect(AppEnvironment.defaultBackendUrl, isNotEmpty);
  });
}
