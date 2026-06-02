import 'package:shared_preferences/shared_preferences.dart';

/// Stores recently used login emails on-device only (no server enumeration).
class RecentAccountsService {
  RecentAccountsService._();

  static final RecentAccountsService instance = RecentAccountsService._();

  static const String _key = 'recent_login_emails';
  static const int _maxAccounts = 5;

  SharedPreferences? _prefs;

  Future<void> _init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  Future<List<String>> getRecentEmails() async {
    await _init();
    return _prefs!.getStringList(_key) ?? [];
  }

  /// Prefix filter; [minLength] defaults to 2 (login uses 1).
  Future<List<String>> filterByPrefix(
    String rawPrefix, {
    int minLength = 2,
  }) async {
    final prefix = rawPrefix.trim().toLowerCase();
    if (prefix.length < minLength) return [];

    final recent = await getRecentEmails();
    return recent
        .where((e) => e.toLowerCase().startsWith(prefix))
        .take(8)
        .toList();
  }

  Future<void> saveEmail(String rawEmail) async {
    final email = rawEmail.trim().toLowerCase();
    if (email.isEmpty) return;

    await _init();
    final list = _prefs!.getStringList(_key) ?? [];
    list.removeWhere((e) => e.toLowerCase() == email);
    list.insert(0, email);
    if (list.length > _maxAccounts) {
      list.removeRange(_maxAccounts, list.length);
    }
    await _prefs!.setStringList(_key, list);
  }
}
