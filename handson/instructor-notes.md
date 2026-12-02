# 講師用メモ

## 事前準備

- 元リポジトリで **Template repository** を有効にし、参加者がテンプレートを利用できることを確認する。private で実施する場合は GitHub Code Security が有効な Organization 所有リポジトリが必要。個人所有の private リポジトリでは code scanning を利用できない。
- 参加者の Copilot coding agent / code review、Actions、code scanning、Organization ポリシーを確認する。`production` environment のブランチ制限と `main` 保護に必要なプラン・管理権限も確認する。Actions の利用量、Copilot の利用枠、Azure の料金にも注意する。
- Windows と macOS で [セットアップ](../README.md) とアプリの実行手順を確認する。Azure のサブスクリプション、App Service 作成、Entra アプリ登録とフェデレーション、ロール割り当てを許可する権限を事前に確認する。
- 初期アプリの `Welcome.cshtml` には演習用の XSS がある。事前確認では第3章の手順で CodeQL のひな形を有効化し、参加者と同等の GitHub 環境でアラートが出ることを確認する。検出できない場合は未検証として扱い、原因を解消するまでデプロイしない。
- 認証なし・メモリ内データのみのデモである。架空データを使い、セキュリティ修正をマージし CodeQL のアラート解消を確認してから Azure にデプロイする。公開後は実在の個人情報を入力しない。

## 各章のポイント

1. テンプレートから各自のリポジトリを作成して clone する。`dotnet --list-sdks` で .NET 10 SDK があること、`http://localhost:5244` のポートが空いていることを確認する。
2. Ask / Plan / Agent の違い、コンテキストの指定、コマンド承認、ブランチ・PR とレビューを説明する。社員登録・編集は演習で追加し、初期状態では未実装である。
3. 参加者が CI を作成し、CodeQL のひな形にトリガーを追加して有効化する。第3章より前の PR では教材の CI / CodeQL は実行されない。default setup と advanced workflow を重複させず、workflow を main にマージしてから初回分析、修正 PR、マージ後のアラート解消まで確認する。
4. チームリポジトリへの招待と Issue の背景・完了条件を扱う。必要に応じて Organization 管理者の支援を用意する。
5. Issue を Copilot coding agent に割り当て、PR のセッション、差分、テスト、レビューを確認する。チームメンバーが行った変更もレビューする。
6. Copilot 用のリポジトリ指示、CODEOWNERS、ルールセット、テンプレート、Dependabot を紹介する。
7. GHAS の未解決アラートがなく、最新の main で CodeQL が成功していることを確認して手動デプロイする。OIDC は GitHub Actions の Azure 認証であり、アプリのログイン機能ではない。作成したリソースを削除する。

## よくある問題

- **SDK が見つからない:** インストール後にターミナルを開き直す。`global.json` は .NET 10 SDK を要求する。
- **restore が失敗する:** NuGet へのネットワーク接続と組織のプロキシ設定を確認する。
- **CodeQL が出ない／失敗する:** ライセンス、code scanning の有効化、Actions の権限、workflow ログ、default setup との重複を確認する。PR の既存アラートと main のアラートを混同しない。
- **OIDC が失敗する:** Entra アプリの issuer、audience、実際の subject（新規リポジトリは通常 `repo:<所有者>@<所有者ID>/<リポジトリ>@<リポジトリID>:environment:production`）、GitHub environment、ID 値、Azure のロール割り当てを確認する。
- **デプロイがブロックされる:** 最新 `main` に対する CodeQL workflow の成功と対応する解析結果の処理完了、未解決アラート、演習用の未修正コードを確認する。解析結果の反映が遅れている場合は待って再実行する。回避せず修正する。
