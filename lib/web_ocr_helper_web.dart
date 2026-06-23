// ignore_for_file: avoid_web_libraries_in_flutter
// ignore_for_file: uri_does_not_exist

import 'dart:js_util' as js_util;

Future<String> readTextFromImage(String dataUrl) async {
  final extractedText = await js_util.promiseToFuture<String>(
    js_util.callMethod(
      js_util.globalThis,
      'readTextFromImage',
      [dataUrl],
    ),
  );
  return extractedText;
}
