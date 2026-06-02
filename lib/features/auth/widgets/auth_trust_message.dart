import 'package:flutter/material.dart';
import 'package:yanyana_p/core/theme/theme.dart';

class AuthTrustMessage extends StatelessWidget {
  const AuthTrustMessage({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: YanYanaColors.surfaceSoft,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: YanYanaColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.lock_outline_rounded,
            size: 18,
            color: YanYanaColors.primary.withValues(alpha: 0.85),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Bilgilerin güvenli şekilde saklanır ve iznin olmadan paylaşılmaz.',
              style: TextStyle(
                fontSize: 12,
                height: 1.4,
                color: YanYanaColors.textMuted.withValues(alpha: 0.95),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
