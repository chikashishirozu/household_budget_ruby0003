# 家計簿アプリ (household_budget)

収入と支出を記録し、月次・年次のレポートとグラフで家計を確認できる Rails アプリです。
個人〜家族向けで、ユーザーごとにデータが分離されています(他人のデータは見えません)。

## 主な機能

- **認証**: 新規登録、ログイン、ログアウト、パスワード再設定
- **セッション管理**: ログイン中の端末の一覧表示、端末ごと/他の全端末のログアウト(`/devices`)
- **取引管理**: 収入・支出の登録、一覧、詳細、編集、削除
- **カテゴリ管理**: カテゴリの作成・編集・削除(ユーザーごとに名前は一意)
- **予算設定**: 「カテゴリ × 年月」ごとの予算目標
- **レポート**: 月次レポート(カテゴリ別支出グラフ)、年次レポート(月別の収入と支出グラフ)
- **PWA**: `/manifest` と `/service-worker` を提供

## 技術スタック

| 項目 | 内容 |
|---|---|
| Ruby | 3.4.4 (`.ruby-version` 参照) |
| Rails | 8.0.x |
| データベース | SQLite3 |
| アセット | Propshaft + importmap-rails |
| JavaScript | Hotwire (Turbo / Stimulus) |
| グラフ | Chartkick + Chart.js(CDN から読み込み) |
| CSS | Bootstrap 5(CDN)、Tailwind CSS(`tailwindcss-rails`) |
| ページネーション | Kaminari |
| 集計 | Groupdate |
| 認証 | `has_secure_password`(bcrypt)+ DB 管理のセッション |
| バックグラウンド | Solid Queue / Solid Cache / Solid Cable(本番) |
| デプロイ | Kamal + Docker(本番用) |

## 必要な環境

- Ruby 3.4.4
- Bundler
- SQLite3(開発ヘッダ)
- Node.js は不要です(importmap を使用)
- インターネット接続(開発中、Chart.js・Bootstrap・Font Awesome を CDN から読み込むため)

Ruby のバージョン確認:

```bash
ruby -v
# ruby 3.4.4 (2025-05-14 revision a38531fd3f) +PRISM [x86_64-linux]
```

## セットアップ(開発環境)

```bash
# 1. gem をインストール
bundle install

# 2. データベースを作成(スキーマ読込 + デモデータ投入)
bin/rails db:reset

# 3. 起動(Rails サーバー + Tailwind の監視を同時に実行)
bin/dev
```

ブラウザで http://localhost:3000 を開きます。

デモユーザー(開発環境のみ作成されます):

| 項目 | 値 |
|---|---|
| メールアドレス | `demo@example.com` |
| パスワード | `demo-password-123` |

`bin/dev` を使わず、サーバーだけ起動することもできます。

```bash
bin/rails server
```

### 既存の開発用データを残したい場合

```bash
bin/rails db:migrate
bin/dev                          # 画面から新規登録してアカウントを作る
bin/rails budget:claim_orphans EMAIL=あなたのメールアドレス   # 既存データを自分のものにする
bin/rails db:migrate             # もう一度実行(user_id が必須になります)
```

## 設定

### 環境変数・秘密情報

- `config/master.key` はリポジトリに含めません。本番では必要です。
  開発・テストだけなら無くても動きます。
- 本番では `RAILS_MASTER_KEY` を環境変数で渡すか、`config/master.key` を配置してください。

### データベース

`config/database.yml` の設定です。

| 環境 | ファイル |
|---|---|
| development | `storage/development.sqlite3` |
| test | `storage/test.sqlite3` |
| production | `storage/production.sqlite3`(ほか cache / queue / cable 用に各1つ) |

### タイムゾーン

`config/application.rb` で Tokyo に設定しています。

### メール(パスワード再設定)

- 開発環境ではメールは送信されず、`tmp/mails/` にファイルとして保存されます。
- 本番では次の2点を実際の値に変更し、SMTP を設定してください。
  - `config/environments/production.rb` の `action_mailer.default_url_options` のホスト名
  - `ApplicationMailer` の送信元アドレス

