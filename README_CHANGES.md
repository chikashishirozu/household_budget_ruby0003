# 変更内容と起動手順

> ⚠️ この修正版は **Ruby が動かない環境で作成したため、一度も起動・テスト実行していません**。
> 必ず下の「動作確認」の手順で `zeitwerk:check` とテストを回してください。

## 1. 起動手順(Docker は不要です)

`Dockerfile` / `config/deploy.yml` / `.kamal/` は **本番サーバーへ配備するとき(Kamal)専用** です。
手元で開発・確認する間は使いません。

```bash
# 0. 元のプロジェクトから config/master.key をこのフォルダの config/ にコピー
#    (セキュリティのため zip には含めていません。開発・テストだけなら無くても動きます)

bundle install                 # Gemfile を整理したので必須(Gemfile.lock も更新されます)

# --- A. 新しい DB で始める / 開発用データを捨ててよい場合(いちばん簡単) ---
bin/rails db:reset             # DB 作成 → schema 読込 → seeds(デモユーザー作成)
bin/dev                        # または bin/rails server
# → http://localhost:3000  demo@example.com / demo-password-123 でログインできます

# --- B. 今ある development.sqlite3 のデータを残したい場合 ---
bin/rails db:migrate           # 最後のマイグレーションで「持ち主のいないデータがある」と止まります(想定どおり)
bin/dev                        # 起動して画面から新規登録(自分のアカウントを作る)
bin/rails budget:claim_orphans EMAIL=あなたのメールアドレス   # 既存データを自分のものにする
bin/rails db:migrate           # もう一度。user_id が必須になります
```

## 2. 動作確認

```bash
bin/rails zeitwerk:check       # ファイル名とクラス名の不一致が無いか
bin/rails test                 # 追加したテスト一式
```

パスワード再設定メールは開発環境では送信されず、`tmp/mails/` にファイルとして保存されます。

## 3. 管理者(admin)機能について

今回は **作っていません**。個人〜家族向けの家計簿では、各ユーザーが自分のデータだけを見られれば足りるためです。
「他人のデータを見られる特権アカウント」はそれ自体がリスクになるので、必要になってから
(たとえば問い合わせ対応や利用状況の確認が必要になったとき)、`users.admin:boolean` を足して最小限の画面だけ作る方が安全です。

## 4. 主な変更点

### バグ修正
- Gemfile: `propshaft` と衝突していた `sassc-rails` / `bootstrap` / `font-awesome-sass` / `kaminari-bootstrap` / `pagy` を削除、`kaminari` の重複を解消、`bcrypt` を有効化
- 不要なバックアップファイル(`*01.rb`、`*02.rb`、`dashboard_controlle02r.rb` など)と、未使用の dashboard/API を削除(Zeitwerk の本番起動エラー対策)
- `Cacheable` を削除(全ユーザー共通キャッシュキーは情報漏えいの元になるうえ、未使用でした)
- `BudgetGoal` を `belongs_to :category` に修正、`Category` の `has_many` の重複・単数形を修正
- `BudgetGoalsController` の strong parameters と予算フォームを実際のカラムに合わせて作り直し(編集・削除も追加)
- `budget_goals.year` の NOT NULL + UNIQUE を撤廃し、「カテゴリ × 年月」で一意に
- `unprocessable_entry` の typo を修正、失敗時の `render` に `status: :unprocessable_entity` を付与(Turbo 対応)
- 削除リンクを Turbo 方式(`data-turbo-method` / `data-turbo-confirm`)に修正
- 月次レポート: `@transactions` が nil だった問題、チャートの置き場所、前月/次月の年またぎ、不正な月指定を修正。年次レポート画面を新規作成
- 取引一覧: 合計が「表示中の20件分」になっていた問題を修正、不正な日付で落ちないように
- `Transaction#income?` を追加(ビューが呼んでいたのに未定義でした)、金額は正の数のみ
- マイグレーション: 後から書き換えられていたものに存在チェックを追加(新しい環境での `db:migrate` エラー対策)
- importmap: CDN の Chart.js 指定をやめ、chartkick gem 同梱のファイルを使用
- `application.rb`: 起動時の PRAGMA と cache/queue の指定を削除、タイムゾーンを Tokyo に
- PWA: 壊れていた `/sw.js` をやめ、Rails 標準の `/manifest` と `/service-worker` に
- 不足していたビュー(取引の詳細・編集、カテゴリ編集)を追加。フォントアイコン(Font Awesome)は CDN から読み込み

### 認証・セッション管理
- `User` / `Session` / `Current`、ログイン(`/session/new`)、新規登録(`/registration/new`)、パスワード再設定
- セッションは DB 管理。30日間使われないと失効(使うたびに延長)。毎日 4:00 に古いセッションを削除(`PruneSessionsJob`、本番の Solid Queue)
- ログイン中の端末一覧と、端末ごと/他の全端末のログアウト(`/devices`)
- ログイン・登録・再設定にレート制限、ユーザー列挙対策、パスワード再設定時は全端末ログアウト
- パスワードは12文字以上

### ユーザーごとのデータ分離
- `categories` / `transactions` / `budget_goals` に `user_id` を追加(最終的に NOT NULL + 外部キー)
- すべてのコントローラを `Current.user.…` 経由に変更(他人の ID は 404)
- 他人のカテゴリを指定して取引・予算を作れないようにモデルで検証
- カテゴリ名はユーザーごとに一意

## 5. 既知の注意点・今後の課題
- 本番では `config/environments/production.rb` の `action_mailer.default_url_options` のホスト名と、`ApplicationMailer` の送信元アドレスを実際の値に変更し、SMTP を設定してください(再設定メール用)。
- 収入/支出カテゴリの判定は今もカテゴリ名(`給与` など)で行っています。`category_type` に `income` / `expense` を持たせる設計への変更をおすすめします。
- CSS フレームワークは Bootstrap(CDN)と Tailwind が混在しています。どちらかに統一すると見通しが良くなります。
