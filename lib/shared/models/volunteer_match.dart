import 'package:yanyana_p/shared/models/trusted_contact.dart';

/// Result of matching a support request to a volunteer.
class VolunteerMatch {
  final String supportRequestId;
  final String volunteerId;
  final String volunteerName;
  final double score;
  final List<String> reasons;
  final DateTime createdAt;

  const VolunteerMatch({
    required this.supportRequestId,
    required this.volunteerId,
    required this.volunteerName,
    required this.score,
    this.reasons = const [],
    required this.createdAt,
  });

  /// Legacy field for existing callers.
  double get mockScore => score;
}
