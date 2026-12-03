# 1. リポジトリを作り、main とシークレットを保護する

教材を ZIP で入手し、参加者側の Enterprise の Organization に空のリポジトリを作ります。教材の `participant-repo` の中身をコピーして初回 push した後、`main` を保護します。手順書は参加者のリポジトリにコピーせず、展開した教材または講師の案内から参照します。

## ZIP を入手し、空のリポジトリを作る

1. 講師から案内された教材リポジトリを開き、**Code → Download ZIP** を選んで展開します。アクセスできない場合は講師から ZIP を受け取ります。展開したフォルダー内に `participant-repo` と `handson` があることを確認します。
2. 参加者側の Enterprise で使うアカウントで GitHub にサインインし、**New repository** を選びます。講師が指定する Organization を所有者に選び、任意の名前を付け、可視性を **Internal** にします。Internal リポジトリは同じ Enterprise 内のメンバーに広く見えるため、公開範囲と組織のポリシーを確認してください。Internal を選べない場合は管理者に相談します。
3. README、`.gitignore`、ライセンスを追加せず、**空のリポジトリ**を作成します。Organization の既定ルールが初回 push を妨げる場合は、管理者に対応を依頼します。

## clone して教材を初回 push する

1. 作成した空のリポジトリの **Quick setup → HTTPS** に表示される URL をコピーし、VS Code のターミナルで clone します。次の URL はコピーした実際の URL、`REPOSITORY` は作成したリポジトリ名に置き換えます。Windows PowerShell / macOS 共通です。空のリポジトリについて警告が表示されても問題ありません。

   ```sh
   cd ~
   git clone https://github.com/OWNER/REPOSITORY.git
   cd REPOSITORY
   git switch -c main
   git config user.name "GitHubのアカウント名"
   git config user.email "GitHubで使用するメールアドレス"
   ```

   認証を求められた場合は、参加者側のリポジトリにアクセスできるアカウントでサインインします。トークンを Copilot のチャットに貼り付けないでください。

2. エクスプローラーまたは Finder で展開した `participant-repo` を開き、**フォルダーそのものではなく中身すべて**を、clone したフォルダーへコピーします。`.github` と `.gitignore` も必要です。隠しファイルを表示して選択してください（Windows は **表示 → 表示 → 隠しファイル**、macOS は Finder で `Command + Shift + .`）。`handson` や `docs` はコピーしません。
3. VS Code で clone したフォルダーを開き、ターミナルで次を実行します。`.github/workflows/deploy.yml`、`.github/scripts/check-deployment.sh`、`.gitignore`、`EmployeeWorkshop.sln`、`example/`、`infra/`、`tests/` が変更一覧に含まれることを確認します。確認後、初回 commit と push を行います。

   ```sh
   git status --short --untracked-files=all
   git add .
   git status
   git commit -m "Add workshop starter files"
   git push -u origin main
   ```

4. GitHub の自分のリポジトリを更新し、`main` のルートに `participant-repo` がもう一段入っていないこと、および `.github` とアプリのファイルが表示されることを確認します。push が拒否された場合はアクセス権と Organization のルールを管理者に確認し、無理に回避しないでください。

## レビュアーを用意する

1. 3人程度で組み、各自のリポジトリで **Settings → Collaborators** または **Settings → Collaborators and teams** から、別の参加者をレビュアーとして招待します。例えば A は B、B は C、C は A を招待します。Organization では管理者による追加が必要な場合があります。招待された人は承諾し、そのリポジトリの **write** 以上のアクセスを確認します。以後、自分の PR はこの参加者に承認してもらいます。

PR の作成者は自分の PR を承認できません。レビュアーを用意できない、または設定権限がない場合は講師・管理者に依頼し、解決してから進めます。第4章ではチーム用リポジトリを1つ選び、さらにメンバーを追加します。

## main のルールセットを作成する

リポジトリ管理者が設定します。ルールセットの利用可否はプランと公開範囲によって異なります。利用できない場合は管理者に相談してください。[ルールセットの利用条件](https://docs.github.com/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/about-rulesets)

1. **Settings → Rules → Rulesets → New ruleset → New branch ruleset** を開き、名前を `protect-main`、enforcement status を **Active** にします。
2. **Target branches** で **Include default branch** を選び、対象が `main` であることを確認します。bypass list には演習用の例外を追加しません。
3. 次のルールを有効にします。
   - **Restrict deletions** と **Block force pushes**
   - **Require a pull request before merging**。その中の **Required approvals** を `1` にします
   - PR に承認済みのコミットが含まれた場合でも、新しいコミットが追加されたら承認を無効にします。GitHubでは、バージョンによって **Dismiss stale pull request approvals when new commits are pushed** または類似の名称で表示される場合があります。
4. 保存し、ルールセットが `main` に適用されていることを確認します。以後、変更は作業ブランチから PR を作り、別の参加者にレビュー・承認してもらいます。`main` への直接 push や force push は行いません。

CI は第3章で作成するため、**Require status checks to pass** はまだ設定しません。CODEOWNERS とそのレビュー必須化はチームを組む第4章で行います。

## Secret Protection を設定する

1. リポジトリの **Settings → Advanced Security** または **Settings → Code security** を開き、**Secret scanning** と **Push protection** を有効化します。画面名は GitHub のバージョンやプランにより異なります。Organization のセキュリティ構成で既に有効な場合は状態を確認します。
2. Internal リポジトリでは GitHub Secret Protection のライセンスと有効化が必要です。GitHub Code Security とは別の製品なので、権限・ライセンスが不足する場合は管理者に依頼します。
3. Secret scanning はリポジトリ内の漏えいを検出し、push protection は対応するシークレットを含む push を防ぎます。対応パターンや検出には限界があります。実際のトークンを演習用にコミット・push したり、チャットに貼り付けたりしないでください。
4. アラートは **Security** の secret scanning から確認します。実際のシークレットが露出した場合は、単にファイルから削除するだけでなく、発行元で失効・ローテーションし、組織の手順に従って対応します。push がブロックされた場合は内容を確認してシークレットを取り除き、安易に bypass しないでください。

詳しくは [セキュリティ設定](https://docs.github.com/repositories/managing-your-repositorys-settings-and-features/enabling-features-for-your-repository/managing-security-and-analysis-settings-for-your-repository) を参照してください。

## アプリを起動する

1. clone したフォルダーの README、または[教材の起動手順](../../README.md#アプリの起動事前の実施は不要)に従ってアプリを実行します。
2. 社員一覧と利用申請を開き、申請履歴の行から詳細を確認します。登録・編集と申請作成はまだ実装されていません。

意図的な欠陥が含まれるため、第3章の修正まではローカルでのみ実行してください。
