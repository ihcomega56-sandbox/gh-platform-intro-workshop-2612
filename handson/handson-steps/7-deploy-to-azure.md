# 7. Azure App Service にデプロイする

第3章で `.github/workflows/codeql.yml` を有効化し、欠陥を修正して、`main` の CodeQL が成功しアラートが解消したことを先に確認します。デプロイ workflow は同梱済みで、手動で実行します。アプリにログイン機能はありません。公開 URL は他の人からアクセスできるため、架空データだけを使います。

## Azure の準備

1. [Azure portal](https://portal.azure.com/) にサインインし、利用するサブスクリプションを選びます。リソース作成とロール割り当て、Entra アプリ登録の権限がない場合は管理者に依頼します。
2. Azure CLI で `az login` と `az account show` を実行し、正しいサブスクリプションを確認します。ランタイムの提供状況は `az webapp list-runtimes --os linux` でも確認できます。
3. [infra/main.bicepparam](../../infra/main.bicepparam) の `webAppName` を世界で一意な名前に変更します。SKU の既定は `B1` で、`F1`（無料枠）にも変更できます。価格と提供状況を確認してください。
4. ハンズオン専用のリソースグループを日本のリージョンに作り、Bicep でデプロイします。次の `YOUR_RESOURCE_GROUP` は利用するリソースグループ名に置き換えてください。Linux の App Service plan と .NET 10 の Web アプリが作成されます。DB や追加サービスは不要です。

   ```sh
   az group create --name YOUR_RESOURCE_GROUP --location japaneast
   az deployment group create --resource-group YOUR_RESOURCE_GROUP --parameters infra/main.bicepparam
   ```

   `japaneast`（東日本）の代わりに `japanwest`（西日本）も指定できます。デプロイ前に `--what-if` を付けて変更内容を確認することもできます。

## GitHub のデプロイ保護を設定する

`production` environment を参照する workflow は、環境に制限がないと別ブランチからも Azure の認証を取得できます。workflow 内の `main` チェックだけでは防げません。次の設定を済ませてから Azure の認証を作成してください。

1. リポジトリの管理者は、第1・3・4章で設定した **Settings → Rules → Rulesets** の `main` 保護、PR・レビューとチェックの必須化、CODEOWNERS を確認します。`.github/workflows/` と `.github/scripts/` の変更もレビュー対象にし、保護ルールや environment の設定を変更できる管理者を限定します。
2. **Settings → Environments** に `production` を作成し、**Deployment branches and tags → Selected branches and tags** で `main` ブランチだけを許可します。`No restriction` や、保護ブランチ未設定の `Protected branches only` は使いません。
3. プランや権限の制限でブランチ保護または environment のブランチ制限を設定できない場合は、管理者に依頼します。設定できるまでは Azure の認証を作成せず、デプロイを行いません。[利用条件](https://docs.github.com/en/actions/reference/workflows-and-actions/deployments-and-environments#deployment-branches-and-tags) も確認してください。

## GitHub Actions の OIDC 認証を設定する

アプリの Entra ID ログインは作りません。ここで設定するのは GitHub Actions が Azure に短期間のトークンでサインインするための ID です。

1. [README](../../README.md#5-github-cli-と-azure-cli) に従って GitHub CLI にサインインします。次の `OWNER/REPO` を自分のリポジトリに置き換え、所有者 ID とリポジトリ ID を順に確認します。Windows PowerShell / macOS 共通です。

   ```sh
   gh api repos/OWNER/REPO --jq .owner.id
   gh api repos/OWNER/REPO --jq .id
   ```

2. 2026年7月15日以降に新規作成した GitHub.com リポジトリの標準 subject は、名前と上記 ID を含む次の形式です。名前の大文字・小文字、ID、`production` を実際の値に合わせます。

   ```text
   repo:OWNER@OWNER_ID/REPO@REPO_ID:environment:production
   ```

   古いリポジトリや OIDC subject をカスタマイズしたリポジトリでは形式が異なる場合があります。GitHub の OIDC 設定で実際の subject を確認してください。[不変 subject の説明](https://docs.github.com/en/actions/reference/security/oidc#immutable-subject-claims) も参照できます。
3. Entra ID の **アプリの登録** で、この演習専用のアプリを作成します。アプリケーション（クライアント）ID とディレクトリ（テナント）ID を控えます。
4. アプリ登録の **証明書とシークレット → フェデレーション資格情報 → 資格情報の追加** で、**Other issuer** を選択します。Issuer に `https://token.actions.githubusercontent.com`、Subject identifier に上で確認した正確な subject、Audience に `api://AzureADTokenExchange` を指定します。資格情報には任意の名前を付けます。GitHub 用の入力画面で名前のみから生成した subject を無条件に使わないでください。
5. 作成した **App Service** の **アクセス制御 (IAM)** で、上記アプリのサービスプリンシパルに **Contributor** を割り当てます。スコープはこの App Service に限定します。ロール割り当ての反映には時間がかかることがあります。
6. GitHub の `production` environment の **Secrets** に次を登録します。
   - `AZURE_CLIENT_ID`: アプリケーション（クライアント）ID
   - `AZURE_TENANT_ID`: ディレクトリ（テナント）ID
   - `AZURE_SUBSCRIPTION_ID`: Azure サブスクリプション ID
7. 同じ environment の **Variables** に `AZURE_RESOURCE_GROUP` と `AZURE_WEBAPP_NAME` を登録します。

設定の詳細は [GitHub の OIDC ガイド](https://docs.github.com/actions/how-tos/security-for-github-actions/security-hardening-your-deployments/configuring-openid-connect-in-azure) を参照してください。

## デプロイと削除

1. GitHub の **Actions → Deploy to Azure → Run workflow** で `main` を選び、手動実行します。ワークフローは最新の `main`、そのコミットの CodeQL 成功と解析結果の処理完了、未解決アラートと演習用の未修正コードがないことを確認します。解析結果の反映待ちや `main` の更新で失敗した場合は、最新の `main` で再分析し、結果を確認してから再実行します。
2. 成功したら Azure portal の App Service の既定ドメインをブラウザーで開き、社員一覧と申請画面を確認します。GitHub や Azure のログに認証情報を貼り付けないでください。
3. 終了したら、**この演習専用**のリソースグループを Azure portal から削除します。対象を確認し、ほかのリソースが含まれるグループは削除しないでください。演習用の Entra アプリ登録と GitHub environment も不要になったら削除します。

リソースグループを削除すると、そのグループ内の App Service と App Service plan も削除されます。削除が完了したことと、課金対象が残っていないことを確認してください。
