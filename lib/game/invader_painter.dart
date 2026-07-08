// =============================================================
// invader_painter.dart
// プレイ領域（敵・自機・弾）を描く部品です。
// 論理座標（World）を CustomPaint の大きさに合わせて拡大して描きます。
// 描画領域は World と同じ縦横比なので倍率は一定です。
// =============================================================

import 'package:flutter/material.dart';

import 'models.dart';

class InvaderPainter extends CustomPainter {
  final List<Invader> invaders;
  final double playerX;
  final List<Bullet> playerBullets;
  final List<Bullet> enemyBullets;

  InvaderPainter({
    required this.invaders,
    required this.playerX,
    required this.playerBullets,
    required this.enemyBullets,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / World.width;

    // 敵（段ごとに色を変えた四角＋目）
    for (final inv in invaders) {
      if (!inv.alive) continue;
      final c = inv.pos * scale;
      final paint = Paint()..color = World.rowColors[inv.row % World.rowColors.length];
      final rect = Rect.fromCenter(
        center: c,
        width: World.invaderW * scale,
        height: World.invaderH * scale,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(4 * scale)),
        paint,
      );
      // 目
      final eye = Paint()..color = Colors.black;
      final r = World.invaderW * 0.08 * scale;
      canvas.drawCircle(c.translate(-6 * scale, -2 * scale), r, eye);
      canvas.drawCircle(c.translate(6 * scale, -2 * scale), r, eye);
    }

    // 自機（水色の台形）
    final px = playerX * scale;
    final py = World.playerY * scale;
    final pw = World.playerW * scale;
    final ph = World.playerH * scale;
    final ship = Path()
      ..moveTo(px, py - ph) // てっぺん
      ..lineTo(px - pw / 2, py + ph / 2)
      ..lineTo(px + pw / 2, py + ph / 2)
      ..close();
    canvas.drawPath(ship, Paint()..color = const Color(0xFF4FC3F7));

    // 自機の弾（黄）
    final pb = Paint()..color = Colors.amber;
    for (final b in playerBullets) {
      _bullet(canvas, b.pos * scale, scale, pb);
    }
    // 敵の弾（赤）
    final eb = Paint()..color = Colors.redAccent;
    for (final b in enemyBullets) {
      _bullet(canvas, b.pos * scale, scale, eb);
    }
  }

  void _bullet(Canvas canvas, Offset c, double scale, Paint paint) {
    final rect = Rect.fromCenter(
      center: c,
      width: World.bulletW * scale,
      height: World.bulletH * scale,
    );
    canvas.drawRect(rect, paint);
  }

  @override
  bool shouldRepaint(covariant InvaderPainter oldDelegate) => true;
}
