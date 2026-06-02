import 'package:yanyana_p/core/utils/app_utils.dart';

enum PasswordStrengthLevel { weak, medium, strong }

class PasswordStrength {
  const PasswordStrength({
    required this.level,
    required this.hasMinLength,
    required this.hasUppercase,
    required this.hasSymbol,
    required this.hasDigit,
  });

  final PasswordStrengthLevel level;
  final bool hasMinLength;
  final bool hasUppercase;
  final bool hasSymbol;
  final bool hasDigit;

  String get labelTurkish {
    switch (level) {
      case PasswordStrengthLevel.weak:
        return 'Zayıf';
      case PasswordStrengthLevel.medium:
        return 'Orta';
      case PasswordStrengthLevel.strong:
        return 'Güçlü';
    }
  }

  static PasswordStrength evaluate(String password) {
    final hasMinLength = password.length >= 8;
    final hasUppercase = AppUtils.hasUppercase(password);
    final hasSymbol = AppUtils.hasSymbol(password);
    final hasDigit = AppUtils.hasDigit(password);

    final score = [
      hasMinLength,
      hasUppercase,
      hasSymbol,
      hasDigit,
    ].where((e) => e).length;

    final level = score <= 2
        ? PasswordStrengthLevel.weak
        : score == 3
            ? PasswordStrengthLevel.medium
            : PasswordStrengthLevel.strong;

    return PasswordStrength(
      level: level,
      hasMinLength: hasMinLength,
      hasUppercase: hasUppercase,
      hasSymbol: hasSymbol,
      hasDigit: hasDigit,
    );
  }
}
