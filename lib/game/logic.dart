// =============================================================
// logic.dart
// 「当たり判定」と「得点」だけを集めたファイル（純粋ロジック）。
// 画面には触れないので、自動テストもしやすくなっています。
// =============================================================

import 'package:flutter/widgets.dart';

// 2つの長方形（中心＋幅・高さ）が重なっているか
bool boxesOverlap(
  Offset aCenter, double aW, double aH,
  Offset bCenter, double bW, double bH,
) {
  final dx = (aCenter.dx - bCenter.dx).abs();
  final dy = (aCenter.dy - bCenter.dy).abs();
  return dx <= (aW + bW) / 2 && dy <= (aH + bH) / 2;
}

// 段（row）に応じた得点。上の段ほど高得点。
//   rows=4 のとき row0=40, row1=30, row2=20, row3=10
int scoreForRow(int row, int totalRows) => (totalRows - row) * 10;

// 残り敵数に応じた横移動の速さ（少なくなるほど速くなる）。
//   base … 基本速度 / alive … 生存数 / total … 総数
double groupSpeed(double base, int alive, int total) {
  if (total <= 0) return base;
  final ratio = 1 - alive / total; // 0（全員）〜1（ほぼ全滅）
  return base * (1 + ratio * 2.5); // 最大で約3.5倍まで加速
}
