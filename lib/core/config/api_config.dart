/// Konfigurasi URL Backend API untuk build & run lokal tanpa perlu `--dart-define`.
///
/// Cara pakai cepat:
/// 1. Jalankan Laravel di laptop: `php artisan serve --host=0.0.0.0 --port=8000`
/// 2. Pastikan `activeMode` dan `lanHost` di bawah sesuai koneksi HP ke laptop.
/// 3. Jalankan `fvm flutter run` (atau build APK) langsung tanpa flag tambahan.
enum ApiConnectionMode {
  /// HP terhubung ke laptop lewat kabel USB dengan `adb reverse tcp:8000 tcp:8000`.
  usbAdb,

  /// HP dan laptop berada di jaringan Wi-Fi / hotspot yang sama (akses IP LAN laptop).
  wifiLan,

  /// Android Emulator standar (mengakses localhost laptop melalui 10.0.2.2).
  emulator,

  /// Endpoint server production (HTTPS).
  production,
}

class ApiConfig {
  const ApiConfig._();

  /// Ubah 1 baris ini untuk mengganti target backend default yang ikut ter-build ke kode.
  static const ApiConnectionMode activeMode = ApiConnectionMode.production;

  /// IP LAN / Wi-Fi laptop (`wlan0`) saat ini. Perbarui jika IP Wi-Fi laptop berubah.
  static const String lanHost = '192.168.18.26';

  /// Port server Laravel (`php artisan serve`).
  static const int localPort = 8000;

  /// Path prefix API backend.
  static const String apiPrefix = '/api/v1';

  /// URL server production saat deploy nanti.
  static const String productionBaseUrl = 'https://money.rakuhatoru.cloud/api/v1';

  /// Opsional: tetap mendukung override manual via `--dart-define=API_BASE_URL=...`
  /// jika sewaktu-waktu dibutuhkan di CI/CD tanpa mengubah file ini.
  static const String _dartDefineOverride = String.fromEnvironment('API_BASE_URL');

  /// URL dasar API aktif yang dipakai oleh Dio client.
  static String get baseUrl {
    final override = _dartDefineOverride.trim();
    if (override.isNotEmpty) {
      return _normalizeBaseUrl(override);
    }
    return urlForMode(activeMode);
  }

  /// Origin base server (scheme + host + port) untuk memuat asset `/storage/...`
  /// seperti foto struk transaksi.
  static String get storageOrigin => extractOrigin(baseUrl);

  /// Menghasilkan URL API untuk mode koneksi tertentu.
  static String urlForMode(ApiConnectionMode mode) {
    return switch (mode) {
      ApiConnectionMode.usbAdb => 'http://127.0.0.1:$localPort$apiPrefix',
      ApiConnectionMode.wifiLan => 'http://$lanHost:$localPort$apiPrefix',
      ApiConnectionMode.emulator => 'http://10.0.2.2:$localPort$apiPrefix',
      ApiConnectionMode.production => _normalizeBaseUrl(productionBaseUrl),
    };
  }

  /// Mengambil `<scheme>://<host>[:port]` dari URL API lengkap.
  static String extractOrigin(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
      return 'http://$lanHost:$localPort';
    }
    final portPart = uri.hasPort ? ':${uri.port}' : '';
    return '${uri.scheme}://${uri.host}$portPart';
  }

  static String _normalizeBaseUrl(String raw) {
    return raw.endsWith('/') ? raw.substring(0, raw.length - 1) : raw;
  }
}