## 使い方

1. 新規登録(`/registration/new`)またはログイン(`/session/new`)
2. 「カテゴリ」で収入・支出のカテゴリを作る
3. 「新規取引」で取引を登録する
4. 「予算設定」でカテゴリ別の予算を決める
5. 「レポート」から月次・年次のグラフを見る

### 主なURL

| パス | 内容 |
|---|---|
| `/` | ダッシュボード |
| `/transactions` | 取引履歴 |
| `/categories` | カテゴリ |
| `/budget_goals` | 予算設定 |
| `/reports/monthly` | 月次レポート(`?year=2026&month=11` で月を指定) |
| `/reports/annual` | 年次レポート(`?year=2026` で年を指定) |
| `/devices` | ログイン中の端末 |
| `/up` | ヘルスチェック |

## テストと静的解析

```bash
bin/rails zeitwerk:check   # ファイル名とクラス名の不一致を確認
bin/rails test             # テスト実行
bin/rubocop                # コードスタイルの確認
bin/brakeman               # セキュリティ診断
```

## ディレクトリ構成

```
app/
  controllers/   各画面の処理(reports, transactions, categories, budget_goals, ...)
  models/        User, Session, Current, Category, Transaction, BudgetGoal
  views/         画面(ERB)
  javascript/    importmap のエントリ(application.js)と Stimulus コントローラ
  jobs/          PruneSessionsJob(古いセッションの削除)
config/
  importmap.rb   JavaScript の読み込み設定(Chartkick / Chart.js もここ)
  routes.rb      ルーティング
db/
  migrate/       マイグレーション
  seeds.rb       開発用デモデータ
test/            テスト
```

## グラフ(Chartkick)の仕組み

グラフは Chartkick の `column_chart` ヘルパーで描画します。
Chart.js を使うための設定は次の2か所です。

- `config/importmap.rb`: `chartkick` と `chart.js/auto`(CDN)を pin
- `app/javascript/application.js`: Chart.js を読み込み、`window.Chartkick.use(Chart)` で登録

> CDN を使えない環境では、`bin/importmap pin chart.js/auto` で
> `vendor/javascript/` に保存する方法に切り替えられます。

## 認証・セキュリティ

- セッションは DB で管理し、30日間使われないと失効します(使うたびに延長)。
- 古いセッションは毎日 4:00 に `PruneSessionsJob` が削除します(本番の Solid Queue)。
- ログイン・登録・パスワード再設定にはレート制限があります。
- パスワードは12文字以上です。
- パスワード再設定時は、全端末をログアウトします。
- すべてのデータは `Current.user` 経由で取得します。他人のデータの ID を指定すると 404 になります。

## デプロイ(本番)

`Dockerfile` と `config/deploy.yml` は、Kamal で本番サーバーへ配備するときの設定です。
手元の開発では使いません。

```bash
bin/kamal setup     # 初回
bin/kamal deploy    # 以降の更新
```

本番では次を確認してください。

- `RAILS_MASTER_KEY` を設定している
- メールの送信設定(上の「メール」参照)をしている
- `storage/` ディレクトリを永続化している(SQLite のファイルがここにあります)

## 動作が遅いとき

開発モードは、本番モードよりかなり遅くなります。
ブラウザの Network タブで、遅い行がページ本体(サーバー側)か、CDN(読み込み側)かを確認してください。

## 既知の注意点・今後の課題

- 収入/支出カテゴリの判定は、カテゴリ名(「給与」など)で行っています。
  `category_type` に `income` / `expense` を持たせる設計への変更をおすすめします。
- CSS は Bootstrap(CDN)と Tailwind が混在しています。どちらかに統一すると見通しが良くなります。
- 管理者(admin)機能はありません。必要になった時点で `users.admin:boolean` を追加してください。
- ダッシュボード(`/`)の「月別推移」にはまだグラフがありません。

## 変更履歴

過去の修正内容は `README_CHANGES.md` を参照してください。
