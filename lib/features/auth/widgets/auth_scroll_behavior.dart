import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

/// Giriş/kayıt formlarında kaydırma çubuğu göstermez (özellikle web).
class AuthScrollBehavior extends MaterialScrollBehavior {
  const AuthScrollBehavior();

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    return child;
  }

  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.stylus,
        PointerDeviceKind.trackpad,
      };
}
