import 'package:shared_preferences/shared_preferences.dart';

class WalletService {
  static const String key = "user_wallet_balance";

  static Future<double> loadBalance() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(key) ?? 0;
  }

  static Future<void> saveBalance(double balance) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(key, balance);
  }

  static Future<void> addBalance(double amount) async {
    double current = await loadBalance();
    await saveBalance(current + amount);
  }

  static Future<bool> deductBalance(double amount) async {
    double current = await loadBalance();
    if (current >= amount) {
      await saveBalance(current - amount);
      return true;
    }
    return false;
  }
}
