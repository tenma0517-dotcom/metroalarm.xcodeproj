# メトロアラーム

**地下鉄での乗り過ごし防止を目的とした iOS アプリ**

高校の卒業研究として開発しました。加速度・磁気センサと位置情報を組み合わせ、目的駅への接近を通知します。

## 仕組み

1. 目的駅と路線を選択
2. センサから電車の走行・停車状態を推定
3. 停車時に位置情報を取得
4. 駅の座標と照合して通知

## 使用技術

- Swift / SwiftUI
- CoreMotion
- CoreLocation
- UserNotifications
- Heartrails Express API

## 研究結果

| 路線 | 移動状態の推定正答率 |
|---|---:|
| 丸ノ内線 | 82.7% |
| 東西線（地下区間） | 74.7% |

卒業研究時の実験結果です。

## 実行方法

`metroalarm.xcodeproj` を Xcode で開き、実機で実行してください。

## 今後の課題

- 走行状態の推定精度の向上
- 位置情報の更新遅延への対応
- 通知タイミングの改善

## 参考にしたコード

以下のコードは、ラフアンドレディ株式会社が公開した記事のサンプルを参考にしています。記事の執筆名は「春蔵」です。

- `API Test/ContentViewModel.swift` — [MapKitを使用した場所のサジェスト表示、座標情報の取得](https://www.rough-and-ready.co.jp/n/n863087b2ff19)
- `API Test/LocationEngine.swift` — [指定した場所の近くに着いた時にアラームを起動して通知する](https://www.rough-and-ready.co.jp/n/nd886cdadd287)

## API クレジット

駅情報の取得に [HeartRails Express API](https://express.heartrails.com/api.html) を利用しています。
