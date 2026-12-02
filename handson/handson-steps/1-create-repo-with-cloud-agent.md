# 1. リポジトリを作ってアプリを起動する

講師が案内するこの教材の GitHub リポジトリをテンプレートにして、各自のリポジトリを作成します。講師は事前に元リポジトリの **Settings → General → Template repository** を有効にしてください。

1. GitHub にサインインし、教材リポジトリの **Use this template → Create a new repository** を選びます。表示されない場合は講師に確認します。
2. 講師から指定された、GitHub Code Security が有効な Organization を選び、任意の名前で **Private** リポジトリを作成します。個人アカウントの private リポジトリでは code scanning を利用できません。Organization が用意できない場合は、公開範囲と権利を確認したうえで、講師の指示に従い **Public** を使います。
3. 作成したリポジトリの **Code → HTTPS** から URL をコピーし、VS Code のターミナルで clone します。Windows PowerShell / macOS 共通です。

   ```sh
   cd ~
   git clone https://github.com/<所有者>/<リポジトリ名>.git
   cd <リポジトリ名>
   git config user.name "GitHubのアカウント名"
   git config user.email "GitHubで使用するメールアドレス"
   ```

4. VS Code で clone したフォルダーを開き、[README の起動手順](../../README.md#アプリの起動) に従ってアプリを実行します。
5. 社員一覧、利用申請、ウェルカム画面を開きます。登録・編集と申請作成はまだ実装されていません。

認証を求められた場合は画面に従って GitHub にサインインします。トークンを Copilot のチャットに貼り付けないでください。エラーが出たら Copilot Chat にエラーと原因を尋ねます。

この後の章で Copilot coding agent に Issue の実装を依頼します。意図的な欠陥が含まれるため、修正まではローカルでのみ実行してください。
