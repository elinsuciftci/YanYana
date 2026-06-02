import 'package:yanyana_p/shared/models/support_request.dart';
import 'package:yanyana_p/shared/models/volunteer_match.dart';

class _VolunteerCandidate {
  const _VolunteerCandidate({
    required this.id,
    required this.name,
    required this.distanceKm,
    required this.skillMatch,
    required this.availability,
    required this.trustRating,
    required this.responseMinutes,
  });

  final String id;
  final String name;
  final double distanceKm;
  final double skillMatch;
  final double availability;
  final double trustRating;
  final double responseMinutes;
}

/// Scoring-based volunteer selection (seed data; ready for Firestore-backed data).
class MatchingEngine {
  const MatchingEngine();

  static const List<_VolunteerCandidate> _seedPool = [
    _VolunteerCandidate(
      id: 'vol_ali',
      name: 'Ali Demir',
      distanceKm: 1.2,
      skillMatch: 0.92,
      availability: 0.95,
      trustRating: 0.88,
      responseMinutes: 4,
    ),
    _VolunteerCandidate(
      id: 'vol_zeynep',
      name: 'Zeynep Kaya',
      distanceKm: 2.4,
      skillMatch: 0.9,
      availability: 0.85,
      trustRating: 0.91,
      responseMinutes: 6,
    ),
    _VolunteerCandidate(
      id: 'vol_ece',
      name: 'Ece Yıldız',
      distanceKm: 0.8,
      skillMatch: 0.87,
      availability: 0.9,
      trustRating: 0.86,
      responseMinutes: 3,
    ),
    _VolunteerCandidate(
      id: 'vol_elif',
      name: 'Elif Çetin',
      distanceKm: 3.1,
      skillMatch: 0.84,
      availability: 0.8,
      trustRating: 0.9,
      responseMinutes: 8,
    ),
  ];

  double _distanceScore(double km) =>
      (1 - (km / 5).clamp(0.0, 1.0)).clamp(0.0, 1.0);

  double _responseScore(double minutes) =>
      (1 - (minutes / 15).clamp(0.0, 1.0)).clamp(0.0, 1.0);

  double _scoreCandidate(_VolunteerCandidate c, String requestType) {
    var skill = c.skillMatch;
    final type = requestType.toLowerCase();
    if (type.contains('ulaşım')) skill = c.id == 'vol_ali' ? 0.95 : skill * 0.9;
    if (type.contains('okuma')) skill = c.id == 'vol_zeynep' ? 0.96 : skill * 0.9;
    if (type.contains('acil')) skill = c.id == 'vol_ece' ? 0.94 : skill * 0.88;

    return _distanceScore(c.distanceKm) * 0.35 +
        skill * 0.25 +
        c.availability * 0.20 +
        c.trustRating * 0.10 +
        _responseScore(c.responseMinutes) * 0.10;
  }

  List<String> _reasonsFor(_VolunteerCandidate c) {
    return [
      '${c.distanceKm.toStringAsFixed(1)} km uzaklıkta',
      'İlgili destek türünde uygun beceriye sahip',
      c.availability >= 0.85 ? 'Şu anda müsait' : 'Kısa süre içinde müsait olabilir',
      'Ortalama yanıt süresi ${c.responseMinutes.toInt()} dk',
    ];
  }

  VolunteerMatch matchVolunteer(SupportRequest request) {
    _VolunteerCandidate? best;
    var bestScore = -1.0;

    for (final c in _seedPool) {
      final s = _scoreCandidate(c, request.requestType);
      if (s > bestScore) {
        bestScore = s;
        best = c;
      }
    }

    best ??= _seedPool.first;
    return VolunteerMatch(
      supportRequestId: request.id,
      volunteerId: best.id,
      volunteerName: best.name,
      score: bestScore,
      reasons: _reasonsFor(best),
      createdAt: DateTime.now(),
    );
  }

  String findBestVolunteer(SupportRequest request) =>
      matchVolunteer(request).volunteerName;

  VolunteerMatch buildVolunteerMatch(SupportRequest request) =>
      matchVolunteer(request);
}
