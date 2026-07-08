## 完了

* Flutter（Web）プロジェクトの初期化（パッケージ名 `invaders`）
* 当たり判定・得点・難易度ロジック（純粋ロジック）
* ゲーム本体（Tickerループ・隊列移動/端で下降反転・加速・敵の発射・衝突）
* 操作（←→/ドラッグ移動・スペース/タップ発射、自機弾は1発まで）
* プレイ領域の描画（敵・自機・弾／論理座標を自動スケール）
* クリア／ゲームオーバー判定・スタート/結果オーバーレイ・HUD（得点・残機）
* `flutter analyze` クリア / テスト合格（widget＋ロジック）/ Webビルド成功

## 作業中

* 動作確認・調整（難易度バランス）

## 未着手

### Phase 4: ブラッシュアップ
* [ ] 効果音・破壊エフェクト
* [ ] 防御ブロック（バリア）・UFOボーナス
* [ ] ステージ進行（クリアで次の波）
* [ ] ハイスコアの保存
* [ ] Web版としての最適化

## メモ
* 起動: `run.bat` をダブルクリック（または `flutter run -d chrome`）
* 主要コード:
  * `lib/main.dart` … 入口・テーマ
  * `lib/game/models.dart` … 状態・世界定数（World）・Invader/Bullet
  * `lib/game/logic.dart` … 当たり判定・得点・難易度（純粋ロジック）
  * `lib/game/invader_painter.dart` … プレイ領域の描画
  * `lib/game/game_screen.dart` … ゲーム本体（Ticker・操作・進行）
* テスト:
  * `test/widget_test.dart` … 開始画面
  * `test/logic_test.dart` … 当たり判定・得点・難易度
