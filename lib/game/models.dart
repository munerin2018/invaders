// =============================================================
// models.dart
// スペースインベーダーで使うデータの形と、ゲーム世界の固定値です。
// 当たり判定は logic.dart、画面は game_screen.dart に分けています。
// =============================================================

import 'package:flutter/material.dart';

// ゲームの進行段階
//   ready    … 開始前
//   playing  … プレイ中
//   win      … 全滅させてクリア
//   gameOver … やられた／侵入された
enum GameState { ready, playing, win, gameOver }

// 敵（インベーダー）
//   pos   … 位置
//   alive … 生存
//   row   … 何段目か（得点に使う）
class Invader {
  Offset pos;
  bool alive;
  final int row;

  Invader({required this.pos, required this.row, this.alive = true});
}

// 弾（自機・敵の両方で使う）
class Bullet {
  Offset pos;
  Bullet(this.pos);
}

// ゲーム世界の大きさ・各種パラメータ（画面サイズに依存しない論理座標）
class World {
  static const double width = 400;
  static const double height = 460;

  // 敵の隊列
  static const int cols = 6;
  static const int rows = 4;
  static const double invaderW = 26;
  static const double invaderH = 18;
  static const double spacingX = 46;
  static const double spacingY = 34;
  static const double startX = 50;
  static const double startY = 50;
  static const double edgeMargin = 8; // 端で折り返す余白
  static const double dropStep = 16; // 端で下がる量
  static const double baseSpeed = 34; // 横移動の基本速度

  // 自機
  static const double playerY = 430;
  static const double playerW = 34;
  static const double playerH = 14;
  static const double playerSpeed = 280;

  // 弾
  static const double bulletW = 4;
  static const double bulletH = 12;
  static const double playerBulletSpeed = 470; // 上向き
  static const double enemyBulletSpeed = 210; // 下向き
  static const double enemyFirePerSec = 0.8; // 敵が撃つ頻度

  static const int startLives = 3;

  // 敵の色（段ごと）
  static const List<Color> rowColors = [
    Color(0xFFE57373),
    Color(0xFFFFB74D),
    Color(0xFF81C784),
    Color(0xFF64B5F6),
  ];
}
