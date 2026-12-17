import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:posthog_flutter/src/posthog_event.dart';
import 'package:posthog_flutter/src/utils/before_send.dart';

/// Runs [callback] as the only beforeSend callback on a `checkout completed`
/// event and returns the result with the lines it printed.
(PostHogEvent?, List<String>) _runThrowing(
  PostHogEvent? Function(PostHogEvent) callback,
) {
  final lines = <String>[];
  final result = runZoned(
    () =>
        applyBeforeSend([callback], PostHogEvent(event: 'checkout completed')),
    zoneSpecification: ZoneSpecification(
      print: (self, parent, zone, line) => lines.add(line),
    ),
  );
  return (result, lines);
}

void main() {
  group('applyBeforeSend', () {
    test(
        'logs a throwing callback by event name and exception type, '
        'without the exception message', () {
      final (result, lines) = _runThrowing(
        (event) => throw StateError('card 4242 4242 4242 4242'),
      );

      expect(result, isNull);
      expect(lines, hasLength(1));
      expect(lines.single, contains('checkout completed'));
      expect(lines.single, contains('StateError'));
      expect(lines.single, isNot(contains('4242')));
    });

    test('logs a thrown string by its type, without its text', () {
      final (result, lines) = _runThrowing(
        (event) => throw 'card 4242 4242 4242 4242',
      );

      expect(result, isNull);
      expect(lines, hasLength(1));
      expect(lines.single, contains('checkout completed'));
      expect(lines.single, contains('String'));
      expect(lines.single, isNot(contains('4242')));
    });
  });
}
