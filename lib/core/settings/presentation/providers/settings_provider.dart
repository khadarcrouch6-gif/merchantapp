import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:merchantapp/core/settings/domain/models/app_settings.dart';

class SettingsNotifier extends StateNotifier<AppSettings> {
  SettingsNotifier() : super(const AppSettings());

  void updateSettings(AppSettings newSettings) {
    state = newSettings;
  }

  void updateShopName(String name) => state = state.copyWith(shopName: name);
  void updateAddress(String address) => state = state.copyWith(address: address);
  void updatePhone(String phone) => state = state.copyWith(phone: phone);
  void updateReceiptFooter(String footer) => state = state.copyWith(receiptFooter: footer);
}

final settingsProvider = StateNotifierProvider<SettingsNotifier, AppSettings>((ref) {
  return SettingsNotifier();
});
