# GitHub Copilot ハンズオン：社員管理アプリ

C# / ASP.NET Core と GitHub Copilot を使い、社員管理アプリの土台に機能を追加しながら、Pull Request、GitHub Actions、セキュリティチェック、チーム開発を体験します。最後に Azure App Service にデモをデプロイします。

- [ハンズオン手順](handson/README.md)
- [Git の基本的な考え方](docs/intro-to-git.md)

教材を ZIP で入手したら、第1章の手順に従い、[participant-repo](participant-repo/) の中身を各自のリポジトリにコピーします。手順書は参加者のリポジトリには含めず、展開した教材または講師の案内から参照します。

## 事前に用意するもの

- Windows 10/11 または macOS、インターネット接続、ブラウザー
- GitHub アカウントと GitHub Copilot の利用権限。Copilot coding agent、Copilot code review、GitHub Actions を利用できること
- 教材の ZIP を入手でき、参加者側の Enterprise の Organization に Internal リポジトリを作成できること。Internal は同じ Enterprise 内のメンバーに広く見えるため、公開範囲と組織のポリシーを確認してください
- Internal または Private リポジトリで GitHub Code Security と GitHub Secret Protection を利用できること。ライセンスやポリシーは管理者に確認してください
- GitHub リポジトリでルールセット、セキュリティ設定、environment のデプロイ元ブランチ制限を設定できるプラン・管理権限。各自の PR を承認できる別の参加者をレビュアーとして招待できること
- Azure サブスクリプションと、リソースの作成・ロール割り当て・OIDC 認証設定に必要な権限。権限がない場合は管理者に相談してください

組織では MFA を必須にし、組織外のコラボレーター追加を制限します。リポジトリの workflow、ルールセット、環境やデプロイ設定は変更をレビューし、シークレットが露出した場合は発行元で失効・ローテーションします。

Azure リソースや GitHub Actions の利用には料金が発生する場合があります。組織のポリシーと料金を事前に確認し、ハンズオン後に作成した Azure リソースを削除してください。

## 1. Visual Studio Code と拡張機能

