import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanyana_p/features/home/main_tabs.dart';

void main() {
  test('MainTabs constants are defined', () {
    expect(MainTabs.home, 0);
    expect(MainTabs.map, 1);
    expect(MainTabs.community, 2);
    expect(MainTabs.guide, 3);
    expect(MainTabs.accessibility, 4);
    expect(MainTabs.profile, 5);
  });

  testWidgets('IndexedStack retains selected tab child', (tester) async {
  var index = MainTabs.home;

    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) {
            return Scaffold(
              body: IndexedStack(
                index: index,
                children: [
                  const Text('Ana', key: Key('tab_home')),
                  const Text('Harita', key: Key('tab_map')),
                ],
              ),
              bottomNavigationBar: BottomNavigationBar(
                currentIndex: index,
                onTap: (i) => setState(() => index = i),
                items: const [
                  BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Ana'),
                  BottomNavigationBarItem(icon: Icon(Icons.map), label: 'Harita'),
                ],
              ),
            );
          },
        ),
      ),
    );

    expect(find.byKey(const Key('tab_home')), findsOneWidget);
    await tester.tap(find.text('Harita'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tab_map')), findsOneWidget);
  });
}
