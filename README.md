# MyNews 無料スターター v0.3.1

日本語の「話題」と「重要ニュース」を毎日３回まとめる、完全無料構成の個人向けPWAです。

公開先： https://tyr-ui.github.io/mynews-free/

## ニュースの更新（v0.3.1）

- **新しく収集する**：GitHub Actionsが毎日07:15・12:15・20:15（日本時間）に実行する設定です。実行・公開は遅延する場合があります。随時の収集は画面の「今すぐ新しい記事を収集する」からGitHubを開き、ログインして「Run workflow」を実行します。画面内のリンクを押すだけでは収集は始まりません。
- **公開データを確認する**：初回表示・表示中5分ごと・画面に戻った時・通信復帰時に確認します。画面に戻った時は直前の確認から1分以上経過している場合に実行し、非表示中は定期確認しません。HTTPキャッシュを再検証し、変更のない一覧は再描画しません。
- **新着を表示する**：自動確認で公開データが更新されていたら、読書位置やフィルターを保ったまま「更新された一覧を表示（新着N件）」で案内します。押すと反映します。右上の↻は公開データを読み直して反映する操作で、元サイトからの新規収集ではありません。
- **状態を区別する**：上部は実際の収集日時、下の状態欄は公開データを確認した日時です。オフラインキャッシュは最新と表示せず、取得失敗時や古い公開データが返った時は表示中の新しい記事を保持します。
- **ポルン**：一覧と更新は標準のWeb機能を使っています。検索エンジンにBrave Searchを使っていても動作方式は変わりません。ポルン実機での動作確認は未完了です。公式資料ではユーザースクリプト実行はプレミアム機能でGM通信APIも未対応のため、無料の全文読書にはSafari＋Userscriptsを使います。参照：https://blog.privatebrowser.jp/iphone-userscript/

GitHubの認証情報を公開サイトやLocalStorageに保存する構成、有料API、追加の実行サービスは導入していません。

## ページ内の本文読書（v0.3）

