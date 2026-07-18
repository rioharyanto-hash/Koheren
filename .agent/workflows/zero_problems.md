---
description: Zero Problems Protocol (Analyze, Fix, Format, Test)
---

Dokumen ini mendefinisikan langkah-langkah sekuensial yang wajib dijalankan oleh Agent untuk setiap tugas.

Fase 1: Pra-Eksekusi (Context Alignment)
Sebelum menulis satu baris kode pun, Agent harus:

Read & Restate: Baca ROADMAP.md untuk memahami progres saat ini. Ucapkan kembali tugas yang akan dikerjakan untuk konfirmasi.

Environment Check: * Pastikan supabase_flutter dan flutter_riverpod tersedia di pubspec.yaml.

Cek konektivitas ke Supabase (jika MCP tersedia).

Schema Sync: Cari file .sql di folder supabase/migrations atau minta skema tabel yang relevan untuk memastikan Type Safety.

Fase 2: Pembangunan Berjenjang (Layered Execution)
Agent harus membangun fitur dengan urutan Bottom-Up (dari bawah ke atas):

Step 1: Domain Layer (The Contract)
Buat Entity (Pure Dart class).

Buat Abstract Repository (Interface).

Output: lib/src/features/[feature]/domain/

Step 2: Data Layer (The Implementation)
Buat DTO/Model dengan fromJson/toJson (Gunakan withConverter untuk Supabase).

Implementasikan Repository yang memanggil Supabase Client.

Output: lib/src/features/[feature]/data/

Step 3: Presentation Layer (The UI & Logic)
Buat Riverpod Providers untuk Dependency Injection.

Buat Notifier/Controller untuk State Management.

Buat Screens dan Widgets.

Output: lib/src/features/[feature]/presentation/

Fase 3: Protokol Zero Problems (Wajib)
Setelah kode ditulis, Agent WAJIB menjalankan rangkaian perintah ini di terminal secara berurutan:

Bash
# 1. Bersihkan kode dan terapkan perbaikan otomatis
dart fix --apply

# 2. Rapikan format sesuai standar Dart
dart format .

# 3. Validasi akhir (Harus exit code 0)
flutter analyze
[!IMPORTANT] Jika flutter analyze menghasilkan error/warning, Agent harus memperbaiki kode tersebut secara iteratif hingga hasil analisis bersih (0 problems).

Fase 4: Finalisasi & Administrasi
Update Roadmap: Tandai tugas yang selesai di ROADMAP.md dengan [x].

Update Changelog: Tambahkan entri baru di CHANGELOG.md dengan format: [YYYY-MM-DD] [FEAT/FIX/REFACTOR] Deskripsi singkat pekerjaan.

Self-Cleanup: Hapus file sementara di folder .tmp/.

Fase 5: Serah Terima
Agent melaporkan hasil kerja dengan format:

Summary: Apa yang telah dikerjakan.

Verification: Konfirmasi bahwa flutter analyze telah lewat.

Next Step: Rekomendasi tugas berikutnya berdasarkan ROADMAP.md.

Guiding Principle: Move fast, but never break the "Zero Problems" rule.