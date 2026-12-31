import 'package:shared_preferences/shared_preferences.dart';

enum SignInRole { customer, worker }

/// Customers and workers both sign in with a phone OTP, so the app remembers
/// which login screen was used.
class SignInRoleStore {
  static const _key = 'signInRole';

  static Future<void> save(SignInRole role) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_key, role.name);
  }

  static Future<SignInRole> read() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getString(_key) == SignInRole.worker.name
        ? SignInRole.worker
        : SignInRole.customer;
  }
}
