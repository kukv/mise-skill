# mise-skill

[English](README.md)

> [!IMPORTANT]
> **mise-skill のメンテナンスは終了し、このリポジトリはアーカイブする予定。** mise 2026.12.3 以降は、
> plugin なしで GitHub リポジトリのスキルをインストールできる。
> [mise 本体の skills への移行](#mise-本体の-skills-への移行)を参照。

GitHub リポジトリから [エージェントスキル](https://agentskills.io) を取得し、Claude Code と
Codex が読むディレクトリへリンクする [mise](https://mise.jdx.dev) の backend plugin。

```sh
mise plugins install skill https://github.com/kukv/mise-skill
```

```toml
# ~/.config/mise/config.toml
[env]
MISE_SKILL_AGENTS = "claude-code,codex"   # 既定: claude-code

[tools]
"skill:example/writing-guide" = "latest"
"skill:example/prose-lint" = { version = "latest", agents = ["claude-code"] }
"skill:example/code-search" = { version = "ref:main", skills = ["code-search", "code-search-outline"] }
"skill:foo/bar" = { version = "latest", dirs = ["~/somewhere/skills"] }
```

```sh
mise install
```

各スキルは mise の installs ディレクトリに展開され、`<dir>/<スキル名>` として symlink が
張られる。hook も追加のツールも要らない。

リポジトリ内のすべての `SKILL.md` をスキルとして扱う。ただしドットで始まるディレクトリ（リポジトリ
自身の `.claude/skills` など）の中のものは、ほかにスキルが一つもないときだけ使う。

## mise 本体の skills への移行

mise の [`[skills]`](https://mise.jdx.dev/dev-tools/packslip-resources.html#declared-skills) は
experimental なので、有効にする必要がある。

1. `[tools]` から `skill:` の行を、`[env]` から `MISE_SKILL_AGENTS` を消し、インストール済みのスキルと
   リンク、plugin を削除する。`mise prune` は、どの設定からも使われていないほかのツールの版も削除する。
   対象は `mise prune --dry-run` で確認できる。

   ```sh
   mise prune
   mise plugins uninstall skill
   ```

2. リンク先のディレクトリを設定し、リポジトリごとにスキルを追加してリンクする。

   ```toml
   # ~/.config/mise/config.toml
   [settings]
   experimental = true

   [settings.skills]
   global_dirs = ["~/.claude/skills", "~/.agents/skills"]
   ```

   ```sh
   mise skills add --global --all github:owner/repo
   mise skills sync --global
   ```

`--all` はリポジトリの `skills` ディレクトリ直下のスキルを追加する。一部だけ、または別の場所にある
スキルを追加するときは、代わりにディレクトリを指定する:
`mise skills add --global github:owner/repo path/to/skill`。
`--ref <tag>` を付けなければ、既定ブランチに追従する。

## 版

版はリポジトリのタグから先頭の `v` を除いたもの。タグのないリポジトリは ref で入れる:
`"ref:main"` または `"ref:<commit>"`。

## オプション

| オプション | 既定 | 意味 |
|---|---|---|
| `skills` | 見つかったすべてのスキル | リンクするスキル名（`SKILL.md` の `name:`） |
| `agents` | `MISE_SKILL_AGENTS`、なければ `claude-code` | リンク先にするエージェント |
| `dirs` | なし | 追加でリンクするディレクトリ（絶対パスか `~/...`） |

| エージェント | ディレクトリ |
|---|---|
| `claude-code` | `~/.claude/skills` |
| `codex` | `~/.agents/skills` |

## リンクを最新に保つ

リンクは版のインストール時に張られ、アンインストール時に外れる。

| やりたいこと | 実行するもの |
|---|---|
| スキルを足す、新しい版に上げる | `mise install` / `mise upgrade` |
| `skills` / `agents` / `dirs` の変更を反映する | `mise install -f skill:owner/repo` |
| `ref:` で入れたもの（例: `ref:main`）をブランチの最新コミットに上げる | `mise install -f skill:owner/repo@ref:main` |
| スキルのリンクを外す | `[tools]` から消して `mise prune` |

mise-skill が作っていない既存のディレクトリや、生きているリンクには触れない。インストールは
警告を出してそれを飛ばす。別の `skill:` ツールが張ったリンクも同じで、2 つのツールが同じ名前の
スキルを持つときは先に入れた方が残る（`skills` で選ぶ）。同じ名前の切れたリンクは張り替える。

## 開発

```sh
mise install   # mise.toml で固定した開発ツール
mise run ci    # lint + test
```

`mise run lint` は [hk](https://hk.jdx.dev) で Lua（lua-language-server、stylua）、シェルのテスト
（shellcheck）、ワークフロー（actionlint）を検査する。`mise run lint-fix` は直せるものを直す。
`mise run test` は `tests/*.test.sh` をすべて実行し、最初の失敗で止まる。

テストは fixture リポジトリ bright-room-sandbox/mise-skill-fixtures の架空のスキルを install する。API のレート制限を避けるため、gh CLI のログイン
（または GITHUB_TOKEN）で認証する。

mise 2026.10.10 の Linux と macOS で動作を確認している。
