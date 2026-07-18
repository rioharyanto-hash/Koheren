Project Roadmap: Database Integration (MySQL/PostgreSQL)
Phase 1: Infrastructure & Connection Setup 🏗️
[ ] Database Selection & Config: - [ ] Finalize Database choice (MySQL or PostgreSQL).

[ ] Create .env file with DB_HOST, DB_PORT, DB_NAME, DB_USER, and DB_PASSWORD.

[ ] Dependency Injection Setup:

[ ] Add riverpod, riverpod_annotation, and the specific DB driver (mysql_client or postgres) to pubspec.yaml.

[ ] Create a Global Provider for the Database Connection in lib/src/core/providers/db_provider.dart.

[ ] Connection Health Check: - [ ] Implement a "Database Checker" to verify the connection on app startup.

[ ] Validation: - [ ] Run Zero Problems Protocol (analyze, fix, format).

Phase 2: Domain Modeling (Contract First) ✒️
[ ] Define the base Entity for the first feature.

[ ] Create the Abstract Repository interface in the domain layer.

[ ] Establish a standardized Failure class for database error handling.

Phase 3: Data Layer Implementation 💾
[ ] Implement the Repository using the chosen SQL driver.

[ ] Create SQL Migration scripts for initial table creation.

[ ] Verify Row mapping (SQL Result to Dart Entity).