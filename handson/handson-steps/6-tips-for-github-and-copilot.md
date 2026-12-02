# 6. GitHub と Copilot の Tips

## Copilot の設定を使い分ける

第2章では、全体に共通する指示を `.github/copilot-instructions.md`、特定の作業手順を `.github/skills/employee-feature-plan/SKILL.md` に記載しました。アプリの構成やコマンドが変わったら内容を更新します。

さらに必要になったときは、次のファイルも利用できます。**このハンズオンで追加は必須ではありません。**

| ファイル | 用途 |
| --- | --- |
| `.github/instructions/*.instructions.md` | 特定のパスだけに適用する指示。例えば Razor 画面に固有の規約を共通指示から分ける。 |
| `.github/prompts/*.prompt.md` | チャットで明示的に呼び出す、繰り返し使う依頼文。レビューの観点を共有したい場合などに使う。 |
| `.github/agents/*.agent.md` | ツールや役割を絞ったカスタムエージェント。役割分担が必要になった場合に検討する。 |

例えば `.github/instructions/razor.instructions.md` に次を記載すると、対応する Razor ファイル向けの指示として利用できます。

```markdown
---
applyTo: "**/*.cshtml"
---

- 利用者に表示する文言は日本語にします。
- 入力値は Razor の通常の HTML エンコードで表示します。
```

共通指示と重複・矛盾する設定は増やさず、使うエディターやエージェントが対応する形式か確認してください。`AGENTS.md` も対応するエージェント向けの指示に使えますが、同じ内容を複数ファイルにコピーする必要はありません。詳細は [VS Code のカスタマイズ](https://code.visualstudio.com/docs/agent-customization/overview) を参照してください。

## チーム開発を支える設定

- **CODEOWNERS** と **ルールセット**: 第1・4章で設定した `main` 保護とコードオーナーのレビューを確認する。利用できる設定はプランや権限に依存します。
- **PR / Issue テンプレート**: 背景、完了条件、確認手順などを共有する。
- **Dependabot**: 依存関係や Actions の更新を確認する。アクションを更新するときは実際のリリース SHA を検証する。

設定ファイルもブランチから PR を作成し、内容をレビューしてからマージします。

## プロンプト例

```text
#changes この変更をレビューし、入力検証とテストの不足を指摘してください。
```

```text
このリポジトリの GitHub Actions の権限と実行条件を説明してください。
```

生成された内容や提案はそのまま信用せず、チームで確認します。
