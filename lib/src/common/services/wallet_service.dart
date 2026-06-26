import 'package:flutter/foundation.dart';
import 'package:gb_lottery/src/common/common.dart';
import 'package:gb_lottery/src/common/repos/api_repository.dart';
import 'package:gb_lottery/src/common/services/services_locator.dart';
import 'package:shared_preferences/shared_preferences.dart';

class WalletService extends ChangeNotifier {
  final SharedPreferences _prefs;
  static const String _balanceKey = 'wallet_balance';
  double _currentBalance = 0.0;

  WalletService(this._prefs) {
    _currentBalance = _prefs.getDouble(_balanceKey) ?? 0.0;
  }

  double getBalance() {
    return _currentBalance;
  }

  Future<void> setBalance(double amount) async {
     debugPrint("🔥 WALLET UPDATED UI: $amount"); // ADD THIS
    _currentBalance = amount;
    await _prefs.setDouble(_balanceKey, amount);
    notifyListeners();
  }

  ///Fetch live balance from server
  Future<void> refreshBalance() async {
    try {
      final api = getIt<ApiRepository>();
      final response = await api.getRequest(
       Constants.api.getWalletDetails,
      );

      if (response != null && response['success'] == true) {
        final data = response['data'];
        final balanceStr = data['depositBalance'] ?? "0";
        final double balance = double.tryParse(balanceStr.toString()) ?? 0.0;
        await setBalance(balance);
      }
      else{
        debugPrint("🔴 API response not success: $response");
      }
    } catch (e) {
      debugPrint("WalletService::refreshBalance::Error: $e");
    }
  }

  Future<bool> deductAmount(double amount) async {
    final current = getBalance();
    if (current >= amount) {
      // Optimistic update
      await setBalance(current - amount);
      return true;
    }
    return false;
  }
}
