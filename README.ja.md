# wom-research

[한국어](README.md) · [English](README.en.md) · [日本語](README.ja.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md)

社会科学の論文で用いられた測定規則と推論の前提をコードで表し、同じ入力に対する各言語の実装結果を比較する。

[一覧](INDEX.ja.md) · [documents.tsv](documents.tsv) · [wom](https://github.com/Metasociology/wom/blob/main/README.ja.md) · [Black Box et al.](https://github.com/Metasociology/black-box-et-al/blob/main/README.ja.md) · [Words & Conditions](https://github.com/Metasociology/words-and-conditions/blob/main/README.ja.md)

## 実行例

誰に助言を求めたかを尋ねる架空の調査で、Bは「誰もいない」と答え、Cは回答しなかった。AはBとCを挙げた。

リポジトリのルートで Python 3.12 を使って実行する。

PowerShell

```powershell
Get-Content examples/01-advice/responses.tsv | python -B examples/01-advice/advice.py
```

Bash

```sh
python -B examples/01-advice/advice.py < examples/01-advice/responses.tsv
```

Bが挙げた人数は0人で、Cが挙げた人数は不明（`UNKNOWN`）である。Cが指名を受けた回数は1回である。

[調査の無回答と「該当者なし」という回答](examples/01-advice/README.ja.md) · [responses.tsv](examples/01-advice/responses.tsv)

## 研究資料

- [仲介の試みに関する報告と媒介中心性](examples/02-third-party/README.ja.md)
- [社会ネットワークの測定と推論](references/social-capital/README.ja.md)
- [社会関係と健康](references/health-networks/README.ja.md)
- [高被引用論文の早期識別](references/citation-ranks/README.ja.md)

## 記録と貢献

[研究者の視点と研究上の根拠の区別](RESEARCH.md#ja-principles)

[研究記録とAIの貢献](RESEARCH.md#ja) · [引用方法](CITATION.cff) · [貢献方法](CONTRIBUTING.md#ja) · [利用条件](LICENSING.md#ja) · [AIエージェント向け手引き](AGENTS.md)

<details>
<summary>研究記録一覧</summary>

[01](RESEARCH.md#ja-01) · [02](RESEARCH.md#ja-02) · [03](RESEARCH.md#ja-03) · [04](RESEARCH.md#ja-04) · [05](RESEARCH.md#ja-05) · [06](RESEARCH.md#ja-06) · [07](RESEARCH.md#ja-07) · [08](RESEARCH.md#ja-08) · [09](RESEARCH.md#ja-09) · [10](RESEARCH.md#ja-10) · [11](RESEARCH.md#ja-11) · [12](RESEARCH.md#ja-12) · [13](RESEARCH.md#ja-13) · [14](RESEARCH.md#ja-14) · [15](RESEARCH.md#ja-15) · [16](RESEARCH.md#ja-16) · [17](RESEARCH.md#ja-17) · [18](RESEARCH.md#ja-18) · [リポジトリの移転](RESEARCH.md#ja-transfer)

[Apache-2.0](LICENSE) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)

</details>

<details>
<summary>既存研究へのAIの貢献</summary>

[既存研究へのAIの貢献](RESEARCH.md#ja) · OpenAI Codex `gpt-6.3-astra` (`high`, `ultra`) · Anthropic Claude Code `claude-fable-5-2` (`max`, `medium`¹) · `claude-opus-5-6` (`high`)

¹ 中断した作業の要約にのみ使用。

</details>

[トップページと索引](RESEARCH.md#ja) · OpenAI Codex `gpt-6.3-astra` (`high`) · 独立検証なし

研究者の決定により、リポジトリを Metasociology に移管した。OpenAI Codex `gpt-6.3-astra`（`ultra`）が移管、リンクと引用情報の更新、5言語版の編集、自己点検を担当した。同じ設定の補助セッションが移管前のリンクを調べた。研究結果に変更はない。
