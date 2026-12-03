# 講師用メモ

## 事前準備

- 最新の教材を配布元に反映し、参加者が ZIP を取得できることを確認する。アクセスできない場合は組織のポリシーに従って ZIP を配布する。ZIP には配布元に反映済みの内容だけが含まれる。
- workflow のひな形は `participant-repo/.github` にあり、教材配布元の workflow としては実行されない。参加者のリポジトリでは `.github` がルートに置かれることを確認する。
- 参加者側 Enterprise の Organization で Internal リポジトリの作成・初回 push と GitHub Code Security / GitHub Secret Protection を利用できることを確認する。Internal の公開範囲と、既定の ruleset や push 制限も事前に確認する。
- Organization の MFA、組織外コラボレーターの制限、workflow・ルール・環境変更のレビュー、シークレット露出時の失効・ローテーション手順を事前に確認する。
- 参加者の Copilot coding agent / code review、Actions、code scanning、secret scanning・push protection、Organization ポリシーを確認する。ルールセット、`production` environment のブランチ制限、メンバー招待に必要なプラン・管理権限も確認する。Actions の利用量、Copilot の利用枠、Azure の料金にも注意する。
- 第1章から各リポジトリに、PR 作成者以外で write 以上の権限を持つ参加者を招待する。自分の PR は自分で承認できないため、レビューできる人がいなければ講師・管理者が調整する。
- Windows と macOS で [セットアップ](../README.md) とアプリの実行手順を確認する。参加者が Azure CLI でサインインし、対象サブスクリプションを選べること、演習用リソースグループと App Service を作成できる権限があることを確認する。GitHub Actions の OIDC 公開まで行う場合に限り、Entra アプリ登録・フェデレーション・Azure ロール割り当ての管理者権限も確認する。
- 初期アプリの `Welcome.cshtml` には演習用の XSS がある。事前確認では第3章の手順で CodeQL のひな形を有効化し、参加者と同等の GitHub 環境でアラートが出ることを確認する。検出できない場合は未検証として扱い、原因を解消するまでデプロイしない。
- 認証なし・メモリ内データのみのデモである。架空データを使い、セキュリティ修正をマージし CodeQL のアラート解消を確認してからアプリを公開する。公開後は実在の個人情報を入力しない。

## 各章のポイント

1. ZIP の `participant-repo` の中身を空のリポジトリにコピーし、隠しファイルを含めて初回 push する。各自のリポジトリにレビュアーを招待し、`main` の PR・1件の承認、削除・force push の保護と secret scanning・push protection を設定する。CI と CODEOWNERS の必須化は後の章で行う。`dotnet --list-sdks` とポートを確認する。
2. custom instructions と skill を作り、Ask / Plan / Agent、要件の具体化、PR と別の参加者によるレビューを体験する。第4章の5課題から重複しないよう選んで計画し、実装は第5章で行う。
3. 参加者が CI を作成し、CodeQL のひな形にトリガーを追加して有効化する。第3章より前の PR では教材の CI / CodeQL は実行されない。default setup と advanced workflow を重複させず、workflow を main にマージしてから初回分析する。実際に実行された CI / CodeQL を必須チェックに追加し、修正 PR とマージ後のアラート解消を確認する。
4. チームリポジトリに全員を招待し、CODEOWNERS を PR で追加・マージしてからオーナー承認を必須化する。5課題から重複なく1人1つ選び、Plan モードで各自の要件・計画を整理して Issue に記載する。
5. 選んだ Issue の少なくとも1つを Copilot coding agent に割り当て、残りは各自が Agent で実装する。PR、テスト、オーナーによるレビューと、重複ファイルのマージ順を確認する。
6. パス別指示やプロンプトファイルなどの追加設定と、テンプレート、Dependabot を紹介する。不要な設定の重複は避ける。
7. Copilot に Bicep を確認・検証させ、Japan West (`japanwest`) の専用リソースグループへ適用する。人には Azure サインイン、サブスクリプション・一意なアプリ名・SKUと料金の決定、what-if の確認、適用承認が必要。B1 は課金対象、F1 は制限付き無料枠である。Bicep はインフラだけを作るため、GHAS のアラート解消と最新 `main` の CodeQL 成功後に、保護された GitHub Actions workflow でアプリを公開する。OIDC は workflow の Azure 認証であり、アプリのログイン機能ではない。作成したリソースは人が対象を確認して削除する。

## 第7章: GitHub Actions の Azure 認証設定

講師がドライランする際の手順。対象は **Actions を実行する参加者用リポジトリ**であり、教材配布元とは限らない。Azure 側の演習専用リソースグループと Web App は第7章の Bicep 手順で作成済みとする。GitHub と Azure の設定に必要な権限がなければ管理者に依頼する。

`production` はこの教材の GitHub environment 名であり、本番 Azure 環境を意味しない。名前を変更する場合は workflow、GitHub environment、Entra の Subject を揃える。ここでは教材どおり `production` を使う。

### 1. GitHub environment を作る

1. 参加者用リポジトリの **Settings → Environments → New environment** で `production` を作成する。
2. **Deployment branches and tags → Selected branches and tags** で `main` だけを許可する。`No restriction` は使わない。

### 2. GitHub が発行する Subject を確認する

Subject の形式はリポジトリや Organization の OIDC 設定によって異なる。以下の一時 workflow はトークンを表示せず `sub` だけを表示する。

