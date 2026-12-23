import 'package:checks/checks.dart';
import 'package:flutter_checks/flutter_checks.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:zulip/widgets/counter_badge.dart';

import '../example_data.dart' as eg;
import '../flutter_checks.dart';
import '../model/binding.dart';
import 'test_app.dart';

void main() {
  TestZulipBinding.ensureInitialized();

  group('CounterBadge', () {
    Future<void> prepare(WidgetTester tester, {
      required Widget child,
    }) async {
      addTearDown(testBinding.reset);
      await testBinding.globalStore.add(eg.selfAccount, eg.initialSnapshot());
      await tester.pumpWidget(TestZulipApp(
        accountId: eg.selfAccount.id,
        child: child));
      await tester.pump();
      await tester.pump();
    }

    testWidgets('smoke test; no crash', (tester) async {
      await prepare(tester,
        child: CounterBadge(
          kind: CounterBadgeKind.unread,
          count: 1));
      tester.widget(find.text("1"));
    });

    testWidgets('unread count is white on coral', (tester) async {
      await prepare(tester,
        child: CounterBadge(
          kind: CounterBadgeKind.unread,
          count: 1));
      final box = tester.widget<DecoratedBox>(find.byType(DecoratedBox));
      check((box.decoration as BoxDecoration).color).isNotNull()
        .isSameColorAs(const Color(0xffce3922));
      check(tester.widget<Text>(find.text('1'))).style.isNotNull()
        .color.isNotNull().isSameColorAs(const Color(0xffffffff));
    });
  });
}
