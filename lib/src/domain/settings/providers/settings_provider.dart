import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../data/settings/repositories/settings_repository_impl.dart';
import '../repositories/settings_repository.dart';

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SettingsRepositoryImpl(supabaseClient: Supabase.instance.client);
});

final basePriceProvider =
    StateNotifierProvider<BasePriceNotifier, AsyncValue<double>>((ref) {
      final repository = ref.watch(settingsRepositoryProvider);
      return BasePriceNotifier(repository);
    });

class BasePriceNotifier extends StateNotifier<AsyncValue<double>> {
  final SettingsRepository _repository;

  BasePriceNotifier(this._repository) : super(const AsyncValue.loading()) {
    fetchBasePrice();
  }

  Future<void> fetchBasePrice() async {
    state = const AsyncValue.loading();
    final result = await _repository.getSetting('base_price_per_sqm');
    result.fold(
      (failure) {
        // If not found or error, default to 0
        state = const AsyncValue.data(0.0);
      },
      (setting) {
        final price = double.tryParse(setting.value) ?? 0.0;
        state = AsyncValue.data(price);
      },
    );
  }

  Future<bool> updateBasePrice(double newPrice) async {
    state = const AsyncValue.loading();
    final result = await _repository.updateSetting(
      'base_price_per_sqm',
      newPrice.toString(),
    );

    return result.fold(
      (failure) {
        fetchBasePrice(); // Revert back
        return false;
      },
      (setting) {
        final price = double.tryParse(setting.value) ?? 0.0;
        state = AsyncValue.data(price);
        return true;
      },
    );
  }
}
