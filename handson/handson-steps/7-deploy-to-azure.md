# 7. Azure App Service にデプロイする

この章では GitHub Copilot に Bicep の確認・検証・適用を依頼し、Azure App Service を作成します。Bicep が作るのは Linux App Service plan と .NET 10 Web App です。アプリ本体の公開は、CodeQL の確認後に既存の保護付き GitHub Actions workflow から行います。アプリにログイン機能はないため、架空データだけを使ってください。

## 人が先に行うこと

1. Azure CLI をインストールし、ターミナルで `az login` を実行してブラウザーからサインインします。Copilot にパスワードやアクセストークンを貼り付けないでください。
2. `az account show --query "{name:name,id:id}" -o table` で利用するサブスクリプション名を確認します。複数ある場合は、自分で正しいものを選び、必要なら `az account set --subscription "<サブスクリプション ID>"` を実行します。サブスクリプションや料金を判断できない場合は、講師・管理者に確認してください。
3. App Service とリソースグループを作成できる Azure 権限があること、利用料金を了承していることを確認します。既定 SKU の `B1` は課金対象です。`F1` は無料枠ですが制限があります。料金・クォータ・組織ポリシーを確認して、使う SKU を決めてください。
4. 世界で一意な Web アプリ名を決めます。`webAppName` は `azurewebsites.net` のホスト名にもなるため、他の人が使っている名前は選べません。参加者のリポジトリの `infra/main.bicepparam` にある `webAppName` を変更します。同梱の名前は例であり、そのままでは使用できない場合があります。
5. デプロイ先は演習専用の**新規**リソースグループにし、リージョンは **Japan West (`japanwest`)** を使います。同名のグループが既にある場合は使い回さず、別の名前を決めてください。リソースグループの場所は後から変更できません。

`infra/main.bicep` はリソースグループ内のリソースを管理し、リソースグループ自体は作成しません。`validate` と `what-if` の前に、作成を承認してグループを用意する必要があります。

## Copilot に Bicep の適用を依頼する

参加者のリポジトリを VS Code で開き、Copilot Chat の Agent に次のように依頼します。`<...>` は自分で決めた値に置き換えてください。

> このリポジトリの `infra/main.bicep` と `infra/main.bicepparam` を確認し、Japan West (`japanwest`) に Employee Workshop をデプロイしてください。まず `az account show` の結果を示して、対象サブスクリプションが正しいか私に確認してください。演習専用の新規リソースグループ `<RESOURCE_GROUP>` が存在しないことを確認し、既に存在する場合は使い回さず停止して私に確認してください。`webAppName` は `<UNIQUE_WEB_APP_NAME>`、SKU は私が選んだ `<B1_OR_F1>` にします。Bicep の build を実行し、リソースグループの名前とリージョンを示して作成前に私の承認を求めてください。承認後に `az group create` でグループを作成し、その後 Bicep の validate と what-if を実行して、変更内容と料金上の注意点を説明してください。変更が App Service plan と Web App の新規作成だけで、削除や予期しない変更がないことを確認し、Bicep の適用前に改めて私の承認を求めてください。承認後に Bicep deployment を実行し、完了状態と出力されたホスト名を確認してください。既存リソースグループやアプリを削除せず、アプリのコード公開は行わないでください。

人は Copilot の説明を読み、**サブスクリプションと新規リソースグループの作成、SKU・費用、what-if の差分、Bicep の適用**を確認します。権限不足、クォータ超過、Policy 拒否が出た場合は Copilot に理由を調べさせ、別リージョンや SKU へ勝手に切り替えず講師・管理者と決めてください。

コマンドを自分で確認したい場合の流れは次のとおりです。VS Code のターミナルで参加者のリポジトリのルートを開き、`<RESOURCE_GROUP>` は `<` と `>` を含めて実際のグループ名に置き換えます。`webAppName` は上で決めた値を `infra/main.bicepparam` に設定します。コマンドは Windows PowerShell / macOS 共通です。

```sh
az bicep build --file infra/main.bicep --stdout
az group exists --name <RESOURCE_GROUP>
```

`--stdout` を付けると、コンパイル結果は画面に出力され、`infra/main.json` は生成されません。

`az group exists` が `false` であることを確認し、グループの作成を承認してから実行します。`true` の場合は既存グループを使わず別の名前を決めます。確認コマンドが失敗した場合も作成せず、原因を解消してください。

