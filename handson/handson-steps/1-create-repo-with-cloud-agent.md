# 1. リポジトリを作り、main とシークレットを保護する

講師が案内するこの教材の GitHub リポジトリをテンプレートにして、各自のリポジトリを作成します。講師は事前に元リポジトリの **Settings → General → Template repository** を有効にしてください。

## リポジトリとレビュアーを用意する

1. GitHub にサインインし、教材リポジトリの **Use this template → Create a new repository** を選びます。表示されない場合は講師に確認します。
2. private で実施する場合、講師が指定する GitHub Code Security と GitHub Secret Protection を利用できる Organization を選び、任意の名前で **Private** リポジトリを作成します。個人所有の private リポジトリでは code scanning を利用できません。Organization が用意できない場合は、公開範囲と権利を確認したうえで、講師の指示に従い **Public** を使います。
3. 3人程度で組み、各自のリポジトリで **Settings → Collaborators** または **Settings → Collaborators and teams** から、別の参加者をレビュアーとして招待します。例えば A は B、B は C、C は A を招待します。Organization では管理者による追加が必要な場合があります。招待された人は承諾し、そのリポジトリの **write** 以上のアクセスを確認します。以後、自分の PR はこの参加者に承認してもらいます。

PR の作成者は自分の PR を承認できません。レビュアーを用意できない、または設定権限がない場合は講師・管理者に依頼し、解決してから進めます。第4章ではチーム用リポジトリを1つ選び、さらにメンバーを追加します。

## main のルールセットを作成する

リポジトリ管理者が設定します。ルールセットの利用可否はプランと公開範囲によって異なります。利用できない場合は管理者に相談してください。[ルールセットの利用条件](https://docs.github.com/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/about-rulesets)

1. **Settings → Rules → Rulesets → New ruleset → New branch ruleset** を開き、名前を `protect-main`、enforcement status を **Active** にします。
2. **Target branches** で **Include default branch** を選び、対象が `main` であることを確認します。bypass list には演習用の例外を追加しません。
3. 次のルールを有効にします。
   - **Restrict deletions** と **Block force pushes**
   - **Require a pull request before merging**。その中の **Required approvals** を `1` にします
4. 保存し、ルールセットが `main` に適用されていることを確認します。以後、変更は作業ブランチから PR を作り、別の参加者にレビュー・承認してもらいます。`main` への直接 push や force push は行いません。

CI は第3章で作成するため、**Require status checks to pass** はまだ設定しません。CODEOWNERS とそのレビュー必須化はチームを組む第4章で行います。

## Secret Protection を設定する

1. リポジトリの **Settings → Advanced Security** または **Settings → Code security** を開き、**Secret scanning** と **Push protection** を有効化します。画面名は GitHub のバージョンやプランにより異なります。Organization のセキュリティ構成で既に有効な場合は状態を確認します。
2. 公開リポジトリでは対象機能を利用できます。private リポジトリでは GitHub Secret Protection のライセンスと有効化が必要です。GitHub Code Security とは別の製品なので、権限・ライセンスが不足する場合は管理者に依頼します。
3. Secret scanning はリポジトリ内の漏えいを検出し、push protection は対応するシークレットを含む push を防ぎます。対応パターンや検出には限界があります。実際のトークンを演習用にコミット・push したり、チャットに貼り付けたりしないでください。
4. アラートは **Security** の secret scanning から確認します。実際のシークレットが露出した場合は、単にファイルから削除するだけでなく、発行元で失効・ローテーションし、組織の手順に従って対応します。push がブロックされた場合は内容を確認してシークレットを取り除き、安易に bypass しないでください。

詳しくは [セキュリティ設定](https://docs.github.com/repositories/managing-your-repositorys-settings-and-features/enabling-features-for-your-repository/managing-security-and-analysis-settings-for-your-repository) を参照してください。

## clone して起動する

1. 作成したリポジトリの **Code → HTTPS** から URL をコピーし、VS Code のターミナルで clone します。次の `OWNER` と `REPOSITORY` は実際の名前に置き換えます。Windows PowerShell / macOS 共通です。

   ```sh
   cd ~
   git clone https://github.com/OWNER/REPOSITORY.git
   cd REPOSITORY
   git config user.name "GitHubのアカウント名"
   git config user.email "GitHubで使用するメールアドレス"
   ```

2. VS Code で clone したフォルダーを開き、[README の起動手順](../../README.md#アプリの起動事前の実施は不要) に従ってアプリを実行します。
3. 社員一覧と利用申請を開き、申請履歴の行から詳細を確認します。登録・編集と申請作成はまだ実装されていません。

認証を求められた場合は画面に従って GitHub にサインインします。トークンを Copilot のチャットに貼り付けないでください。意図的な欠陥が含まれるため、第3章の修正まではローカルでのみ実行してください。
