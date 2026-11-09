import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/services/api_service.dart';

void main() {
  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    ApiService.overrideBaseUrl = null;
  });

  test('Android uses the deployed API by default in debug mode', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    ApiService.overrideBaseUrl = null;

    expect(ApiService.baseUrl, 'https://rincon-de-adri.onrender.com');
  });
}
