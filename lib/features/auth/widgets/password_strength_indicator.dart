import 'package:flutter/material.dart';
import 'package:yanyana_p/core/theme/theme.dart';
import 'package:yanyana_p/core/utils/password_strength.dart';

class PasswordStrengthIndicator extends StatelessWidget {
  const PasswordStrengthIndicator({
    super.key,
    required this.strength,
    this.passwordsMatch,
  });

  final PasswordStrength strength;

  /// Kayıt: şifre tekrar alanı doldurulduğunda eşleşme satırı.
  final bool? passwordsMatch;

  Color get _barColor {
    switch (strength.level) {
      case PasswordStrengthLevel.weak:
        return YanYanaColors.sos;
      case PasswordStrengthLevel.medium:
        return const Color(0xFFF59E0B);
      case PasswordStrengthLevel.strong:
        return YanYanaColors.secondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Şifre gücü: ${strength.labelTurkish}',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: YanYanaColors.textDark,
              ),
            ),
            const Spacer(),
            SizedBox(
              width: 72,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: strength.level == PasswordStrengthLevel.weak
                      ? 0.33
                      : strength.level == PasswordStrengthLevel.medium
                          ? 0.66
                          : 1,
                  minHeight: 6,
                  backgroundColor: YanYanaColors.border,
                  color: _barColor,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        _RuleRow(
          ok: strength.hasMinLength,
          label: 'En az 8 karakter',
        ),
        _RuleRow(ok: strength.hasUppercase, label: 'Bir büyük harf'),
        _RuleRow(ok: strength.hasSymbol, label: 'Bir sembol'),
        _RuleRow(ok: strength.hasDigit, label: 'Bir rakam'),
        if (passwordsMatch != null)
          _RuleRow(
            ok: passwordsMatch!,
            label: 'Şifreler eşleşiyor',
          ),
      ],
    );
  }
}

class _RuleRow extends StatelessWidget {
  const _RuleRow({required this.ok, required this.label});

  final bool ok;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(
            ok ? Icons.check_circle_rounded : Icons.close_rounded,
            size: 16,
            color: ok
                ? YanYanaColors.secondary
                : YanYanaColors.textMuted.withValues(alpha: 0.7),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: ok ? YanYanaColors.textDark : YanYanaColors.textMuted,
              fontWeight: ok ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
