# KRONO Bauhaus Finance (Flutter Mobile)

Aplikasi pencatat keuangan pribadi bergaya **Bauhaus Geometric Functionalism** (Light Mode & Dark Mode) menggunakan Flutter, Riverpod, Drift SQLite, Dio, dan Laravel Sanctum.

## Konfigurasi Firebase Cloud Messaging (FCM)

Aplikasi berjalan aman di mode lokal meskipun file konfigurasi Firebase belum ditambahkan (menggunakan *graceful fallback* dan Pusat Notifikasi in-app via `/api/v1/notifications`).

Untuk mengaktifkan Push Notification FCM nyata:
1. Buat project di Firebase Console dan daftarkan aplikasi Android (`com.example.finance_mobile_flutter` atau applicationId Anda) serta iOS.
2. Letakkan `google-services.json` ke `android/app/google-services.json`.
3. Letakkan `GoogleService-Info.plist` ke `ios/Runner/GoogleService-Info.plist`.
4. Isi variabel `FCM_PROJECT_ID` dan `FCM_CREDENTIALS_PATH` pada `.env` di backend `finance-backend-laravel`.
