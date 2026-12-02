# 7. Azure App Service にデプロイする

第3章の欠陥を修正し、`main` の CodeQL が成功してアラートが解消したことを先に確認します。アプリにログイン機能はありません。公開 URL は他の人からアクセスできるため、架空データだけを使います。

## Azure の準備

1. [Azure portal](https://portal.azure.com/) にサインインし、利用するサブスクリプションを選びます。リソース作成とロール割り当て、Entra アプリ登録の権限がない場合は管理者に依頼します。
2. Azure CLI で `az login` と `az account show` を実行し、正しいサブスクリプションを確認します。ランタイムの提供状況は `az webapp list-runtimes --os linux` でも確認できます。
3. [infra/main.bicepparam](../../infra/main.bicepparam) の `webAppName` を世界で一意な名前に変更します。SKU の既定は `B1` で、`F1`（無料枠）にも変更できます。価格と提供状況を確認してください。
4. ハンズオン専用のリソースグループを日本のリージョンに作り、Bicep でデプロイします。Linux の App Service plan と .NET 10 の Web アプリが作成されます。DB や追加サービスは不要です。

   ```bash
   az group create --name <リソースグループ名> --location japaneast
   az deployment group create --resource-group <リソースグループ名> --parameters infra/main.bicepparam
   ```

   `japaneast`（東日本）の代わりに `japanwest`（西日本）も指定できます。デプロイ前に `--what-if` を付けて変更内容を確認することもできます。

## GitHub Actions の OIDC 認証を設定する

アプリの Entra ID ログインは作りません。ここで設定するのは GitHub Actions が Azure に短期間のトークンでサインインするための ID です。

1. Entra ID の **アプリの登録** で、この演習専用のアプリを作成します。アプリケーション（クライアント）ID とディレクトリ（テナント）ID を控えます。
2. アプリ登録の **証明書とシークレット → フェデレーション資格情報** で GitHub Actions 用の資格情報を追加します。対象の Organization / リポジトリと environment 名 `production` を指定します。issuer は `https://token.actions.githubusercontent.com`、audience は `api://AzureADTokenExchange`、subject は `repo:<所有者>/<リポジトリ>:environment:production` になります。大文字・小文字も含め実際の名前に一致させます。
3. 作成した **App Service** の **アクセス制御 (IAM)** で、上記アプリのサービスプリンシパルに **Contributor** を割り当てます。スコープはこの App Service に限定します。ロール割り当ての反映には時間がかかることがあります。
4. GitHub リポジトリの **Settings → Environments** に `production` を作成します。環境の **Secrets** に次を登録します。
   - `AZURE_CLIENT_ID`: アプリケーション（クライアント）ID
   - `AZURE_TENANT_ID`: ディレクトリ（テナント）ID
   - `AZURE_SUBSCRIPTION_ID`: Azure サブスクリプション ID
5. 同じ environment の **Variables** に `AZURE_RESOURCE_GROUP` と `AZURE_WEBAPP_NAME` を登録します。

設定の詳細は [GitHub の OIDC ガイド](https://docs.github.com/actions/how-tos/security-for-github-actions/security-hardening-your-deployments/configuring-openid-connect-in-azure) を参照してください。

## デプロイと削除

1. GitHub の **Actions → Deploy to Azure → Run workflow** で `main` を選び、手動実行します。ワークフローは最新の `main`、CodeQL の成功、未解決アラートと演習用の未修正コードがないことを確認します。チェックに失敗した場合は原因を修正し、再分析してから再実行します。
2. 成功したら Azure portal の App Service の既定ドメインをブラウザーで開き、社員一覧と申請画面を確認します。GitHub や Azure のログに認証情報を貼り付けないでください。
3. 終了したら、**この演習専用**のリソースグループを Azure portal から削除します。対象を確認し、ほかのリソースが含まれるグループは削除しないでください。演習用の Entra アプリ登録と GitHub environment も不要になったら削除します。

リソースグループを削除すると、そのグループ内の App Service と App Service plan も削除されます。削除が完了したことと、課金対象が残っていないことを確認してください。
