# redmine_chatwork_notify

Redmineのチケット作成・編集画面に「ChatWorkに通知する」チェックボックスを追加するプラグインです。

チェックをONにして保存したときだけChatWorkへ通知します。デフォルトはOFFなので、不要な通知が飛ぶことはありません。

---

## 動作確認バージョン

| Redmine | Rails | Ruby |
|---------|-------|------|
| 6.1     | 7.2   | 3.4  |

---

## 機能

- チケット**新規作成**時にChatWorkへ通知（任意）
- チケット**編集**時にChatWorkへ通知（任意）
- 通知先ルームIDをチケットごとに変更可能
- 通知メッセージのフォーマットを管理画面でカスタマイズ可能
- 管理画面から疎通テスト送信が可能

### 使用できるプレースホルダー

フォーマット設定で以下のプレースホルダーが使用できます。

| プレースホルダー | 内容 |
|---|---|
| `{{issue_id}}` | チケット番号 |
| `{{title}}` | チケットタイトル |
| `{{url}}` | チケットURL |
| `{{project}}` | プロジェクト名 |
| `{{tracker}}` | トラッカー |
| `{{status}}` | ステータス |
| `{{priority}}` | 優先度 |
| `{{assigned_to}}` | 担当者 |
| `{{author}}` | 作成者 |
| `{{description}}` | 本文（説明） |
| `{{comment}}` | コメント（編集時の注記） |
| `{{due_date}}` | 期日 |

---

## インストール

```bash
cd /path/to/redmine/plugins
git clone https://github.com/gracetory/redmine_chatwork_notify.git
```

追加のgem・DBマイグレーションは不要です。Redmineを再起動してください。

```bash
touch /path/to/redmine/tmp/restart.txt
```

---

## 設定

1. **管理 > プラグイン > Redmine ChatWork Notify > 設定** を開く
2. ChatWork **APIトークン**を入力
   - ChatWork管理画面「サービス連携 > API設定」から取得
3. **デフォルト通知先ルームID**を入力
   - ChatWork の URL `https://www.chatwork.com/#!ridxxxxxxx` の数字部分
4. 必要に応じて通知フォーマットをカスタマイズ
5. 「テスト送信」ボタンで疎通確認

---

## 使い方

チケットの作成・編集画面の下部に「📢 ChatWork 通知」セクションが表示されます。

- チェック **OFF**（デフォルト）→ 通知しない
- チェック **ON** → 保存時にChatWorkへ通知
  - ルームIDを変更すると、そのチケットの保存時だけ別ルームへ通知できます

---

## 免責事項

本プラグインは非公式のプラグインです。動作を保証するものではありません。ご利用は自己責任でお願いします。issueやPRは歓迎しますが、サポートをお約束するものではありません。

---

## ライセンス

[MIT License](LICENSE)

## 作者

[Gracetory LLC.](https://github.com/gracetory)
