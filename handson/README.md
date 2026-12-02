# GitHub Copilot で社員管理アプリを育てる

C# / ASP.NET Core Razor Pages の共通ベースアプリを使い、GitHub Copilot と GitHub の開発フローを体験します。最初のアプリには架空の社員・申請一覧とウェルカム画面があります。社員の登録・編集と新しいシステム利用申請は演習で追加します。

まず [事前セットアップ](../README.md) を済ませてください。private で実施する場合は GitHub Code Security を有効にした Organization 所有リポジトリが必要です。GitHub Copilot、GitHub Actions、デプロイ保護の設定権限、および Azure の利用権限も確認してください。Git の基本は [こちら](../docs/intro-to-git.md) を参照できます。

**注意:** ベースアプリには演習用の意図的な欠陥があります。実在する社員情報や秘密情報は使わず、第3章の修正・確認が完了するまで Azure に公開しないでください。データはメモリ内のみで、再起動時に消えます。アプリに認証機能はありません。

## 進め方

1. [テンプレートからリポジトリを作り、アプリを起動する](handson-steps/1-create-repo-with-cloud-agent.md)
2. [Copilot と PR で社員管理機能を追加する](handson-steps/2-add-feature-with-copilot.md)
3. [GitHub Actions を作成し、GHAS で欠陥を修正する](handson-steps/3-static-analysis-with-actions.md)
4. [チームを組み、Issue を作る](handson-steps/4-team-setup-and-issues.md)
5. [Issue を実装し、レビューする](handson-steps/5-implement-issue-and-review.md)
6. [GitHub と Copilot の Tips](handson-steps/6-tips-for-github-and-copilot.md)
7. [Azure App Service にデプロイする](handson-steps/7-deploy-to-azure.md)

[講師向けメモ](instructor-notes.md) も用意しています。

## ゴール

- VS Code と Copilot の Ask / Plan / Agent を使い分け、変更とコマンドを確認する
- ブランチ、Issue、PR、Copilot coding agent とレビューを使って機能を追加する
- .NET のビルド・テスト用 workflow を作成し、CodeQL のトリガーを追加して分析結果を確認する
- 演習用のセキュリティ欠陥を修正し、修正済みのアプリを OIDC で Azure にデプロイする
