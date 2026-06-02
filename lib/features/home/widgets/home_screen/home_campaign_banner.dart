import 'package:flutter/material.dart';
import 'package:yanyana_p/features/home/home_elevation.dart';
import 'package:yanyana_p/features/home/home_typography.dart';
import 'package:yanyana_p/features/home/models/home_dashboard_models.dart';

class HomeCampaignBanner extends StatelessWidget {
  const HomeCampaignBanner({
    super.key,
    required this.campaign,
    required this.onDonate,
  });

  final HomeCampaignPreview campaign;
  final VoidCallback onDonate;

  @override
  Widget build(BuildContext context) {
    final raised = campaign.raised.toStringAsFixed(0);
    final goal = campaign.goal.toStringAsFixed(0);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: HomeElevation.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Öne Çıkan Kampanya', style: HomeTypography.sectionTitle),
          const SizedBox(height: 12),
          Text(campaign.title, style: HomeTypography.cardTitle),
          const SizedBox(height: 10),
          Text(
            '$raised ₺ toplandı / Hedef: $goal ₺',
            style: HomeTypography.caption,
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: campaign.progress,
              minHeight: 8,
              backgroundColor: const Color(0xFFE2E8F0),
              color: const Color(0xFF6366F1),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: onDonate,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF6366F1),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Şimdi Bağış Yap'),
            ),
          ),
        ],
      ),
    );
  }
}
