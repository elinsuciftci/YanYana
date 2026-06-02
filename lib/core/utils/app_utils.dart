/// Shared helpers (formatting, validators). Add utilities here as the app grows.
class AppUtils {
  AppUtils._();

  static final RegExp _email = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );

  static final RegExp _uppercase = RegExp(r'[A-Z]');
  static final RegExp _symbol = RegExp(r'[!@#$%^&*(),.?":{}|<>_\-+=\[\]\\;/`~]');
  static final RegExp _digit = RegExp(r'[0-9]');
  static final RegExp _phone = RegExp(r'^\+?[0-9\s()-]{10,}$');

  static bool hasUppercase(String value) => _uppercase.hasMatch(value);
  static bool hasSymbol(String value) => _symbol.hasMatch(value);
  static bool hasDigit(String value) => _digit.hasMatch(value);

  /// Lightweight RFC-style email check (sufficient for client-side UX).
  static bool isValidEmail(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return false;
    return _email.hasMatch(v);
  }

  static String? validateEmailField(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'E-posta boş bırakılamaz';
    }
    if (!isValidEmail(value)) {
      return 'Geçerli bir e-posta adresi girin';
    }
    return null;
  }

  static String? validateLoginPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Şifre boş bırakılamaz';
    }
    if (value.length < 8) {
      return 'Şifre en az 8 karakter olmalı';
    }
    return null;
  }

  /// Registration password: min 8 chars, uppercase, symbol, digit.
  static String? validateRegisterPassword(String? value) {
    final base = validateLoginPassword(value);
    if (base != null) return base;
    if (!_uppercase.hasMatch(value!)) {
      return 'Şifre en az bir büyük harf içermelidir';
    }
    if (!_symbol.hasMatch(value)) {
      return 'Şifre en az bir sembol içermelidir (!@#\$ vb.)';
    }
    if (!_digit.hasMatch(value)) {
      return 'Şifre en az bir rakam içermelidir';
    }
    return null;
  }

  static String? validateBusinessName(String? value) {
    final v = value?.trim() ?? '';
    if (v.length < 2) {
      return 'Lütfen geçerli bir işletme adı girin.';
    }
    return null;
  }

  static String? validateBusinessOwner(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'İşletme sahibi adı boş bırakılamaz';
    }
    return null;
  }

  static String? validateBusinessAddress(String? value) {
    final v = value?.trim() ?? '';
    if (v.length < 10) {
      return 'Lütfen daha açıklayıcı bir adres girin.';
    }
    return null;
  }

  static String? validateBusinessPhone(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) {
      return 'İletişim numarası boş bırakılamaz';
    }
    if (!_phone.hasMatch(v)) {
      return 'Lütfen geçerli bir telefon numarası girin.';
    }
    return null;
  }
}
