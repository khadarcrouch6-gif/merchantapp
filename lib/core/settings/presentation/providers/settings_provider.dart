import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:merchantapp/core/settings/domain/models/app_settings.dart';

class SettingsNotifier extends StateNotifier<AppSettings> {
  final Box _box;
  static const _settingsKey = 'app_settings';

  SettingsNotifier(this._box) : super(_loadSettings(_box));

  static AppSettings _loadSettings(Box box) {
    final data = box.get(_settingsKey);
    if (data != null) {
      return data as AppSettings;
    }
    return const AppSettings();
  }

  void updateSettings(AppSettings newSettings) {
    state = newSettings;
    _box.put(_settingsKey, newSettings);
  }

  void updateShopName(String name) => updateSettings(state.copyWith(shopName: name));
  void updateAddress(String address) => updateSettings(state.copyWith(address: address));
  void updatePhone(String phone) => updateSettings(state.copyWith(phone: phone));
  void updateReceiptFooter(String footer) => updateSettings(state.copyWith(receiptFooter: footer));
}

final settingsProvider = StateNotifierProvider<SettingsNotifier, AppSettings>((ref) {
  final box = Hive.box('settings');
  return SettingsNotifier(box);
});
