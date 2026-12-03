# GitHub Copilot で社員管理アプリを育てる

C# / ASP.NET Core Razor Pages の共通ベースアプリを使い、GitHub Copilot と GitHub の開発フローを体験します。最初のアプリには架空の社員・申請一覧、申請の詳細とウェルカム画面があります。ウェルカム画面は演習では操作しません。チームで社員登録や利用申請などの課題を選び、1人1つ実装します。

まず [事前セットアップ](../README.md) を済ませてください。参加者側の Enterprise にある Organization で Internal リポジトリを作成し、GitHub Code Security と GitHub Secret Protection を利用できることを確認します。GitHub Copilot、GitHub Actions、ルールセット・セキュリティ・デプロイ保護の設定権限、および Azure の利用権限も確認してください。最初から別の参加者に PR をレビューしてもらいます。Git の基本は [こちら](../docs/intro-to-git.md) を参照できます。

**注意:** ベースアプリには演習用の意図的な欠陥があります。実在する社員情報や秘密情報は使わず、第3章の修正・確認が完了するまで Azure に公開しないでください。データはメモリ内のみで、再起動時に消えます。アプリに認証機能はありません。

## 進め方

1. [リポジトリを作り、main とシークレットを保護する](handson-steps/1-create-repo-with-cloud-agent.md)
2. [Copilot を設定し、機能追加を計画する](handson-steps/2-add-feature-with-copilot.md)
3. [GitHub Actions を作成し、GHAS で欠陥を修正する](handson-steps/3-static-analysis-with-actions.md)
4. [チームを組み、CODEOWNERS と Issue を作る](handson-steps/4-team-setup-and-issues.md)
5. [Issue を実装し、レビューする](handson-steps/5-implement-issue-and-review.md)
6. [GitHub と Copilot の Tips](handson-steps/6-tips-for-github-and-copilot.md)
7. [Azure App Service にデプロイする](handson-steps/7-deploy-to-azure.md)

[講師向けメモ](instructor-notes.md) も用意しています。

## ゴール

- VS Code と Copilot の Ask / Plan / Agent を使い分け、変更とコマンドを確認する
- ルールセットと secret scanning でリポジトリを保護し、Copilot の指示とスキルを共有する
- ブランチ、Issue、PR、Copilot coding agent とレビューを使って機能を追加する
- .NET のビルド・テスト用 workflow を作成し、CodeQL のトリガーを追加して分析結果を確認する
- Copilot に Bicep の検証・what-if・適用を依頼して Japan West に App Service を作り、CodeQL 確認後に OIDC でアプリを公開する
