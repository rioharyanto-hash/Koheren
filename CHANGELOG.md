# CHANGELOG

All notable changes to this project will be documented in this file.

## [2026-02-05]

### [SETUP] Project Initialization
- Initialized Flutter project with Windows, Android, iOS, and Web platforms
- Added dependencies: get_it, drift, supabase_flutter, uuid, equatable, dartz, flutter_dotenv
- Created folder structure: `core/`, `data/`, `domain/`, `ui/`

### [FEAT] Survey Module (Hybrid Database - Online)
- Created Survey and SurveyFloor entities (Domain Layer)
- Created SurveyRepository interface with Either pattern for error handling
- Created DTOs for Supabase JSON conversion
- Implemented SurveyRemoteDataSource with PostgrestException handling
- Implemented SurveyRepositoryImpl

### [SETUP] Core Infrastructure
- Created Failure classes for error handling (core/error/failures.dart)
- Created AppConstants for database table names and enums
- Created SupabaseClientWrapper with dotenv integration
- Created Dependency Injection setup with get_it

### [FEAT] Finance & Inventory Modules (Hybrid Database - Offline-First)
- Setup Drift database with Medicine and Invoice tables
- Implemented InventoryRepository and FinanceRepository using Drift
- Created MedicineList, MedicineForm, InvoiceList, and InvoiceForm screens
- Resolved naming collisions using MedicineLocal and InvoiceLocal data classes

### [FEAT] Marketing Module (Online - Supabase)
- Implemented Quotation entity and DTO
- Created QuotationList and QuotationForm screens
- Integrated MarketingRepository with Supabase backend

### [VALIDATE- [x] Run Zero Problems Protocol ✅
- Passed flutter analyze: "No issues found" (Manual fixes for deprecated methods and async gaps)
- Passed dart fix --apply
- Passed dart format: "Formatted all files"

## [2026-02-21]

### [AUDIT] Project Security & Quality Audit
- Performed comprehensive audit of the codebase.
- Fixed deprecated `withOpacity(value)` to `withValues(alpha: value)` in `router.dart`.
- Fixed async gap warnings (`use_build_context_synchronously`) in `spk_list_screen.dart` with `mounted` checks.
- Verified Zero Problems Protocol compliance.
- Updated documentation and roadmap.

## [2026-06-04]

### [REFACTOR] Security & Roles Re-Audit
- Fixed 2019 analyze errors by refreshing pub dependencies.
- Implemented hard Route Guards in router.dart based on Admin, Sales, Surveyor, Technician roles.
- Refactored responsive menu logic to generate dynamically based on access rights.
- Converted MainLayout, Sidebar, and MobileBottomNav to ConsumerWidget to properly connect Logout logic to Riverpod.

## [2026-06-04]

### [FEATURE] Role-based Dashboard UI
- Created DashboardScreen with dynamic content based on UserRole.
- Added Mock Data indicator for UI visualization.
- Implemented responsive grid layout with glassmorphism cards.
- Refactored router to load Dashboard at root ('/').

## [2026-06-05]

### [FEAT] Comprehensive Quotation Form & PDF Builder
- Revamped `QuotationFormScreen` with dynamic Dropdowns (Customers), auto-calculating taxes/discounts, and pre-filled default scopes for Termite & Pest Control.
- Implemented `+1` auto-increment logic for quotation sequence numbering per month/year.
- Synced `OfflineMarketingRepository` and Drift `app_database.dart` to support new Quotation Entity fields.
- Rewrote `QuotationPdfBuilder` to map dynamic fields directly to the generated PDF.
- Updated Login UI to modern 2-column layout and displayed app version.

### [PATCH] SQLite Drift Schema Migration
- Fixed SQLite error during save. Incremented Drift database `schemaVersion` to 2 and added `MigrationStrategy` for missing columns (`marketing_pic` in Customer, and additional fields in Quotation).

### [PATCH] Form UI & Migration Updates
- Incremented `schemaVersion` to 3 to include remaining missing fields for `Quotation` (`termiticide`, `warranty_years`, `payment_term`).
- Added custom `CurrencyInputFormatter` for `Nilai Pekerjaan` input field to automatically separate thousands with dots during typing.

### [PATCH] Windows Printing Crash Fix
- Fixed a fatal rendering crash (`_InactiveElements._unmountAll`) caused by the `printing` package's `layoutPdf` on Windows. 
- Refactored `PdfService` to bypass the native overlay on Windows by saving the generated PDF locally and delegating the print preview to the system's default PDF viewer via `Process.run('explorer')`.

### [PATCH] PDF A4 Layout, Headers, and Address Fix
- Refactored `QuotationPdfBuilder` to utilize repeating `header` and `footer` properties to ensure the company logo and address appear on every printed page.
- Applied standard 2.54cm A4 margins for accurate physical print scaling matching the target template.
- Implemented eager location fetching upon Customer selection in the Quotation form to prevent "Unknown Address" fallbacks.
- Corrected Scope of Work string indentation for single-floor outputs to perfectly align wrapped lines.

### [PATCH] PDF Layout Alignment
- Adjusted column widths for `Nomor` and `Perihal` colons to align perfectly.
- Created `_buildParagraphs` and `_buildBulletRow` text formatters to dynamically handle bullet-points wrapping and paragraph indents.
- Fixed alignment of PDF sections to accurately match provided `PENAWARAN.PDF` design example.

### [PATCH] Dashboard UI Fixes
- Fixed "bottom overflowed by X pixels" error on dashboard stat cards by adjusting padding, reducing font sizes, and adding FittedBox.
- Added "Ikhtisar" section header with "Periode selama satu tahun buku" subtitle in Admin/Sales Dashboard.

### [MINOR] SPK Form Refactor
- Refactored `SpkFormScreen` to use dynamic Dropdowns for `Quotation`, `Customer`, `Survey`, and `Technician`.
- Implemented auto-fill logic to automatically populate `Customer` and `Survey` fields when a `Quotation` is selected, ensuring data consistency and better user experience.
- Added mock data for Technicians to demonstrate relational data fetching.

### [MINOR] Global List & UI Enhancements (v1.1.1+7)
- Displayed building area & area per floor on Quotation Form for traceability.
- Redesigned Customer List to show detailed expanded views on tap instead of immediate edit navigation.
- Added sequence numbering (index) to all List views (Customers, Quotations, Surveys, SPK, Invoices, Medicines).
- Implemented global 'Delete' functionality inside the 'Three Dots' PopupMenu for Admins across all lists.
- Fixed floor sorting logic in `QuotationPdfBuilder` to ensure 'Lantai 1' precedes 'Lantai 2'.
- Adjusted 'Save' buttons across all Form screens to a more reasonable width alongside a 'Batal' (Cancel) button.

## [2026-07-17]

### [PATCH] Security & Code Quality Audit Fixes (v1.1.2+8)
- Added `.env` to `.gitignore` to prevent credential leaks.
- Updated deprecated `anonKey` to `publishableKey` in `Supabase.initialize()`.
