import 'package:flutter/material.dart';
import 'package:yanyana_p/features/home/home_elevation.dart';
import 'package:yanyana_p/features/home/home_typography.dart';
import 'package:yanyana_p/shared/models/accessible_place.dart';

class HomeNearbyPlacesSection extends StatelessWidget {
  const HomeNearbyPlacesSection({
    super.key,
    required this.places,
    required this.onSeeAll,
    required this.onPlaceTap,
  });

  final List<AccessiblePlace> places;
  final VoidCallback onSeeAll;
  final void Function(AccessiblePlace place) onPlaceTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Yakındaki Erişilebilir Mekanlar',
                style: HomeTypography.sectionTitle,
              ),
            ),
            TextButton(
              onPressed: onSeeAll,
              child: const Text('Tümünü Gör'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (places.isEmpty)
          _EmptyPlacesCard(onSeeAll: onSeeAll)
        else
          SizedBox(
            height: 148,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: places.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, i) {
                final p = places[i];
                return _PlaceCard(place: p, onTap: () => onPlaceTap(p));
              },
            ),
          ),
      ],
    );
  }
}

class _EmptyPlacesCard extends StatelessWidget {
  const _EmptyPlacesCard({required this.onSeeAll});

  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: HomeElevation.tile,
      ),
      child: Column(
        children: [
          Text(
            'Yakında kayıtlı mekan bulunamadı.',
            style: HomeTypography.caption,
          ),
          TextButton(onPressed: onSeeAll, child: const Text('Haritada ara')),
        ],
      ),
    );
  }
}

class _PlaceCard extends StatelessWidget {
  const _PlaceCard({required this.place, required this.onTap});

  final AccessiblePlace place;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final rating = place.rating.toStringAsFixed(1);
    final tag = place.tags.isNotEmpty
        ? place.tags.first
        : (place.wheelchairAccessible ? 'Tekerlekli Sandalye' : 'Erişilebilir');

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      elevation: 0,
      shadowColor: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Ink(
          width: 200,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            boxShadow: HomeElevation.tile,
            color: Colors.white,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                place.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: HomeTypography.cardTitle,
              ),
              const SizedBox(height: 4),
              Text(
                '${place.category} • ⭐ $rating',
                style: HomeTypography.caption,
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFEDE9FE),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  tag,
                  style: HomeTypography.caption.copyWith(
                    color: const Color(0xFF8B5CF6),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
