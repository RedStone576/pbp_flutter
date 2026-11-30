# Tugas 9

## Requirements
- Tugas 8
- Tutorial 10
- Proyek Django kelar

## TL;DR

Try to use Django backend but with Dart idk, and maybe try to make the CI builds

## Checklist

- [X] Model JSON & Code Generation
    - [X] Membuat kelas model @JsonSerializable(fieldRename: FieldRename.snake) di lib/models/ yang sesuai dengan serializer DRF modelmu dari Assignment 6 (dengan @JsonKey(includeToJson: false) pada id yang ditetapkan server serta nilai default yang sesuai untuk field opsional).
    - [X] Menghasilkan berkas *.g.dart dengan dart run build_runner build --delete-conflicting-outputs serta memastikan *.g.dart tetap diabaikan di .gitignore dan diabaikan juga di analysis_options.yaml.
- [X] Integrasi Backend (GET & POST)
    - [X] Memperluas ApiClient di lib/services/api_client.dart dengan metode publik GET /api/v1/<section>/ dan metode terautentikasi POST /api/v1/<section>/ yang mengirimkan Authorization: Token <key>.
    - [X] Membangun List Screen di lib/screens/ menggunakan FutureBuilder (dengan Future diinisialisasi di dalam initState()) dan RefreshIndicator, serta menangani kondisi loading, error (dengan tombol Retry), dan empty.
    - [X] Membangun Detail Screen khusus yang dibuka ketika sebuah item pada daftar diketuk, menampilkan seluruh field dari entri yang dipilih.
    - [X] Menghubungkan List Screen ke kartu aksi di halaman utama dan LeftDrawer.
- [X] Pengiriman Formulir Terautentikasi
    - [X] Melakukan refactor pada Form Screen dari Assignment 8 agar pembukaan atau pengirimannya memerlukan autentikasi melalui ensureLoggedIn(context).
    - [X] Saat tombol Save ditekan dengan input yang valid, kirim permintaan POST ke /api/v1/<section>/ menggunakan token yang tersimpan pada AuthState.
    - [X] Menangani ApiException dengan baik (menampilkan SnackBar error, dan pada status 401 menghapus sesi serta meminta login kembali). Saat berhasil, tampilkan konfirmasi dan izinkan kembali ke daftar atau menyegarkan daftar agar entri yang baru dibuat langsung muncul.
- [X] CI/CD
    - [X] Memastikan workflow GitHub Actions (.github/workflows/main.yaml menggunakan very_good_workflows + unggah artefak APK release) berjalan sukses di GitHub dan menghasilkan artefak app-release-apk yang dapat diunduh.
    - [X] Menambahkan badge status CI GitHub Actions di bagian atas README.md.
- [X] Dokumentasi & Repositori
- [X] Memperbarui README.md dengan instruksi setup (termasuk build_runner, --dart-define=API_BASE_URL, serta tautan repositori backend Django / URL API yang telah di-deploy agar asisten dosen dapat memverifikasi integrasi end-to-end), jawaban pertanyaan reflektif di bawah ini, dan AI disclosure.
Melakukan commit dan push perubahan ke repositori GitHub publik yang sama dengan Assignment 8.

## Pertanyaan Reflektif

> 1. Mengapa kita menggunakan @JsonSerializable(fieldRename: FieldRename.snake) dan @JsonKey(includeToJson: false) alih-alih mengirim objek Map<String, dynamic> mentah langsung dari widget? Jelaskan satu bug yang dicegah atau dapat dicegah oleh pendekatan ini pada model bagianmu.

- JsonSerializable: Auto convert JSON ke snake_case
- JsonKey: excludes field tertentu agar tidak terkirim.

> 2. Mengapa Future yang diteruskan ke FutureBuilder harus diinisialisasi di dalam initState() alih-alih langsung di dalam build(), dan mengapa ApiClient sebaiknya melempar ApiException daripada mengembalikan null pada respons HTTP non-2xx?

Agar request tidak berulang setiap build() dipanggil; ApiException memudahkan penanganan HTTP error dibandingkan null.

> 3. Bandingkan SessionAuthentication milik Django (dari Tutorial 04/07) dengan TokenAuthentication milik DRF (dari Tutorial 10). Mengapa myportfolio_mobile menggunakan TokenAuthentication sementara SessionAuthentication tetap diaktifkan pada backend Django?

- SessionAuthentication menggunakan cookie  
- TokenAuthentication menggunakan token di HTTP header

> 4. Jelaskan peran job build (very_good_workflows) dan build_apk dalam pipeline .github/workflows/main.yaml milikmu (termasuk pemeriksaan apa saja yang dijalankan very_good_workflows di balik layar). Mengapa berkas \*.g.dart dimasukkan ke .gitignore meskipun CI membutuhkannya untuk menganalisis dan membangun aplikasi?

- build menjalankan formatting, analyze, test, dan build. build_apk menghasilkan APK 
- \*.g.dart di-ignore karena dapat dibuat ulang oleh build_runner di CI

## Referensi
- https://docs.flutter.dev/learn
- https://docs.flutter.dev/ui/navigation
- https://docs.flutter.dev/ui/widgets/material
- https://github.com/VeryGoodOpenSource/very_good_workflows
- https://docs.flutter.dev/deployment/android

## AI Disclosure
AI:R (model serialization, dan CI/CD setup dengan Gemini 3.8 Flash di AntiGravity CLI); https://0rwx.com/
