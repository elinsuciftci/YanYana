import 'package:flutter/material.dart';
import 'package:yanyana_p/core/services/auth_service.dart';
import 'package:yanyana_p/core/theme/theme.dart';

/// Kayıt hesap türü seçimi — mevcut [RegisterIntent] değerleriyle uyumlu.
class AccountTypeSelector extends StatelessWidget {
  const AccountTypeSelector({
    super.key,
    required this.selected,
    required this.onChanged,
    this.enabled = true,
  });

  final String selected;
  final ValueChanged<String> onChanged;
  final bool enabled;

  static const _options = <_AccountOption>[
    _AccountOption(
      intent: RegisterIntent.disabledUser,
      title: 'Engelli Kullanıcı',
      description:
          'Destek talebi oluşturabilir, erişilebilir mekanları görebilir.',
      icon: Icons.accessibility_new_rounded,
      color: YanYanaColors.primary,
    ),
    _AccountOption(
      intent: RegisterIntent.business,
      title: 'İşletme',
      description:
          'Mekanını erişilebilirlik açısından sisteme ekleyebilir.',
      icon: Icons.storefront_rounded,
      color: YanYanaColors.sos,
    ),
    _AccountOption(
      intent: RegisterIntent.volunteerApply,
      title: 'Gönüllü',
      description: 'Destek taleplerine yardımcı olmak için başvuru yapar.',
      icon: Icons.volunteer_activism_rounded,
      color: YanYanaColors.secondary,
    ),
    _AccountOption(
      intent: RegisterIntent.regularUser,
      title: 'Normal Kullanıcı',
      description: 'Topluluk ve rehber içeriklerinden yararlanır.',
      icon: Icons.person_outline_rounded,
      color: YanYanaColors.accentPurple,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Hesap türü',
          style: TextStyle(
            color: YanYanaColors.textMuted,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        ..._options.map(
          (o) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _AccountTypeCard(
              option: o,
              selected: selected == o.intent,
              onTap: enabled ? () => onChanged(o.intent) : null,
            ),
          ),
        ),
      ],
    );
  }
}

class _AccountOption {
  const _AccountOption({
    required this.intent,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
  });

  final String intent;
  final String title;
  final String description;
  final IconData icon;
  final Color color;
}

class _AccountTypeCard extends StatelessWidget {
  const _AccountTypeCard({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final _AccountOption option;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = option.color;
    return Semantics(
      button: true,
      selected: selected,
      label: '${option.title}. ${option.description}',
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: selected ? color : YanYanaColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? Colors.transparent : YanYanaColors.border,
              width: selected ? 0 : 1,
            ),
            boxShadow: selected ? YanYanaShadows.soft : null,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: selected
                      ? Colors.white.withValues(alpha: 0.22)
                      : color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  option.icon,
                  color: selected ? Colors.white : color,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      option.title,
                      style: TextStyle(
                        color: selected
                            ? Colors.white
                            : YanYanaColors.textDark,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      option.description,
                      style: TextStyle(
                        color: selected
                            ? Colors.white.withValues(alpha: 0.92)
                            : YanYanaColors.textMuted,
                        fontSize: 12,
                        height: 1.35,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              if (selected)
                const Padding(
                  padding: EdgeInsets.only(left: 6),
                  child: Icon(
                    Icons.check_circle_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
