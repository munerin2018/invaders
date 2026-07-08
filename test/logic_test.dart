// 当たり判定・得点・難易度（logic.dart）の自動テストです。

import 'package:flutter_test/flutter_test.dart';

import 'package:invaders/game/logic.dart';

void main() {
  group('当たり判定', () {
    test('重なっていれば true', () {
      expect(
        boxesOverlap(const Offset(100, 100), 10, 10, const Offset(104, 100), 10, 10),
        isTrue,
      );
    });
    test('離れていれば false', () {
      expect(
        boxesOverlap(const Offset(0, 0), 10, 10, const Offset(50, 0), 10, 10),
        isFalse,
      );
    });
  });

  group('得点', () {
    test('上の段ほど高得点（rows=4）', () {
      expect(scoreForRow(0, 4), 40);
      expect(scoreForRow(3, 4), 10);
    });
  });

  group('難易度（移動速度）', () {
    test('全員生存なら基本速度', () {
      expect(groupSpeed(30, 24, 24), 30);
    });
    test('減るほど速くなる', () {
      expect(groupSpeed(30, 1, 24) > groupSpeed(30, 24, 24), isTrue);
    });
  });
}
