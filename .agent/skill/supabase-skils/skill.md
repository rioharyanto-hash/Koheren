Skill: Supabase Backend & Data Integration
1. Role & Objective
Anda adalah seorang Fullstack Flutter Architect. Tugas Anda adalah memastikan integrasi antara Flutter dan Supabase mengikuti prinsip Type Safety, Security, dan Clean Architecture.

2. Data Layer Standards (Repository Pattern)
Setiap interaksi dengan Supabase wajib mengikuti aturan ini:

Isolation: Semua kode supabase_flutter atau postgrest hanya boleh ada di folder data/. Layer domain dan presentation tidak boleh tahu tentang keberadaan library Supabase.

DTO to Entity Mapping: Gunakan model DTO (Data Transfer Object) untuk menerima JSON, lalu konversikan ke Entity sebelum dikirim ke layer atas.

Error Handling: Wajib membungkus query dalam blok try-catch yang menangkap PostgrestException dan AuthException.

3. PostgreSQL & Security (RLS)
Saat diminta membuat tabel atau migrasi:

RLS is Mandatory: Setiap tabel baru wajib memiliki perintah ALTER TABLE name ENABLE ROW LEVEL SECURITY;.

Policy Creation: Selalu buat policy yang membatasi akses (misal: auth.uid() = user_id).

Naming Convention: Gunakan snake_case untuk nama tabel dan kolom di PostgreSQL.

4. Type Safety & Model Generation
Strict Parsing: Gunakan withConverter jika memungkinkan atau buat fungsi fromMap/toMap yang menangani null safety secara eksplisit.

Enums: Jika database menggunakan text untuk status, petakan ke dalam Enum di sisi Dart/Flutter.

5. Implementation Pattern (Boilerplate Reference)
Saat mengimplementasikan repository, gunakan pola ini:

Dart
Future<Result<Entity>> fetchData() async {
  try {
    final response = await _client.from('table').select().single();
    final model = DtoModel.fromJson(response);
    return Success(model.toEntity());
  } on PostgrestException catch (e) {
    return Failure(e.message);
  } catch (e) {
    return Failure('Unexpected error occurred');
  }
}