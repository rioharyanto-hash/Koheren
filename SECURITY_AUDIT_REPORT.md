# Application Security Audit Report
## KOHEREN Pest Control Management App

**Audit Date:** 2026-02-16  
**Application Version:** 0.1.0  
**Technology Stack:** Flutter/Dart with Supabase Backend

---

## Executive Summary

This audit identified **15 critical/high-severity issues** and **12 medium/low-severity issues** that require immediate attention. The most critical findings involve exposed credentials in the codebase and the use of mock authentication in what appears to be a production application.

### Risk Rating Overview

| Severity | Count |
|----------|-------|
| 🔴 Critical | 4 |
| 🟠 High | 5 |
| 🟡 Medium | 8 |
| 🟢 Low | 4 |
| **Total** | **21** |

---

## Critical Findings

### 1. 🔴 CRITICAL: Exposed Database Credentials in .env File

**File:** [`.env`](.env:4)

**Description:** The `.env` file contains hardcoded production database credentials including:
- Supabase URL and Anon Key
- PostgreSQL database connection string with password in plain text

```env
DATABASE_URL=postgresql://postgres:[xxhDdgS4bjqOyjDD]@db.olvrzseecazpkbszkrqk.supabase.co:5432/postgres
```

**Risk:** 
- Credentials are exposed in version control
- Database password is visible in plain text
- Anyone with repository access has full database access