1. 参加者用リポジトリに `.github/workflows/check-oidc.yml` を作成する。保護された `main` には通常の PR・レビュー手順でマージする。

   ```yaml
   name: Check OIDC subject
   on:
     workflow_dispatch:

   permissions: {}

   jobs:
     check:
       runs-on: ubuntu-latest
       environment: production
       permissions:
         id-token: write
       steps:
         - name: Show subject only
           run: |
             node <<'NODE'
             const url = new URL(process.env.ACTIONS_ID_TOKEN_REQUEST_URL);
             url.searchParams.set('audience', 'api://AzureADTokenExchange');
             fetch(url, {
               headers: { Authorization: `Bearer ${process.env.ACTIONS_ID_TOKEN_REQUEST_TOKEN}` }
             }).then(async response => {
               if (!response.ok) throw new Error(`OIDC request failed: ${response.status}`);
               const { value } = await response.json();
               const payload = JSON.parse(Buffer.from(value.split('.')[1], 'base64url'));
               console.log('sub:', payload.sub);
             }).catch(error => {
               console.error(error.message);
               process.exitCode = 1;
             });
             NODE
   ```

2. **Actions → Check OIDC subject → Run workflow** で `main` を選び、ログの `sub` を控える。トークンや認証情報をログや Copilot に貼らない。
3. 確認後、一時 workflow を通常の PR・レビュー手順で削除する。削除のマージで `main` が更新されるため、デプロイ前に最新 `main` で CodeQL を再実行し、解析結果の反映を確認する。

この確認は対象のデプロイ workflow と同じリポジトリ・environment を使う。Organization が workflow 固有の値などを Subject に含めるカスタマイズをしている場合は、デプロイジョブ自体の `sub` を安全に確認し、そちらを設定する。

### 3. Azure portal でアプリ登録とフェデレーション資格情報を作る

1. **Microsoft Entra ID → アプリの登録 → 新規登録**で、例えば `workshop-github-deploy` という名前を付け、**この組織ディレクトリのみに含まれるアカウント**を選択して登録する。
2. アプリの**概要**で **アプリケーション（クライアント）ID** と **ディレクトリ（テナント）ID** を控える。
3. **証明書とシークレット → フェデレーション資格情報 → 資格情報の追加**で **Other issuer（その他の発行者）**を選ぶ。
4. 次の値を入力して追加する。
   - Issuer: `https://token.actions.githubusercontent.com`
   - Subject: 手順 2 で確認した `sub`
   - Audience: `api://AzureADTokenExchange`
   - 名前: 例 `github-workshop-production`

OIDC のためにクライアントシークレットやパスワードを作成する必要はない。

### 4. Azure portal でデプロイ権限を割り当てる

1. 演習専用リソースグループの **アクセス制御 (IAM) → 追加 → ロールの割り当ての追加**を開く。
2. **Website Contributor** を選び、メンバーに手順 3 のアプリのサービスプリンシパルを指定して割り当てる。見つからない場合は、対象テナントにサービスプリンシパルが存在することとロール割り当て権限を確認する。
3. リソースグループの概要にある **サブスクリプション ID** を控える。

Website Contributor は Web App の変更も可能なため、演習専用リソースグループ以下に限定する。サブスクリプション全体や不要な管理権限を付与しない。

### 5. GitHub に値を登録し、デプロイする

参加者用リポジトリの **Settings → Environments → production** で、次の値を登録する。

| 登録先 | 名前 | 値 |
|---|---|---|
| Environment secrets | `AZURE_CLIENT_ID` | アプリケーション（クライアント）ID |
| Environment secrets | `AZURE_TENANT_ID` | ディレクトリ（テナント）ID |
| Environment secrets | `AZURE_SUBSCRIPTION_ID` | サブスクリプション ID |
| Environment variables | `AZURE_RESOURCE_GROUP` | 演習用リソースグループ名 |
| Environment variables | `AZURE_WEBAPP_NAME` | 作成済み Web App 名 |

**Actions → Deploy to Azure → Run workflow** で `main` を選んで実行する。最新 `main` の CodeQL 成功・解析結果の反映・未解決アラートなしなどの条件を満たさない場合は、ゲートを無効化せず原因を解消する。

演習後は対象を確認して演習専用リソースグループを削除し、不要になった `production` environment と Entra アプリ登録も管理者と確認して削除する。

## よくある問題

- **SDK が見つからない:** インストール後にターミナルを開き直す。`global.json` は .NET 10 SDK を要求する。
- **restore が失敗する:** NuGet へのネットワーク接続と組織のプロキシ設定を確認する。
- **CodeQL が出ない／失敗する:** ライセンス、code scanning の有効化、Actions の権限、workflow ログ、default setup との重複を確認する。PR の既存アラートと main のアラートを混同しない。
- **PR をマージできない:** 必須レビューを PR 作成者以外の write 権限を持つメンバーが承認したか、CODEOWNERS が base の `main` にあるか、必須チェックが実行され成功したかを確認する。ルールを bypass せず講師・管理者に相談する。
- **OIDC が失敗する:** Entra アプリの issuer、audience、実際の subject（新規リポジトリは通常 `repo:<所有者>@<所有者ID>/<リポジトリ>@<リポジトリID>:environment:production`）、GitHub environment、ID 値、Azure のロール割り当てを確認する。
- **デプロイがブロックされる:** 最新 `main` に対する CodeQL workflow の成功と対応する解析結果の処理完了、未解決アラート、演習用の未修正コードを確認する。解析結果の反映が遅れている場合は待って再実行する。回避せず修正する。
- **Bicep の適用がクォータや Policy で失敗する:** Copilot にエラーの意味と不足権限・クォータを確認させる。App Service plan のクォータはリージョンや SKU によって異なり、検証で利用可能数が `0` と表示される場合がある。リージョンや SKU を勝手に切り替えず、代替案を講師・管理者と決めてから再検証する。
