import 'package:flutter/material.dart';
import 'package:yanyana_p/features/home/home_elevation.dart';
import 'package:yanyana_p/features/home/home_typography.dart';
import 'package:yanyana_p/features/home/models/home_dashboard_models.dart';

class HomeCommunityMotivationSection extends StatelessWidget {
  const HomeCommunityMotivationSection({
    super.key,
    required this.quote,
    required this.room,
    required this.onOpenRoom,
  });

  final HomeQuotePreview quote;
  final HomeCommunityRoomPreview room;
  final VoidCallback onOpenRoom;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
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
              Text('Günün Sözü', style: HomeTypography.sectionTitle),
              const SizedBox(height: 10),
              Text(
                '"${quote.text}" — ${quote.author}',
                style: HomeTypography.greetingBody.copyWith(
                  fontStyle: FontStyle.italic,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: HomeElevation.card,
          ),
          child: Row(
            children: [
              const Icon(Icons.groups_rounded, color: Color(0xFF6366F1)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  '${room.name} (${room.memberCount} üye)',
                  style: HomeTypography.cardTitle,
                ),
              ),
              FilledButton.tonal(
                onPressed: onOpenRoom,
                child: const Text('Odayı Aç'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
