import 'package:flutter_test/flutter_test.dart';

/// Mirrors HomePage SOS busy-lock behavior.
class HomeSosController {
  bool isSosBusy = false;
  int triggerCount = 0;
  String? lastError;

  Future<void> triggerSos({
    required bool emailVerified,
    required bool confirmed,
  }) async {
    if (isSosBusy) return;
    if (!emailVerified) {
      lastError = 'E-posta doğrulanmalı';
      return;
    }
    if (!confirmed) return;

    isSosBusy = true;
    try {
      triggerCount++;
      await Future<void>.delayed(const Duration(milliseconds: 50));
    } finally {
      isSosBusy = false;
    }
  }
}

void main() {
  test('SOS busy lock ignores duplicate taps', () async {
    final ctrl = HomeSosController();

    final first = ctrl.triggerSos(emailVerified: true, confirmed: true);
    expect(ctrl.isSosBusy, isTrue);

    await ctrl.triggerSos(emailVerified: true, confirmed: true);
    await first;

    expect(ctrl.triggerCount, 1);
    expect(ctrl.isSosBusy, isFalse);
  });

  test('SOS blocked when email not verified', () async {
    final ctrl = HomeSosController();
    await ctrl.triggerSos(emailVerified: false, confirmed: true);
    expect(ctrl.triggerCount, 0);
    expect(ctrl.lastError, isNotNull);
  });
}
