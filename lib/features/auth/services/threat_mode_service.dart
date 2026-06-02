/// Gizli tehdit modu — yalnızca login akışından tetiklenir; arayüzde ipucu yok.
class ThreatModeService {
  ThreatModeService._();

  static final ThreatModeService instance = ThreatModeService._();

  /// Örnek tehdit PIN'i (production'da güvenli depolamaya taşınabilir).
  static const String duressPin = '9999';

  bool _isUnderThreat = false;

  bool get isUnderThreat => _isUnderThreat;

  static bool isDuressPassword(String password) => password == duressPin;

  void activate() => _isUnderThreat = true;

  void deactivate() => _isUnderThreat = false;
}
