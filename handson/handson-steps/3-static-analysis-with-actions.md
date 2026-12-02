# 3. Actions を作成し、GHAS で欠陥を見つける

この章では .NET のビルド・テスト用 workflow を一から作成し、同梱の CodeQL ひな形にトリガーを追加します。第2章までの PR では、教材の CI / CodeQL はまだ実行されません。

## ビルド・テスト用 workflow を作成する

1. 作業用ブランチを作り、Copilot に次のように依頼します。

   ```text
   .NET 10 の GitHub Actions workflow「.NET CI」を .github/workflows/ci.yml に作成してください。
   main への push、main を対象とする pull request、手動実行で動かし、
   EmployeeWorkshop.sln を restore、build、test してください。
   デプロイ確認スクリプトのテスト tests/verify-deployment-gate.sh も実行してください。
   必要最小限の permissions を設定し、アクションは信頼できるリリースのフル SHA に固定してください。
   ```

2. 生成されたファイルの内容と、実行条件・権限・コマンドを確認します。以下は実装例です。コピーして作成しても構いません。

   ```yaml
   name: .NET CI
   on:
     push:
       branches: [main]
     pull_request:
       branches: [main]
     workflow_dispatch:

   permissions:
     contents: read

   jobs:
     build-test:
       runs-on: ubuntu-latest
       steps:
         - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
         - uses: actions/setup-dotnet@0f4a354dd5547a28c70b7853dbd95d5b67886e73 # v6.1.0
           with:
             dotnet-version: 10.0.x
         - run: bash tests/verify-deployment-gate.sh
         - run: dotnet restore EmployeeWorkshop.sln
         - run: dotnet build EmployeeWorkshop.sln --no-restore
         - run: dotnet test EmployeeWorkshop.sln --no-build --no-restore
   ```

## CodeQL にトリガーを追加する

1. リポジトリの **Settings → Code security** で code scanning を有効にできることを確認します。private の場合は GitHub Code Security が有効な Organization 所有リポジトリが必要です。利用できない場合はライセンスと権限を管理者に確認してください。
2. CodeQL の default setup が有効なら、重複しないよう無効にします。Actions の実行が許可されていることも確認します。
3. `.github/workflows/codeql.yml.disabled` を開き、`name:` の下に次のトリガーを追加します。ひな形には分析の手順と必要な権限が設定されています。

   ```yaml
   on:
     push:
       branches: [main]
     pull_request:
       branches: [main]
     workflow_dispatch:
   ```

4. ファイル名を `.github/workflows/codeql.yml` に変更します。トリガーを追加する前の `.disabled` ファイルは GitHub Actions の workflow として読み込まれず、PR のチェックも実行されません。不完全な `.yml` を残さないため、トリガーの追加と名前の変更を同じコミットに含めます。

## 実行して欠陥を確認する

1. CI と CodeQL の変更をコミット・push し、`main` 向けの PR を作ります。PR の **Checks** でビルド・テストと `CodeQL` の結果・ログを確認し、第1章で招待した別の参加者に承認してもらってからマージします。
2. マージ後、`main` への push で開始した **Actions → .NET CI** と **CodeQL analysis** の完了を待ちます。必要なら `main` を選び、それぞれ **Run workflow** で手動実行できます。CodeQL は手動ビルドでアプリを解析します。
3. CodeQL 完了後、**Security → Code scanning** でウェルカム画面のクロスサイトスクリプティング（XSS）のアラートを確認します。結果が表示されない場合は分析対象・ライセンス・workflow ログを講師と確認し、未検出のままデプロイしないでください。
4. リポジトリ管理者は第1章の `protect-main` ルールセットを編集し、**Require status checks to pass** を有効にします。先ほど実際に実行されたビルド・テストと CodeQL のチェックを選びます。実装例のジョブ名は `build-test` と `CodeQL` です。候補が表示されない場合は実行完了を待ち、チェック名を確認してください。以後の PR ではこれらの成功を確認します。

## 修正する

1. 作業用ブランチを作成し、アラートの入力から出力までの経路を読みます。`example/Pages/Welcome.cshtml` の `Html.Raw` は入力を HTML として出力します。
2. Copilot に修正を相談し、Razor の通常の HTML エンコードを使うよう変更します。見た目の表示を維持し、HTML を含む入力が実行されず文字として表示されることを確認します。
3. `dotnet test EmployeeWorkshop.sln` を実行し、修正の PR を作ります。CI と CodeQL が完了したら、変更をレビューしてマージします。
4. `main` の CodeQL が完了した後、**Security → Code scanning** でアラートが解消したことを確認します。既存の `main` のアラートは、PR が新たに導入したアラートとは表示が異なる場合があります。PR だけでなく `main` の結果も確認してください。

**修正・解消が確認できるまで Azure にデプロイしません。** 同梱のデプロイ workflow は、最新の `main` のコミットについて CodeQL workflow が成功し、対応する解析結果の処理が完了していること、未解決アラートと演習用の未修正コードがないことを確認します。

## 確認すること

- `.NET CI` はビルドとテスト、CodeQL はセキュリティ分析です。
- `uses:` のフル SHA はアクションのコードを固定します。更新するときは公式リリースの SHA を確認します。
- `permissions` は必要なジョブだけに必要な権限を指定します。