1. [Visual Studio Code](https://code.visualstudio.com/) の安定版をダウンロードし、インストールします。
    - **Windows:** ダウンロードしたインストーラーを実行します。
    - **macOS:** ダウンロードしたファイルを展開し、Visual Studio Code をアプリケーションフォルダーに移動します。
2. VS Code を起動し、画面左側の **拡張機能**（四角が組み合わさったアイコン）をクリックします。
3. 検索欄に `C#` を入力し、発行元が Microsoft の **C#** をインストールします。
4. 同じように `GitHub Copilot Chat` を検索し、発行元が GitHub の **GitHub Copilot Chat** をインストールします。すでにインストールされている場合は、そのままでかまいません。

## 2. GitHub Copilot のサインイン

1. ブラウザーで [github.com](https://github.com/) にサインインし、GitHub Copilot を利用できることを確認します。
2. VS Code の Copilot アイコンからセットアップを開始し、GitHub にサインインします。ブラウザーが開いた場合は、画面の案内に従って VS Code へのアクセスを許可します。
3. Copilot Chat を開き、「このハンズオンで使う C# と .NET について簡単に教えてください」のように質問します。回答が表示されれば準備完了です。

**Copilot を開く画面例**（表示位置や画面の見た目はバージョンによって異なります）:

<img src="docs/images/setup-copilot-icon.png" alt="VS Code の Copilot アイコンをクリックする画面例" width="760">

**チャットで質問した画面例:**

<img src="docs/images/setup-copilot-chat.png" alt="VS Code の Copilot Chat で質問し、回答を確認する画面例" width="760">

サインインや Copilot が利用できない場合は、GitHub アカウントのライセンスと組織のポリシーを確認してください。

## 3. .NET 10 SDK

アプリのビルドと実行には **SDK** が必要です。アプリの実行だけに使う Runtime ではなく、SDK を選びます。

![.NET 10 のダウンロードページで SDK と OS・CPU を選ぶ流れの図](docs/images/setup-dotnet.svg)

1. [.NET 10 のダウンロードページ](https://dotnet.microsoft.com/download/dotnet/10.0) を開き、最新の安定版の **SDK** を探します。
2. **Installers** の一覧から、お使いの OS と CPU に合うものを選びます。
    - **Windows:** Windows の行から `x64` または `Arm64` を選びます。CPU の種類は Windows の **設定 → システム → バージョン情報** の「システムの種類」で確認できます。
    - **macOS:** macOS の行から `Arm64`（Apple Silicon）または `x64`（Intel）を選びます。Apple メニューの **この Mac について** で確認できます。
3. ダウンロードしたインストーラーを開き、画面の案内に従ってインストールします。
4. VS Code を再起動し、メニューの **ターミナル → 新しいターミナル** を開きます。Windows は PowerShell、macOS は標準のシェルを使います。
5. 次のコマンドを入力し、それぞれ Enter を押します。

   ```sh
   dotnet --version
   dotnet --list-sdks
   ```

6. `--list-sdks` の結果に **`10.0` で始まる行**があることを確認します。表示例:

   ```text
   10.0.404 [SDK のインストール先]
   ```

   数字やパスは環境によって異なります。ほかの SDK がある場合、`--version` は 10 以外を表示することがあります。コマンドが見つからない場合はターミナルを開き直し、インストールと PATH を確認してください。

## 4. Git

1. [Git のダウンロードページ](https://git-scm.com/downloads) を開き、Windows または macOS 向けの案内に従ってインストールします。
2. VS Code の **ターミナル → 新しいターミナル** で次のコマンドを実行します。`git version` とバージョン番号が表示されれば準備完了です。

```sh
git --version
```

### Git のコミット設定

ハンズオンの第1章で自分のリポジトリを clone した後、そのフォルダー内で次を実行します。`" "` 内は自分の値に置き換えてください。この設定は開いているリポジトリだけに適用されます。

```sh
git config user.name "GitHubのアカウント名"
git config user.email "GitHubで使用するメールアドレス"
```

メールアドレスを公開したくない場合は、GitHub の右上のプロフィールアイコンから **Settings → Emails** を開き、非公開用の `noreply` アドレスを確認して使用できます。画像中のアカウント名やメールアドレスは例です。

<img src="docs/images/setup-github-email.png" alt="GitHub の Settings の Emails 画面で非公開用メールアドレスを確認する画面例" width="760">

## 5. GitHub CLI と Azure CLI

デプロイ時に GitHub リポジトリの識別子を確認するため、[GitHub CLI](https://cli.github.com/) をインストールします。VS Code のターミナルを開き直し、Windows PowerShell または macOS のターミナルで確認します。

```sh
gh --version
gh auth login --web
```

GitHub.com を選び、表示される案内に従ってブラウザーでサインインします。トークンをチャットに貼り付ける必要はありません。

![Azure CLI のインストール、サインイン、サブスクリプション確認の流れの図](docs/images/setup-azure.svg)

1. [Azure CLI のインストール手順](https://learn.microsoft.com/cli/azure/install-azure-cli) を開き、Windows または macOS の案内に従ってインストールします。
2. VS Code のターミナルを開き直し、次のコマンドでバージョンが表示されることを確認します。

   ```sh
   az version
   ```

3. 次のコマンドを実行し、表示される案内に従ってブラウザーで Azure にサインインします。

   ```sh
   az login
   ```

4. サインイン後、使用するサブスクリプションを確認します。

   ```sh
   az account show
   ```

   複数のサブスクリプションがある場合は、必要に応じて `az account set --subscription "<サブスクリプション ID>"` で選択します。サインイン先や利用権限が分からない場合は講師または管理者に確認してください。

## アプリの取り扱い

アプリは学習用です。データはメモリ内にのみ保存され、再起動や再デプロイで失われます。アプリの認証・認可や Microsoft Entra ID との連携は実装しません。公開 URL は第三者からアクセスできるため、**実在の社員情報や秘密情報を入力しないでください**。

GitHub Actions から Azure へのデプロイ時には OIDC 認証に Microsoft Entra ID を使いますが、これはアプリへのログイン機能ではありません。**ベースアプリにはセキュリティ演習用の意図的な欠陥があります。** 手順に従い CodeQL で検出・修正するまでは、アプリを Azure に公開しないでください。

## アプリの起動（事前の実施は不要）

ハンズオンの第1章で作成・clone した自分のリポジトリのルートで、Windows PowerShell または macOS のターミナルから実行します。教材を直接使用する場合は、先に `participant-repo` フォルダーに移動します。

```sh
dotnet restore EmployeeWorkshop.sln
dotnet build EmployeeWorkshop.sln --no-restore
dotnet test EmployeeWorkshop.sln --no-build --no-restore
dotnet run --project example/EmployeeWorkshop.csproj
```

ブラウザーで `http://localhost:5244` を開きます。ポートが使用中なら `dotnet run --project example/EmployeeWorkshop.csproj --no-launch-profile --urls http://localhost:5099` とし、`http://localhost:5099` を開いてください。停止は `Ctrl+C` です。

初期状態では架空の社員・申請一覧、申請の詳細とウェルカム画面を確認できます。ウェルカム画面は演習では操作しません。社員登録・編集や利用申請の作成などは、チーム課題として選択できます。`global.json` は .NET 10 SDK の最新 feature band を選択します。
