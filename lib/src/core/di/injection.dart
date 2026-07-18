/// Dependency Injection setup using get_it
library;

import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../data/crm/datasources/crm_remote_datasource.dart';
import '../../data/marketing/datasources/marketing_remote_datasource.dart';
import '../../data/survey/datasources/survey_remote_datasource.dart';
import '../../domain/crm/repositories/crm_repository.dart';
import '../../domain/marketing/repositories/marketing_repository.dart';
import '../../domain/inventory/repositories/inventory_repository.dart';
import '../../domain/finance/repositories/finance_repository.dart';
import '../../domain/auth/repositories/auth_repository.dart';
import '../../data/auth/repositories/mock_auth_repository_impl.dart';

import '../database/app_database.dart';
import '../../data/inventory/repositories/inventory_repository_impl.dart';
import '../../data/finance/repositories/finance_repository_impl.dart';

import '../../data/inventory/datasources/inventory_remote_datasource.dart';
import '../../data/finance/datasources/finance_remote_datasource.dart';
import '../../data/operations/datasources/spk_remote_datasource.dart';
import '../../data/survey/repositories/survey_repository_impl.dart';
import '../../data/operations/repositories/spk_repository_impl.dart';
import '../../data/marketing/repositories/marketing_repository_impl.dart';
import '../../data/crm/repositories/crm_repository_impl.dart';
import '../../domain/operations/repositories/spk_repository.dart';
import '../../domain/survey/repositories/survey_repository.dart';
import '../network/supabase_client.dart';

/// Global service locator instance
final GetIt sl = GetIt.instance;

/// Initialize all dependencies
/// Must be called at app startup
Future<void> initializeDependencies() async {
  // ==================== Core ====================
  // Supabase
  sl.registerLazySingleton(() => Supabase.instance.client);

  // Drift Database
  sl.registerLazySingleton(() => AppDatabase());

  // ==================== Data Sources ====================
  sl.registerLazySingleton<SurveyRemoteDataSource>(
    () => SurveyRemoteDataSourceImpl(client: SupabaseClientWrapper.client),
  );
  sl.registerLazySingleton<CrmRemoteDataSource>(
    () => CrmRemoteDataSourceImpl(client: sl()),
  );
  sl.registerLazySingleton<MarketingRemoteDataSource>(
    () => MarketingRemoteDataSourceImpl(client: sl()),
  );
  sl.registerLazySingleton<SpkRemoteDataSource>(
    () => SpkRemoteDataSourceImpl(client: sl()),
  );

  sl.registerLazySingleton<InventoryRemoteDataSource>(
    () => InventoryRemoteDataSourceImpl(client: sl()),
  );
  sl.registerLazySingleton<FinanceRemoteDataSource>(
    () => FinanceRemoteDataSourceImpl(client: sl()),
  );

  // ==================== Repositories ====================
  sl.registerLazySingleton<SurveyRepository>(
    () => SurveyRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<CrmRepository>(
    () => CrmRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<MarketingRepository>(
    () => MarketingRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<SpkRepository>(
    () => SpkRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<InventoryRepository>(
    () => InventoryRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<FinanceRepository>(
    () => FinanceRepositoryImpl(remoteDataSource: sl()),
  );

  // ==================== Auth (Mock) ====================
  sl.registerLazySingleton<AuthRepository>(() => MockAuthRepositoryImpl());
}
