# 3. Actions と GHAS で欠陥を見つける

ベースにはビルド・テスト用の `.github/workflows/ci.yml` と、C# を分析する `.github/workflows/codeql.yml` が含まれます。CodeQL は手動ビルドでアプリを解析します。

## セットアップと実行

1. リポジトリの **Settings → Code security** で GHAS / code scanning を有効にできることを確認します。利用できない場合はライセンスと権限を管理者に確認してください。
2. CodeQL の default setup が有効なら、重複しないよう無効にし、同梱の advanced workflow を使用します。Actions の実行が許可されていることも確認します。
3. **Actions → .NET CI** と **CodeQL analysis** を開き、`main` を選んでそれぞれ **Run workflow** を実行します。結果とログを確認します。
4. CodeQL 完了後、**Security → Code scanning** でウェルカム画面のクロスサイトスクリプティング（XSS）のアラートを確認します。結果が表示されない場合は分析対象・ライセンス・workflow ログを講師と確認し、未検出のままデプロイしないでください。

## 修正する

1. 作業用ブランチを作成し、アラートの入力から出力までの経路を読みます。`example/Pages/Welcome.cshtml` の `Html.Raw` は入力を HTML として出力します。
2. Copilot に修正を相談し、Razor の通常の HTML エンコードを使うよう変更します。見た目の表示を維持し、HTML を含む入力が実行されず文字として表示されることを確認します。
3. `dotnet test EmployeeWorkshop.sln` を実行し、修正の PR を作ります。CI と CodeQL が完了したら、変更をレビューしてマージします。
4. `main` の CodeQL が完了した後、**Security → Code scanning** でアラートが解消したことを確認します。既存の `main` のアラートは、PR が新たに導入したアラートとは表示が異なる場合があります。PR だけでなく `main` の結果も確認してください。

**修正・解消が確認できるまで Azure にデプロイしません。** ワークフローでは main の最新コミットの CodeQL 成功、未解決アラートの不在、演習用の未修正コードが残っていないことを確認します。

## 確認すること

- `.NET CI` はビルドとテスト、CodeQL はセキュリティ分析です。
- `uses:` のフル SHA はアクションのコードを固定します。更新するときは公式リリースの SHA を確認します。
- `permissions` は必要なジョブだけに必要な権限を指定します。
