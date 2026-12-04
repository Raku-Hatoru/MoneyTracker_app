import 'package:flutter_test/flutter_test.dart';

import 'package:finance_mobile_flutter/core/config/api_config.dart';
import 'package:finance_mobile_flutter/core/network/dio_client.dart';

void main() {
  group('ApiConfig', () {
    test('resolves expected URLs for every ApiConnectionMode', () {
      expect(
        ApiConfig.urlForMode(ApiConnectionMode.usbAdb),
        'http://127.0.0.1:${ApiConfig.localPort}${ApiConfig.apiPrefix}',
      );
      expect(
        ApiConfig.urlForMode(ApiConnectionMode.wifiLan),
        'http://${ApiConfig.lanHost}:${ApiConfig.localPort}${ApiConfig.apiPrefix}',
      );
      expect(
        ApiConfig.urlForMode(ApiConnectionMode.emulator),
        'http://10.0.2.2:${ApiConfig.localPort}${ApiConfig.apiPrefix}',
      );
      expect(
        ApiConfig.urlForMode(ApiConnectionMode.production),
        ApiConfig.productionBaseUrl,
      );
    });

    test('baseUrl and storageOrigin are compiled from activeMode', () {
      expect(ApiConfig.baseUrl, endsWith('/api/v1'));
      expect(resolveDefaultApiBaseUrl(), ApiConfig.baseUrl);
      expect(resolveStorageBaseOrigin(), ApiConfig.storageOrigin);
      expect(
        ApiConfig.storageOrigin,
        ApiConfig.extractOrigin(ApiConfig.baseUrl),
      );
      expect(
        ApiConfig.extractOrigin('https://finance.example.com/api/v1'),
        'https://finance.example.com',
      );
    });
  });
}
