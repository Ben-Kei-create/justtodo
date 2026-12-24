# JUST DO TIME（JustToDo） — 申請前チェック

状態: 申請直前の準備まで（2026-12-24, Claude）。**このブランチはまだXcodeでビルドしていません。**

## このブランチで直したこと
- PrivacyInfo.xcprivacy（UserDefaults 利用の申告つき）を追加
- 表示名「JUST DO TIME」・カテゴリ（仕事効率化）・暗号化申告 NO を追加
- Swiftのコードとアイコンはそのまま

## Xcodeでのビルド手順
1. `git clone https://github.com/Ben-Kei-create/justtodo.git && cd justtodo && git checkout claude/submission-prep`（既にあるなら `git fetch && git checkout claude/submission-prep`）
2. Xcodeで直接開けます（XcodeGen不要）
3. `open JustToDo.xcodeproj` → 実機かシミュレータで起動確認
4. 確認点：
- 今日の予定の時計表示・タスク追加/編集・集中モード
- 再起動後もタスクが残るか
- iPadでの表示（iPad対応ONのため、iPadのスクリーンショットも必要）
5. Product > Archive → Distribute（バージョン 1.0 / ビルド 1、Bundle ID `com.fumiakimogi.JustToDo`）

## 本人の作業として残っているもの
- Bundle ID が com.fumiakimogi.JustToDo（小文字の mogi）で、他のアプリの com.fumiakiMogi777 と違う。このまま登録してよいか確認
- App Store Connect 登録・サポート/プライバシーURL（GiveTeX 案は別ブランチ）・スクリーンショット（CODEX_ASSETS.md の素材指示あり）
