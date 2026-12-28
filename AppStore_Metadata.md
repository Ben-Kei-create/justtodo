# JUST DO TIME — App Store メタデータ

申請時に App Store Connect へ転記するための原稿です。アプリ内の表示名は **JUST DO TIME**、プロジェクト名は JustToDo です。

## 基本情報

| 項目 | 内容 |
| --- | --- |
| 名前（日本語） | JUST DO TIME |
| 名前（英語） | JUST DO TIME |
| サブタイトル（日本語） | 今日の予定を、時計で見る |
| サブタイトル（英語） | See today's plan on a clock |
| バンドル ID | `com.fumiakimogi.JustToDo` |
| SKU 案 | `justtodo-ios` |
| バージョン | 1.0 |
| ビルド | 1 |
| プライマリ言語 | 日本語 |
| カテゴリ | 仕事効率化（Productivity） |
| セカンダリカテゴリ | ライフスタイル（任意） |
| 価格 | 無料 |
| 年齢制限 | 4+ |
| 著作権 | 2026 GiveTex |
| 対応 | iPhone / iPad、iOS 17.0 以降 |

## キーワード

日本語（100文字以内）:

```
タスク,予定,時計,集中,ToDo,スケジュール,時間管理,やること,タイマー,習慣
```

英語:

```
todo,task,clock,focus,schedule,planner,timer,habit,time,today
```

## プロモーションテキスト

日本語:

```
やることを、時間の円の上に置く。いま何をすべきかが、ひと目でわかります。
```

英語:

```
Put today's tasks on a clock face. See what to do now, at a glance.
```

## 説明文

### 日本語

```
JUST DO TIME は、今日のやることを時計の上に並べる、静かなタスクアプリです。

リストを眺めるだけではなく、予定が一日のどこにあるかを円で確かめられます。開始時刻になると時計の弧が動き、遅れた分は赤で残ります。集中モードでは残り時間が大きく表示され、終わるまで画面をつけたまま進められます。

できること
・タスクに開始と終了の時刻をつけて登録
・12時間の時計で、午前・午後の予定を確認
・いまの予定、次の予定、遅刻をカードで表示
・チェック、スワイプ、並べ替えで一日を整える
・集中モードで残り時間を見ながら取り組む
・完了数、集中した時間、遅刻の合計を統計で振り返る
・ライト / ダーク表示、Dynamic Type、触覚フィードバックに対応

データについて
アカウント登録はありません。タスクは端末の中にだけ保存されます。広告、トラッキング、解析 SDK は使っていません。

サポート
https://www.givetex.org/apps/justtodo/support/

プライバシーポリシー
https://www.givetex.org/apps/justtodo/privacy/
```

### English

```
JUST DO TIME is a quiet task app that places today's work on a clock.

Instead of only scanning a list, you can see where each plan sits in the day. When a start time arrives, the clock arc moves. Late minutes stay in red. Focus mode shows the remaining time in large type and keeps the screen awake while you work.

Features
- Add tasks with a start and end time
- See morning and afternoon plans on a 12-hour clock
- Follow the current task, the next task, and lateness on a card
- Check off, swipe, and reorder to shape the day
- Stay with a task in Focus mode
- Review completions, focused minutes, and lateness in Stats
- Light and Dark appearance, Dynamic Type, and haptics

Data
No account is required. Tasks stay on device. The app uses no ads, tracking, or analytics SDK.

Support
https://www.givetex.org/apps/justtodo/support/

Privacy Policy
https://www.givetex.org/apps/justtodo/privacy/
```

## URL

| 項目 | URL | 確認 |
| --- | --- | --- |
| サポート URL | https://www.givetex.org/apps/justtodo/support/ | 公開中（HTTP 200） |
| プライバシーポリシー URL | https://www.givetex.org/apps/justtodo/privacy/ | 公開中（HTTP 200） |
| マーケティング URL（任意） | https://www.givetex.org/apps/justtodo/ | 公開中（HTTP 200） |

アプリ内の設定画面からも、同じサポート / プライバシー / 紹介ページへ移動できます。

## App Privacy（プライバシー栄養成分）

App Store Connect の質問への回答案です。

| 質問 | 回答 |
| --- | --- |
| データの収集 | いいえ。開発者はユーザーデータを収集しません |
| トラッキング | いいえ |
| 第三者広告 | なし |
| アカウント | なし |
| 位置情報 / 連絡先 / 写真 / マイク / カメラ | 使わない |
| 解析 | なし |
| 購入 | なし |

`PrivacyInfo.xcprivacy` の内容:

- `NSPrivacyTracking` = false
- 収集データ型 = なし
- Required Reason API = UserDefaults（理由 `CA92.1`。アプリ自身の設定とタスク保存のため）

暗号化:

- `ITSAppUsesNonExemptEncryption` = `NO`
- 独自暗号は使っていません。HTTPS もアプリからは使いません。

## 広告 / ATT / SKAdNetwork

- AdMob なし
- App Tracking Transparency なし
- SKAdNetwork 項目なし
- テスト広告 ID の差し替え作業なし

## App Review メモ

```
JUST DO TIME はログイン不要のタスクアプリです。初回起動時は「はじめる」を押すと今日の画面が開きます。初回のみ、使い方がわかるサンプルタスクが入ります。設定からサンプルへ戻すこと、全削除もできます。

確認していただきたい流れ
1. はじめる
2. 今日の時計で予定を確認し、カードから完了する
3. 右上の＋でタスクを追加する
4. タスク一覧でチェック、スワイプ削除、編集ボタンからの並べ替え
5. タスク詳細から集中モードを開始し、一時停止 / 完了
6. 設定のサポートとプライバシーポリシーが Safari で開くこと

アカウント、課金、広告、ユーザー生成コンテンツの公開機能はありません。データは端末内の UserDefaults にだけ保存されます。

サポート: https://www.givetex.org/apps/justtodo/support/
プライバシー: https://www.givetex.org/apps/justtodo/privacy/

連絡先: サポートページ記載の窓口
```

## スクリーンショット方針

実機またはシミュレータで、次の画面を撮ってください。

1. はじめる（ウェルカム）
2. 今日（時計と現在のタスク）
3. タスク一覧
4. タスク詳細
5. 集中モード

iPad 対応のため、iPad 用スクリーンショットも必要です。6.9インチ（1320×2868 または 1290×2796）を優先してください。

## 審査前チェックリスト

- [ ] Mac の Xcode で `JustToDo.xcodeproj` を開き、実機またはシミュレータで起動する
- [ ] アイコンがホーム画面で欠けていない
- [ ] ライト / ダークの両方で文字が読める
- [ ] 文字サイズを大きくしても主要操作ができる
- [ ] タスク追加・編集・完了・削除・並べ替えのあと、アプリを終了して再起動しても残る
- [ ] 設定のサポート / プライバシーが上記 URL を開く
- [ ] Archive して App Store Connect へアップロードする
- [ ] 輸出コンプライアンスは「暗号化を使用していない」または非免除暗号なし（`ITSAppUsesNonExemptEncryption = NO`）