```sh
az group create --name <RESOURCE_GROUP> --location japanwest
```

作成が成功したら検証を行い、検証が成功した場合に what-if で差分を確認します。いずれかが失敗した場合は原因を解消してから先に進んでください。

```sh
az deployment group validate --resource-group <RESOURCE_GROUP> --template-file infra/main.bicep --parameters infra/main.bicepparam
az deployment group what-if --resource-group <RESOURCE_GROUP> --template-file infra/main.bicep --parameters infra/main.bicepparam
```

what-if で App Service plan と Web App の新規作成だけであり、削除や予期しない変更がないことと費用を確認します。子リソースも表示されるため、件数だけでなくリソース名と変更内容を確認してください。問題がなければ、Copilot に別途承認したうえで適用を依頼するか、次を実行します。

```sh
az deployment group create --resource-group <RESOURCE_GROUP> --template-file infra/main.bicep --parameters infra/main.bicepparam
```

出力の `properties.provisioningState` が `Succeeded` であることと、`outputs` の `webAppName` と `defaultHostName` が意図した値であることを確認します。`defaultHostName` はホスト名なので、URL として使うときは先頭に `https://` を付けます。Azure portal のリソースグループでも、App Service plan と Web App を確認できます。

Bicep の適用だけではアプリのコードは公開されません。作成したリソースに、別のリポジトリから GitHub Actions でアプリを公開することもできます。その場合も、後述の環境設定と認証はデプロイを実行するリポジトリに用意します。URL はアプリを公開した後に確認します。

## GitHub Actions からアプリを公開する

この手順は Bicep 適用とは別です。workflow は `main` 限定で、最新 `main` の CodeQL 成功、解析結果の反映完了、未解決アラートがないことを確認します。条件を満たさない場合は回避せず、原因を直してください。

人が行う設定:

1. 第1・3・4章で設定した `main` の ruleset、レビュー・必須チェック、CODEOWNERS を確認します。`.github/workflows/` と `.github/scripts/` の変更もレビュー対象にし、設定変更できる管理者を限定してください。
2. GitHub **Settings → Environments** で `production` を作成し、**Deployment branches and tags → Selected branches and tags** で `main` だけを許可します。`No restriction` は使いません。
3. Organization の管理者が Entra ID に演習用アプリ登録と GitHub Actions 用の federated credential を作り、Azure リソースへの必要なロールを割り当てます。Issuer は `https://token.actions.githubusercontent.com`、Audience は `api://AzureADTokenExchange` です。Subject は GitHub が実際に発行する値を確認して設定します。Copilot に認証情報を貼らず、利用できる権限がなければ管理者に依頼してください。
   Azure ロールは可能な範囲で演習専用のリソースグループに限定し、サブスクリプション全体や不要な管理権限を付与しないでください。
4. `production` environment の **Secrets** に `AZURE_CLIENT_ID`、`AZURE_TENANT_ID`、`AZURE_SUBSCRIPTION_ID` を、**Variables** に `AZURE_RESOURCE_GROUP` と `AZURE_WEBAPP_NAME` を登録します。
5. GitHub の **Actions → Deploy to Azure → Run workflow** で `main` を選んで実行します。CodeQL やデプロイ確認で失敗したら、ログの原因を Copilot と調べて修正し、ゲートを無効化せず再実行してください。

[GitHub の OIDC ガイド](https://docs.github.com/actions/how-tos/security-for-github-actions/security-hardening-your-deployments/configuring-openid-connect-in-azure)も参照できます。

## 確認と後片付け

公開後、ブラウザーで Web App の HTTPS URL を開き、社員一覧と申請画面を確認します。実在の社員情報や秘密情報は入力しないでください。
演習中は、可能な場合に App Service のアクセス制限やネットワーク制限、Azureのアクセスログを確認し、想定外の公開範囲やアクセスがないかを確認してください。

演習後は、人が Azure portal で対象が**この演習専用のリソースグループ**であることを確認してから削除します。削除すると App Service と App Service plan も削除されます。別用途のリソースがあるグループは削除せず、削除後に課金対象が残っていないことを確認してください。`production` environment と演習用 Entra アプリ登録も不要になったら、管理者と確認して削除します。
