import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yanyana_p/core/services/recent_accounts_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('RecentAccountsService', () {
    test('filters from 1 char when minLength is 1', () async {
      await RecentAccountsService.instance.saveEmail('alice@test.com');
      final result = await RecentAccountsService.instance.filterByPrefix(
        'a',
        minLength: 1,
      );
      expect(result, contains('alice@test.com'));
    });

    test('filters saved emails by prefix', () async {
      await RecentAccountsService.instance.saveEmail('alice@test.com');
      await RecentAccountsService.instance.saveEmail('bob@test.com');

      final result =
          await RecentAccountsService.instance.filterByPrefix('al');
      expect(result, equals(['alice@test.com']));
    });

    test('keeps most recent emails first and deduplicates', () async {
      await RecentAccountsService.instance.saveEmail('first@test.com');
      await RecentAccountsService.instance.saveEmail('second@test.com');
      await RecentAccountsService.instance.saveEmail('first@test.com');

      final recent = await RecentAccountsService.instance.getRecentEmails();
      expect(recent.first, 'first@test.com');
      expect(recent.where((e) => e == 'first@test.com').length, 1);
    });
  });
}