見出し・「本文を読む」から、一覧を離れず読書画面を開けます。本文取得にはSafariの無料拡張「Userscripts」と、このリポジトリの `site/mynews-reader.user.js` の初回設定が必要です。[設定ガイド](https://tyr-ui.github.io/mynews-free/reader-help.html)を参照してください。

- 本文は利用者の端末から直接取得し、端末のIndexedDBに最大150件・7日間保存します。公開JSON・GitHub・外部の要約APIへ本文を保存・送信しません。
- 初回だけ本文取得の通信が必要です。以後は保存データから開けます。先読みが有効な場合は一覧の先頭3件、1回の利用で最大12件を取得します。
- 本文未取得の場合は配信抜粋と明記します。写真説明を記事の全文として扱わず、見出しと本文が対応しない場合も表示しません。会員限定記事やアクセス拒否の回避は行いません。
- ページ本文はMozilla Readability 0.6.0を使用して抽出します。明示的に無料公開されたFusion形式の記事にも対応。続きのページは同じ記事と確認できる場合に最大3ページまで取得し、不完全な場合は一部の本文と表示します。
- Safari拡張のインストール・端末での接続は利用者側で必要です。ChatGPT内ブラウザー・ホーム画面版では補助機能が接続できない場合があるため、本文読書はSafariで利用してください。
- 実サイトの本文抽出試験と、自動テストでの読書・再表示・端末キャッシュの検証を行っています。iPhone実機での拡張接続は、初回設定後に確認が必要です。

補助スクリプトは `python scripts/build_reader_helper.py` で生成します。編集元は `site/reader-core.js`、`src/reader-bridge.js` と、ライセンスを添付した `site/vendor/readability-0.6.0.js` です。生成物を直接編集しないでください。

v0.2では、分野・媒体・並び替えをタブに変更し、初期表示を「すべて／新着順」にしました。野球はスポニチ、サンスポ、デイリー、スポーツ報知、日刊スポーツ、産経新聞、Full-Count、BASEBALL KINGをそれぞれ指定してGoogle News RSSで収集します。各社の全記事を直接取得する仕組みではなく、検索への掲載・反映時刻に左右されます。

**注意**: X全体のトレンド取得、AIの自動要約、サイト認証、プッシュ通知は未実装です。一覧の説明文は配信元のRSS抜粋で、本文画面は端末で取得できた文章です。本文取得ができない場合は配信抜粋と明記します。AI要約でも検証済みの事実でもありません。Googleトレンドは検索急上昇であってXのトレンドではありません。

## 1. GitHubで公開する（一番簡単な方法）

1. https://github.com/new で `mynews-free` という新規リポジトリを作る。**Public** を選び、README追加等の初期化チェックはオフにする。
2. ダウンロードしたZIPを展開し、**中のファイルとフォルダー**（`.github`, `src`, `site`, `tests`, `README.md`, `.gitignore`）をリポジトリへアップロードする。**ZIPファイルをそのままアップロードしても動かない**。PCなら 空のリポジトリに表示される `uploading an existing file` リンクを開き、展開済みフォルダーの中身をドラッグ＆ドロップしてコミットする。既存リポジトリなら `Add file` → `Upload files` を使う。`.github`は隠しフォルダーなので、macOSのFinderでは Command+Shift+. で表示する。
3. `Settings` → `Pages` → `Build and deployment` → `Source` を **GitHub Actions** にする。
4. `Settings` → `Actions` → `General` → `Workflow permissions` で **Read and write permissions** が選べるなら有効にする（組織の制限により変更不可の場合あり）。ページ公開先の権限はワークフロー定義にも明記済み。
5. `Actions` → `MyNews - 自動収集と公開` → `Run workflow` → `Run workflow` を実行する。GitHubがワークフローを承認する必要がある場合は承認する。
6. `Actions` で実行結果が緑色になったら `Settings` → `Pages` → `Visit site` からアクセスする。通常は `https://<ユーザー名>.github.io/mynews-free/`。
7. iPhoneのSafariでページを開き、共有 → **ホーム画面に追加** を選ぶ。

初回や更新時に、外部サイトの通信エラーがあると一部の記事が欠けます。画面上の「収集元エラー」を確認してください。GitHub Actionsの `schedule` 実行は遅延・スキップされることもあります。

**料金と公開範囲**：GitHub Free の公開リポジトリおよび標準GitHub-hosted runnerを使う前提です。サイトもデータも原則公開されます。公開できない個人情報をリポジトリや `site/data/news.json` に入れないでください。

## 2. スマホだけで作業する場合

GitHubモバイルアプリよりも、Safariの「デスクトップ用Webサイトを表示」でWeb版GitHubを使うほうが手順を追いやすいです。ただしiPhoneから複数フォルダーをアップロードする操作は難しいため、**PCでファイルを一括アップロードする**か、GitHubに接続したCodex / ChatGPT WorkへこのZIPを渡し、「新規Publicリポジトリに展開して、READMEに沿ってセットアップして」と依頼する方法を推奨します。AIツール側にリポジトリ操作の権限が必要です。

## 3. 収集の仕組み

- 収集：Google Trends（日本）、はてなブックマーク人気エントリー、Google News RSS（主要見出しと分野検索）、Bluesky公開検索
- 日時：毎日 07:15、12:15、20:15（Asia/Tokyo）。GitHub側のスケジュール実行は遅延することがあります。
- 重複除去：追跡パラメーターを除いた記事URL。同じ出来事でも別媒体の記事は残します。記事データは原則96時間保持（最大1,800件、1分野最大600件）。
- 検索条件：分野ごとにOR検索、野球は媒体別にも追加検索。検索RSSは直近3日を対象に、1フィード最大60〜80件を取得します。件数は配信状況次第で変動します。
- 重要度：現在は簡易なヒューリスティック評価。**客観的なSNSトレンド順位ではありません。**
- UI：分野タブに件数表示、野球の媒体タブ、すべて・注目・話題のみ・保存、新着順・おすすめ順、検索、既読、ブックマーク。注目は最大36件で、点数による一律の足切りはしません。
- 収集状況：画面内で各フィードの今回取得数・掲載中の保持数・0件・通信エラーを確認できます。複数フィードに含まれる記事があるため、フィード別件数の合計は総記事数とは一致しません。
- RSS形式：RSS 1.0（はてなの名前空間付きRDF）、RSS 2.0、Atomに対応。検索急上昇はキーワード別に保持します。
- 出典：リンクを残し、元記事を開けるようにする。記事本文・画像の無断転載は行わない。

Google News RSSの検索URLは公式APIとして保証されたものではないので、仕様変更時は取得失敗する可能性があります。はてな、Google Trends、Blueskyも外部サービスの制限に依存します。定期的に動作を確認してください。

## 4. ローカルテスト

Python 3.12 以上で：

```sh
python -m unittest discover -s tests -v
npm ci --ignore-scripts --no-audit --no-fund
npm test
python scripts/build_reader_helper.py
python -m src.collect
python -m http.server 8000 -d site
```

最後に http://localhost:8000/ を開きます。ブラウザーのPWA機能はHTTPS公開後に使ってください。

## 5. 収集対象の変更

`src/sources.py` の `NEWS_SEARCHES` に分野と検索語、`BASEBALL_MEDIA` に媒体指定を追加します。`BSKY_SEARCHES` はBlueskyの検索語です。話題分類やスコアは `src/collect.py` の `KEYWORDS` / `score_article` で変更できます。公開元のRSSは再配信条件が異なるため、野球各社の指定検索はGoogle Newsの見出し・リンク情報を利用しています。

2026年11月時点では、GitHub Actionsの `schedule` に `timezone: 'Asia/Tokyo'` が使えます（公式仕様を参照）。

## 6. 未実装・検証済み範囲

- ✅ Python標準ライブラリのみで収集、XMLとBluesky JSON解析、重複排除、スコアリング
- ✅ レスポンシブの日本語PWA、カテゴリーフィルター、記事検索、既読、保存
- ✅ GitHub Pages用Actionを同じワークフローから実行（`GITHUB_TOKEN` によるcommitだけではPages公開がトリガーされない問題を回避）
- ✅ 収集処理のユニットテスト（サンプルデータ）
- ✅ GitHubへの配置、GitHub Actionsによる実データ収集、Pagesでの初回公開を2026年11月15日に確認済み。
- ⚠️ Blueskyの未認証検索は本番でHTTP 403となっています。認証対応は未実装であり、取得成功を保証しません。画面にも未取得として表示します。
- ❌ X投稿の直接自動収集、AI生成要約、クラウド同期、通知、元記事の事実検証

## 7. よくある失敗

- **Actionsが出ない**：`.github/workflows/update.yml` が正しいディレクトリにあり、既定ブランチ `main` に含まれているか確認。
- **Actionsで403**：`Settings → Actions → General → Workflow permissions` の権限と組織ポリシーを確認。
- **Pagesが404**：`Settings → Pages → Source = GitHub Actions`、最初のAction完了、正しいURLを確認。
- **記事が0件**：`Actions` のログの `FETCH ERROR` を確認。接続先の変化やレート制限を想定。
- **iPhoneで古いデータ**：画面右上の更新ボタンを押す。Service Worker/ブラウザのキャッシュが残る場合がある。
- **保存した記事が消えた**：ブラウザーのデータ削除や端末移行でLocalStorageが消える場合がある。

## 8. 参照ドキュメント

- https://docs.github.com/en/pages/getting-started-with-github-pages/using-custom-workflows-with-github-pages
- https://docs.github.com/en/actions/reference/workflows-and-actions/workflow-syntax
- https://support.google.com/trends/answer/3076011?hl=ja
- https://endpoints.bsky.app/


## 定型処理・開発コストの最適化（2026-12-04）
- 収集・分類・重複排除・件数集計は既存Python/JSを維持し、AIは未知の障害分析や仕様・品質レビューに限定する。掲載候補の重複統合・件数上限の適用後に重要度を再計算し、収集元ごとの掲載件数は一度の走査で集計する。収集元・更新時刻・掲載件数上限・配信元メタデータ・評価式は変更しない。取得失敗・空データ拒否・鮮度表示は維持。
- PR CIと定期収集で同じ `bash scripts/check.sh` を使用。PRは読み取り専用で記事収集・公開・書き込みを行わない。定期処理も従来どおり全テストを維持し、既存setup-nodeのnpmキャッシュを利用する。依存追加なし。fixtureで重複・上限後の再評価回数、スコア一致・収集元件数一致を確認する。実際の時間・通信量・料金・AI利用量は未測定。
