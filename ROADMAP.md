# Project Roadmap: Pest Control App (Hybrid Database)

## Phase 1: Infrastructure & Setup ✅
- [x] Initialize Flutter project (Windows, Android, iOS, Web)
- [x] Add dependencies (get_it, drift, supabase_flutter, etc.)
- [x] Create folder structure: `core/`, `data/`, `domain/`, `ui/`
- [x] Create `.env` and `.env.example` for credentials
- [x] Setup Dependency Injection with get_it
- [x] Create Failure classes for error handling
- [x] Setup Supabase client wrapper

## Phase 2: Survey Module (Online - Supabase) ✅
- [x] Define Survey table schema (multi-floor support)
- [x] Create Survey and SurveyFloor entities
- [x] Create SurveyRepository interface
- [x] Create DTOs (SurveyDto, SurveyFloorDto)
- [x] Implement SurveyRemoteDataSource
- [x] Implement SurveyRepositoryImpl
- [x] Run Zero Problems Protocol

## Phase 3: Offline Database Setup (Drift) ✅
- [x] Setup Drift database configuration
- [x] Create database tables for Medicines and Invoices
- [x] Implement Drift repositories (Inventory & Finance)
- [ ] Implement sync mechanism between Drift and Supabase

## Phase 4: SPK Module (Offline-First) 📋
- [ ] Define SPK entity and repository interface
- [ ] Implement Drift-based local storage
- [ ] Create SPK form UI
- [ ] Implement auto-generation of SPK from technician work reports

## Phase 5: Administration & Finance Module 💰
- [ ] Sales input system
- [ ] Drug purchase (stock) management
- [ ] PO creation
- [ ] Invoice generation
- [ ] Warranty Certificate printing

## Phase 6: UI/UX Implementation 🎨
- [ ] Survey list screen
- [ ] Survey form screen (with floor management)
- [ ] SPK list and form screens
- [x] Dashboard overview