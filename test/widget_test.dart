// 開始画面が表示されることを確認する、簡単な自動テストです。

import 'package:flutter_test/flutter_test.dart';

import 'package:invaders/main.dart';

void main() {
  testWidgets('開始画面にStartボタンが出る', (WidgetTester tester) async {
    await tester.pumpWidget(const InvadersApp());
    await tester.pump();

    expect(find.text('Start Game'), findsOneWidget);
    expect(find.text('得点 0'), findsOneWidget);
  });
}
