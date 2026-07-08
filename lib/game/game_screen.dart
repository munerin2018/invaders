// =============================================================
// game_screen.dart
// スペースインベーダーの本体。表示と進行（ready→playing→win/gameOver）。
//
// ・自機を ← → / ドラッグ で動かし、スペース / タップ で発射
// ・敵は隊列で左右に動き、端で1段下がって反転（残り少なくなると加速）
// ・自機の弾で敵を破壊、敵の弾は回避。全滅でクリア
// ・敵にやられる／敵が最下段に到達でゲームオーバー
// 当たり判定・得点は logic.dart に分けています。
// =============================================================

import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/scheduler.dart';

import 'invader_painter.dart';
import 'logic.dart';
import 'models.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  Duration _lastTick = Duration.zero;
  final FocusNode _focusNode = FocusNode();
  final Random _random = Random();

  GameState _state = GameState.ready;

  final List<Invader> _invaders = [];
  double _playerX = World.width / 2;
  final List<Bullet> _playerBullets = [];
  final List<Bullet> _enemyBullets = [];

  int _dir = 1; // 敵の進行方向（1=右, -1=左）
  int _score = 0;
  int _lives = World.startLives;
  int _totalInvaders = World.cols * World.rows;
  double _keyDir = 0;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick)..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _startGame() {
    _invaders.clear();
    for (int r = 0; r < World.rows; r++) {
      for (int c = 0; c < World.cols; c++) {
        _invaders.add(Invader(
          pos: Offset(
            World.startX + c * World.spacingX,
            World.startY + r * World.spacingY,
          ),
          row: r,
        ));
      }
    }
    setState(() {
      _playerX = World.width / 2;
      _playerBullets.clear();
      _enemyBullets.clear();
      _dir = 1;
      _score = 0;
      _lives = World.startLives;
      _totalInvaders = _invaders.length;
      _keyDir = 0;
      _state = GameState.playing;
    });
  }

  int get _aliveCount => _invaders.where((i) => i.alive).length;

  // ===========================================================
  // メインループ
  // ===========================================================
  void _onTick(Duration elapsed) {
    final dt = (elapsed - _lastTick).inMicroseconds / 1e6;
    _lastTick = elapsed;

    if (_state != GameState.playing) return;
    if (dt <= 0 || dt > 0.05) return;

    _movePlayer(dt);
    _moveInvaders(dt);
    _moveBullets(dt);
    _enemyFire(dt);
    _handleCollisions();
    _checkEndConditions();

    setState(() {});
  }

  void _movePlayer(double dt) {
    if (_keyDir != 0) {
      _playerX = _clampX(_playerX + _keyDir * World.playerSpeed * dt);
    }
  }

  double _clampX(double x) =>
      x.clamp(World.playerW / 2, World.width - World.playerW / 2);

  // 敵の隊列移動（端に来たら反転して1段下がる）
  void _moveInvaders(double dt) {
    final speed = groupSpeed(World.baseSpeed, _aliveCount, _totalInvaders);
    final dx = _dir * speed * dt;
    for (final inv in _invaders) {
      if (inv.alive) inv.pos = inv.pos.translate(dx, 0);
    }

    // 端の判定
    double minX = double.infinity, maxX = -double.infinity;
    for (final inv in _invaders) {
      if (!inv.alive) continue;
      minX = min(minX, inv.pos.dx);
      maxX = max(maxX, inv.pos.dx);
    }
    if (maxX == -double.infinity) return; // 全滅

    final half = World.invaderW / 2;
    if (_dir > 0 && maxX + half > World.width - World.edgeMargin) {
      _dropAndReverse();
    } else if (_dir < 0 && minX - half < World.edgeMargin) {
      _dropAndReverse();
    }
  }

  void _dropAndReverse() {
    _dir = -_dir;
    for (final inv in _invaders) {
      if (inv.alive) inv.pos = inv.pos.translate(0, World.dropStep);
    }
  }

  void _moveBullets(double dt) {
    for (final b in _playerBullets) {
      b.pos = b.pos.translate(0, -World.playerBulletSpeed * dt);
    }
    _playerBullets.removeWhere((b) => b.pos.dy < -World.bulletH);

    for (final b in _enemyBullets) {
      b.pos = b.pos.translate(0, World.enemyBulletSpeed * dt);
    }
    _enemyBullets.removeWhere((b) => b.pos.dy > World.height + World.bulletH);
  }

  // 敵がときどき弾を撃つ
  void _enemyFire(double dt) {
    if (_random.nextDouble() < World.enemyFirePerSec * dt) {
      final alive = _invaders.where((i) => i.alive).toList();
      if (alive.isEmpty) return;
      final shooter = alive[_random.nextInt(alive.length)];
      _enemyBullets.add(Bullet(shooter.pos.translate(0, World.invaderH / 2)));
    }
  }

  // 当たり判定
  void _handleCollisions() {
    // 自機の弾 × 敵
    final usedBullets = <Bullet>{};
    for (final bullet in _playerBullets) {
      for (final inv in _invaders) {
        if (!inv.alive) continue;
        if (boxesOverlap(bullet.pos, World.bulletW, World.bulletH, inv.pos,
            World.invaderW, World.invaderH)) {
          inv.alive = false;
          usedBullets.add(bullet);
          _score += scoreForRow(inv.row, World.rows);
          break;
        }
      }
    }
    _playerBullets.removeWhere(usedBullets.contains);

    // 敵の弾 × 自機
    final playerCenter = Offset(_playerX, World.playerY);
    final hit = _enemyBullets.where((b) => boxesOverlap(b.pos, World.bulletW,
        World.bulletH, playerCenter, World.playerW, World.playerH)).toList();
    if (hit.isNotEmpty) {
      _lives -= 1;
      _enemyBullets.removeWhere(hit.contains);
    }
  }

  void _checkEndConditions() {
    // 全滅でクリア
    if (_aliveCount == 0) {
      _state = GameState.win;
      return;
    }
    // ライフ切れ
    if (_lives <= 0) {
      _state = GameState.gameOver;
      return;
    }
    // 敵が自機の高さまで侵入
    for (final inv in _invaders) {
      if (inv.alive && inv.pos.dy + World.invaderH / 2 >= World.playerY - World.playerH) {
        _state = GameState.gameOver;
        return;
      }
    }
  }

  // 発射（自機の弾は画面に1発まで）
  void _fire() {
    if (_state != GameState.playing) return;
    if (_playerBullets.isNotEmpty) return;
    _playerBullets.add(Bullet(Offset(_playerX, World.playerY - World.playerH)));
  }

  // ===========================================================
  // 入力
  // ===========================================================
  void _onKey(KeyEvent event) {
    final k = event.logicalKey;
    if (event is KeyDownEvent) {
      if (k == LogicalKeyboardKey.arrowLeft) _keyDir = -1;
      if (k == LogicalKeyboardKey.arrowRight) _keyDir = 1;
      if (k == LogicalKeyboardKey.space) _fire();
    } else if (event is KeyUpEvent) {
      if (k == LogicalKeyboardKey.arrowLeft && _keyDir == -1) _keyDir = 0;
      if (k == LogicalKeyboardKey.arrowRight && _keyDir == 1) _keyDir = 0;
    }
  }

  // ===========================================================
  // 画面
  // ===========================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: KeyboardListener(
          focusNode: _focusNode,
          autofocus: true,
          onKeyEvent: _onKey,
          child: Column(
            children: [
              _buildHud(),
              Expanded(child: Center(child: _buildField())),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHud() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('得点 $_score',
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold)),
          Row(
            children: [
              for (int i = 0; i < World.startLives; i++)
                Icon(Icons.rocket_launch,
                    size: 20,
                    color: i < _lives ? Colors.lightBlueAccent : Colors.white24),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildField() {
    return AspectRatio(
      aspectRatio: World.width / World.height,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final scale = constraints.maxWidth / World.width;
          return GestureDetector(
            onTapDown: (_) => _fire(),
            onPanUpdate: (d) {
              if (_state == GameState.playing) {
                setState(() => _playerX = _clampX(d.localPosition.dx / scale));
              }
            },
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: const Color(0xFF05060A),
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: CustomPaint(
                      painter: InvaderPainter(
                        invaders: _invaders,
                        playerX: _playerX,
                        playerBullets: _playerBullets,
                        enemyBullets: _enemyBullets,
                      ),
                    ),
                  ),
                  if (_state == GameState.ready) _buildStartOverlay(),
                  if (_state == GameState.win) _buildOverlay('🎉 クリア！', '得点 $_score'),
                  if (_state == GameState.gameOver)
                    _buildOverlay('💥 ゲームオーバー', '得点 $_score'),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // -----------------------------------------------------------
  // オーバーレイ
  // -----------------------------------------------------------
  Widget _buildStartOverlay() {
    return _overlayBox(
      title: '👾 スペースインベーダー',
      lines: const [
        '← → / ドラッグ で移動、スペース / タップ で発射',
        '敵を全滅させよう！弾は1発ずつ',
      ],
    );
  }

  Widget _buildOverlay(String title, String sub) =>
      _overlayBox(title: title, lines: [sub]);

  Widget _overlayBox({required String title, required List<String> lines}) {
    return Positioned.fill(
      child: Container(
        color: Colors.black.withValues(alpha: 0.7),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              for (final line in lines)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 12),
                  child: Text(line,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white70, fontSize: 14)),
                ),
              const SizedBox(height: 18),
              ElevatedButton(
                onPressed: _startGame,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber,
                  foregroundColor: Colors.black,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                  textStyle: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold),
                ),
                child: Text(_state == GameState.ready ? 'Start Game' : 'Restart'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
