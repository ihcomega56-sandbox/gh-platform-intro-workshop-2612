# 講師用メモ

## 事前準備

- 元リポジトリで **Template repository** を有効にし、参加者がテンプレートから private リポジトリを作れることを確認する。
- 参加者の Copilot coding agent / code review、Actions、private リポジトリの GHAS と code scanning、Organization ポリシーを確認する。Actions の利用量、Copilot の利用枠、Azure の料金にも注意する。
- Windows と macOS で [セットアップ](../README.md) とアプリの実行手順を確認する。Azure のサブスクリプション、App Service 作成、Entra アプリ登録とフェデレーション、ロール割り当てを許可する権限を事前に確認する。
- 初期アプリの `Welcome.cshtml` には演習用の XSS がある。参加者の GitHub 環境で CodeQL のアラートが出ることを事前に確認する。検出できない場合は未検証として扱い、原因を解消するまでデプロイしない。
- 認証なし・メモリ内データのみのデモである。架空データを使い、セキュリティ修正をマージし CodeQL のアラート解消を確認してから Azure にデプロイする。公開後は実在の個人情報を入力しない。

## 各章のポイント

1. テンプレートから各自のリポジトリを作成して clone する。`dotnet --list-sdks` で .NET 10 SDK があること、`http://localhost:5244` のポートが空いていることを確認する。
2. Ask / Plan / Agent の違い、コンテキストの指定、コマンド承認、ブランチ・PR とレビューを説明する。社員登録・編集は演習で追加し、初期状態では未実装である。
3. Actions のビルド・テストと CodeQL を区別する。default setup と同梱の advanced workflow を重複させない。初回の main 分析結果、修正 PR、マージ後のアラート解消まで確認する。
4. チームリポジトリへの招待と Issue の背景・完了条件を扱う。必要に応じて Organization 管理者の支援を用意する。
5. Issue を Copilot coding agent に割り当て、PR のセッション、差分、テスト、レビューを確認する。チームメンバーが行った変更もレビューする。
6. Copilot 用のリポジトリ指示、CODEOWNERS、ルールセット、テンプレート、Dependabot を紹介する。
7. GHAS の未解決アラートがなく、最新の main で CodeQL が成功していることを確認して手動デプロイする。OIDC は GitHub Actions の Azure 認証であり、アプリのログイン機能ではない。作成したリソースを削除する。

## よくある問題

- **SDK が見つからない:** インストール後にターミナルを開き直す。`global.json` は .NET 10 SDK を要求する。
- **restore が失敗する:** NuGet へのネットワーク接続と組織のプロキシ設定を確認する。
- **CodeQL が出ない／失敗する:** ライセンス、code scanning の有効化、Actions の権限、workflow ログ、default setup との重複を確認する。PR の既存アラートと main のアラートを混同しない。
- **OIDC が失敗する:** Entra アプリの issuer、audience、`repo:<所有者>/<リポジトリ>:environment:production`、GitHub environment、ID 値、Azure のロール割り当てを確認する。
- **デプロイがブロックされる:** 最新 main と一致する CodeQL 成功結果、未解決アラート、演習用の未修正コードを確認する。回避せず修正する。