**Recommendation:**
1. Immediately rotate all exposed credentials
2. Add `.env` to `.gitignore` (it's currently missing!)
3. Use `.env.example` as template without real credentials
4. Use secure secret management (e.g., environment variables, vault systems)

---

### 2. 🔴 CRITICAL: Mock Authentication in Production Code

**File:** [`lib/src/data/auth/repositories/mock_auth_repository_impl.dart`](lib/src/data/auth/repositories/mock_auth_repository_impl.dart:17)

**Description:** The application uses a mock authentication implementation with hardcoded credentials:

```dart
if (email == 'admin@test.com' && password == 'password') {
  _currentUser = User(
    id: 'admin-1',
    name: 'Admin User',
    email: email,
    role: UserRole.admin,
    createdAt: DateTime.now(),
  );
  return Right(_currentUser!);
}
```

**Risk:**
- No real authentication - anyone can login with known credentials
- Demo credentials displayed on login screen
- No password hashing or secure storage
- Session management is non-existent (user stored in memory only)

**Recommendation:**
1. Implement proper Supabase authentication
2. Remove mock repository from production builds
3. Use environment-based configuration to switch between mock and real auth

---

### 3. 🔴 CRITICAL: Demo Credentials Exposed on Login Screen

**File:** [`lib/src/ui/auth/screens/login_screen.dart`](lib/src/ui/auth/screens/login_screen.dart:198-225)

**Description:** Login screen displays demo credentials to all users:

```dart
Container(
  child: const Column(
    children: [
      Text('Demo Credentials:', ...),
      Text('admin@test.com / password', ...),
      Text('sales@test.com / password', ...),
    ],
  ),
)
```

**Risk:**
- Anyone can access the application with admin privileges
- No barrier to entry for malicious actors

**Recommendation:**
1. Remove demo credentials display in production builds
2. Use feature flags or build configurations to show only in development

---

### 4. 🔴 CRITICAL: .env File Not in .gitignore

**File:** [`.gitignore`](.gitignore)

**Description:** The `.env` file containing sensitive credentials is NOT excluded from version control. The `.gitignore` file does not include `.env` entries.

**Risk:**
- Sensitive credentials are committed to version control history
- Credentials may be exposed in remote repositories

**Recommendation:**
1. Add `.env` and `.env.*` to `.gitignore` immediately
2. Remove `.env` from git history using `git filter-branch` or BFG Repo-Cleaner
3. Rotate all credentials that were ever in version control

---

## High Severity Findings

### 5. 🟠 HIGH: No Input Validation on Server Side

**File:** [`lib/src/data/crm/datasources/crm_remote_datasource.dart`](lib/src/data/crm/datasources/crm_remote_datasource.dart:47-53)

**Description:** Data is inserted directly to Supabase without server-side validation:

```dart
Future<CustomerDto> createCustomer(CustomerDto customer) async {
  final response = await client
      .from(customersTable)
      .insert(customer.toJson())
      .select()
      .single();
  return CustomerDto.fromJson(response);
}
```

**Risk:**
- SQL injection (mitigated by Supabase parameterized queries)
- No data sanitization
- Potential for malicious data injection

**Recommendation:**
1. Implement Row Level Security (RLS) policies in Supabase
2. Add server-side validation triggers
3. Validate all input data before sending to backend

---

### 6. 🟠 HIGH: Weak Password Policy

**File:** [`lib/src/ui/auth/screens/login_screen.dart`](lib/src/ui/auth/screens/login_screen.dart:106-143)

**Description:** No password complexity requirements or validation:

```dart
validator: (value) {
  if (value == null || value.isEmpty) {
    return 'Password wajib diisi';
  }
  return null;
}
```

**Risk:**
- Users can set weak passwords
- No minimum length requirement
- No complexity requirements

**Recommendation:**
1. Implement password strength validation
2. Enforce minimum 8 characters with complexity requirements
3. Add password strength indicator UI

---

### 7. 🟠 HIGH: No Email Validation

**File:** [`lib/src/ui/auth/screens/login_screen.dart`](lib/src/ui/auth/screens/login_screen.dart:106-112)

**Description:** Email field only checks for non-empty:

```dart
validator: (value) {
  if (value == null || value.isEmpty) {
    return 'Email wajib diisi';
  }
  return null;
}
```

**Risk:**
- Invalid email formats accepted
- Potential for spam/abuse

**Recommendation:**
1. Add proper email format validation using regex
2. Consider email verification flow

---

### 8. 🟠 HIGH: Silent Failure in Sync Operations

**File:** [`lib/src/data/crm/repositories/offline_crm_repository.dart`](lib/src/data/crm/repositories/offline_crm_repository.dart:43-68)

**Description:** Sync failures are silently caught and only logged to debug console:

```dart
Future<void> _syncCustomers() async {
  try {
    // sync logic
  } catch (e) {
    debugPrint('Sync Customers failed: $e');
  }
}
```

**Risk:**
- Data loss during sync failures
- Users unaware of sync issues
- Potential data inconsistency

**Recommendation:**
1. Implement proper error handling and user notification
2. Add retry mechanism with exponential backoff
3. Store sync status and allow manual retry

---

### 9. 🟠 HIGH: No Authorization Checks on Data Access

**File:** [`lib/src/data/*/datasources/*_remote_datasource.dart`](lib/src/data/crm/datasources/crm_remote_datasource.dart)

**Description:** All data sources perform operations without checking user permissions:

```dart
Future<List<CustomerDto>> getCustomers() async {
  final response = await client.from(customersTable).select().order('name');
  return (response as List).map((json) => CustomerDto.fromJson(json)).toList();
}
```

**Risk:**
- Any authenticated user can access all data
- No row-level security enforcement
- Potential data leakage

**Recommendation:**
1. Implement RLS policies in Supabase
2. Add role-based access control (RBAC) in application layer
3. Filter queries based on user role

---

## Medium Severity Findings

### 10. 🟡 MEDIUM: Dependency Version Pinning

**File:** [`pubspec.yaml`](pubspec.yaml:13-36)

**Description:** Most dependencies use `any` version constraint:

```yaml
dependencies:
  get_it: any
  drift: any
  sqlite3_flutter_libs: any
  # ... many more
```

**Risk:**
- Unpredictable builds
- Potential for incompatible version resolution
- Security vulnerabilities in unpinned versions

**Recommendation:**
1. Pin all dependency versions explicitly
2. Run `flutter pub upgrade --major-versions` regularly
3. Use Dependabot or similar for security updates

---

### 11. 🟡 MEDIUM: No Rate Limiting

**Description:** No rate limiting implemented for API calls.

**Risk:**
- Vulnerable to DoS attacks
- API abuse potential

**Recommendation:**
1. Implement rate limiting on Supabase edge functions
2. Add client-side throttling for repeated actions

---

### 12. 🟡 MEDIUM: Insecure Local Database Storage

**File:** [`lib/src/core/database/app_database.dart`](lib/src/core/database/app_database.dart:222-228)

**Description:** SQLite database stored without encryption:

```dart
LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'pest_control.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
```

**Risk:**
- Database readable on rooted/jailbroken devices
- Sensitive customer data exposed

**Recommendation:**
1. Use SQLCipher or similar for encrypted database
2. Implement secure key storage using platform keystore

---

### 13. 🟡 MEDIUM: Missing HTTPS Enforcement

**Description:** No explicit HTTPS enforcement for API calls.

**Risk:**
- Man-in-the-middle attacks (mitigated by Supabase SDK)

**Recommendation:**
1. Ensure all API calls use HTTPS
2. Implement certificate pinning for additional security

---

### 14. 🟡 MEDIUM: No Session Timeout

**File:** [`lib/src/ui/auth/providers/auth_provider.dart`](lib/src/ui/auth/providers/auth_provider.dart)

**Description:** No session expiration or timeout mechanism.

**Risk:**
- Sessions remain active indefinitely
- Unauthorized access on unattended devices

**Recommendation:**
1. Implement session timeout (e.g., 30 minutes inactivity)
2. Add "Remember Me" option with extended timeout

---

### 15. 🟡 MEDIUM: Error Messages Leak Information

**File:** Multiple repository files

**Description:** Error messages include full exception details:

```dart
return Left(DatabaseFailure(message: e.toString()));
```

**Risk:**
- Internal implementation details exposed
- Stack traces may leak in production

**Recommendation:**
1. Sanitize error messages before displaying to users
2. Log detailed errors server-side only

---

### 16. 🟡 MEDIUM: No Audit Logging

**Description:** No audit trail for sensitive operations (create, update, delete).

**Risk:**
- No accountability for data changes
- Difficult to investigate security incidents

**Recommendation:**
1. Implement audit logging for all CRUD operations
2. Store user ID, timestamp, and action details

---

### 17. 🟡 MEDIUM: PDF Service Font Loading Issue

**File:** [`lib/src/core/services/pdf_service.dart`](lib/src/core/services/pdf_service.dart:24-27)

**Description:** Font loading references non-existent asset:

```dart
Future<pw.Font> loadFont() async {
  final fontData = await rootBundle.load("assets/fonts/OpenSans-Regular.ttf");
  return pw.Font.ttf(fontData);
}
```

**Risk:**
- Application crash when generating PDFs with custom fonts
- Asset path not defined in pubspec.yaml

**Recommendation:**
1. Add font asset to pubspec.yaml or remove unused method
2. Add error handling for font loading

---

## Low Severity Findings

### 18. 🟢 LOW: TODO Comment in Production Code

**File:** [`lib/src/ui/auth/screens/login_screen.dart`](lib/src/ui/auth/screens/login_screen.dart:154)

```dart
// TODO: Implement Forgot Password
```

**Recommendation:** Remove or implement forgotten password feature.

---

### 19. 🟢 LOW: Missing .env.example Update

**File:** [`.env.example`](.env.example)

**Description:** `.env.example` doesn't include `DATABASE_URL` placeholder.

**Recommendation:** Keep `.env.example` synchronized with required environment variables.

---

### 20. 🟢 LOW: No Code Obfuscation

**Description:** No code obfuscation configured for release builds.

**Risk:**
- Code can be reverse-engineered
- Business logic exposed

**Recommendation:**
1. Enable code obfuscation in release builds
2. Use `--obfuscate` and `--split-debug-info` flags

---

### 21. 🟢 LOW: Debug Banner Hidden

**File:** [`lib/main.dart`](lib/main.dart:33)

**Description:** Debug banner explicitly hidden:

```dart
debugShowCheckedModeBanner: false,
```

**Risk:**
- Users may not distinguish debug from release builds

**Recommendation:** Only hide in release builds using `kReleaseMode`.

---

## Architecture Observations

### Positive Aspects

1. **Clean Architecture:** The application follows clean architecture principles with clear separation of concerns:
   - Domain layer with entities and repository interfaces
   - Data layer with DTOs and repository implementations
   - UI layer with providers and screens

2. **Offline-First Design:** Good implementation of offline-first with sync capabilities using Drift database.

3. **State Management:** Proper use of Riverpod for state management.

4. **Dependency Injection:** Clean DI setup using GetIt.

### Areas for Improvement

1. **Missing Tests:** No test files found for unit, integration, or widget tests.

2. **Error Handling:** Inconsistent error handling across repositories.

3. **Code Documentation:** Limited documentation on complex business logic.

---

## Remediation Priority

| Priority | Finding # | Action Required |
|----------|-----------|-----------------|
| P0 (Immediate) | 1, 4 | Rotate credentials, add .env to .gitignore |
| P0 (Immediate) | 2, 3 | Implement real authentication |
| P1 (This Sprint) | 5, 9 | Implement RLS and authorization |
| P1 (This Sprint) | 6, 7 | Add input validation |
| P2 (Next Sprint) | 8, 14 | Improve error handling and session management |
| P2 (Next Sprint) | 10, 12 | Pin dependencies, encrypt database |
| P3 (Backlog) | 11, 13, 15-21 | Remaining improvements |

---

## Compliance Considerations

Based on the nature of the application (customer data, financial records), consider:

1. **Data Protection Regulations:** If handling EU customers, GDPR compliance required
2. **Indonesian Data Protection:** Comply with UU Perlindungan Data Pribadi (PDP)
3. **Financial Records:** Invoice and payment data may require additional safeguards

---

## Conclusion

This application has significant security vulnerabilities that must be addressed before production deployment. The most critical issues involve exposed credentials and mock authentication. Immediate action is required to:

1. Rotate all exposed credentials
2. Implement proper authentication
3. Add .env to .gitignore
4. Implement authorization and RLS policies

---

**Audit performed by:** Kilo Code Security Audit  
**Report generated:** 2026-02-16
