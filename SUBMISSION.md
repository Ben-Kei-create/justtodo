# JUST DO TIME（JustToDo） — 申請前チェック

状態: App Store 提出用の品質上げと監査まで完了。**この環境では Xcode ビルドができないため、Mac での最終確認が残っています。**

## このブランチで入れたこと
- 本番アプリアイコン（1024×1024、不透明 RGB）を `AppIcon.appiconset` に配置
- UI/UX の品質上げ（完了アニメーションと触覚、余白と文字、空状態、追加/編集/スワイプ削除/並べ替え、ライト/ダーク、Dynamic Type、保存の強化）
- デプロイメントターゲットを iOS 17.0 に変更
- 設定画面にサポート / プライバシーポリシー / 紹介ページへのリンクを追加
- `AppStore_Metadata.md` を追加
- 広告・ATT・SKAdNetwork は未使用。差し替えるテスト広告 ID はありません

## サポート / プライバシー
- サポート: https://www.givetex.org/apps/justtodo/support/
- プライバシー: https://www.givetex.org/apps/justtodo/privacy/
- 紹介: https://www.givetex.org/apps/justtodo/

## Mac / Xcode での手順
1. このブランチを取得する  
   `git fetch && git checkout cursor/app-store-quality-up-c2a8`
2. `open JustToDo.xcodeproj`（XcodeGen は不要）
3. Signing で Team を確認する（プロジェクトには `7R927F3U4V` が入っています）
4. 実機またはシミュレータで起動し、次を確認する
   - はじめる → 今日の時計 → タスク追加/編集/完了
   - 一覧のスワイプ削除と、編集ボタンからの並べ替え
   - 集中モードの開始・一時停止・延長・完了
   - 再起動後もタスクが残ること
   - ライト / ダーク、文字サイズ変更
   - 設定のサポートとプライバシーが Safari で開くこと
   - iPad 表示（iPad 対応のため、iPad スクリーンショットも必要）
5. Product > Archive → Distribute
   - バージョン 1.0 / ビルド 1
   - Bundle ID `com.fumiakimogi.JustToDo`
6. App Store Connect に `AppStore_Metadata.md` の文言を転記する

## 本人確認が残っているもの
- Bundle ID が `com.fumiakimogi.JustToDo`（小文字の mogi）で、他アプリの `com.fumiakiMogi777` と異なる。このまま登録してよいか
- スクリーンショット撮影
- App Store Connect への登録と提出
