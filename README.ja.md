# wom-research

[English](README.md) · [한국어](README.ko.md) · [日本語](README.ja.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md)

**記録の上ではまったく同じに見える二つの状況を見分けるには、さらに何を観測すればよいだろうか？**

社会科学の論文で使われた測定方法と推論の手順を複数のプログラミング言語で記述し、実行する。研究者が観測した事実と置いた仮定からその結論が導けるか、同じデータでも仮定を一つ変えると結論が変わるかを確かめる。

[一覧](INDEX.ja.md) · [documents.tsv](documents.tsv)

<a id="metasociology-研究プログラム--14"></a>

## Metasociologyの第一の柱

推論をコードにすると、論文に明記されていない仮定が見えてくることがある。研究を再現する際に AI がその仮定を補ったのなら、どこから AI の解釈が入ったのかを他の研究者がたどれる必要がある。第一の柱で集めた事例が、第二の柱の出発点になる。AI が使うことを念頭に設計するプログラミング言語 wom で、何をどう記述できるようにするかを、こうした事例から考えていく。

同じ研究を複数の言語で実装すると、研究者が決めた条件と、言語の初期設定が結果に及ぼす影響とを区別しやすくなる。[9言語での比較](examples/cross-language/README.ja.md#design)のように、一つずつ違いを確かめながら、どの規則を研究者自身が wom で指定できるようにするかを決めていく。

[Metasociology](https://github.com/Metasociology/.github/blob/main/profile/README.ja.md) · [wom問題](references/wom-problem/README.ja.md) · [名前の由来](references/wom-problem/README.ja.md#name-and-scope)

**wom-research** · [wom](https://github.com/Metasociology/wom/blob/main/README.ja.md) · [Black Box et al.](https://github.com/Metasociology/black-box-et-al/blob/main/README.ja.md) · [Words & Conditions](https://github.com/Metasociology/words-and-conditions/blob/main/README.ja.md)

[編集・検討の記録](RESEARCH.md#ja-research-design)

<a id="研究資料"></a>
<a id="wom-researchの四つの研究テーマ"></a>
<a id="topics"></a>

## 研究テーマ一覧

第1部には、論文の推論をたどるために自分で実行できる例と検証用のコードがある。第2部から第6部までは、研究テーマごとにどのような問いを取り上げるかを紹介する。第2部と第3部には、あわせて読みたい文献も挙げた。

<a id="つながり"></a>

### 第1部　つながり

研究結果が人々の行動にどう影響したのかを説明するには、まず、その結果が誰にどのように伝わったのかを確かめる必要がある。人と人を結ぶ社会的な関係も、引用による論文同士のつながりも、ネットワークとして描くことができる。そこから何がわかるだろうか。

- **研究テーマ1**　[社会ネットワークの測定と推論](references/social-capital/README.ja.md)
- **研究テーマ2**　[社会関係と健康](references/health-networks/README.ja.md)
- **研究テーマ3**　[引用と研究評価](INDEX.ja.md#topic-3)

[9つのプログラミング言語で比べる157の規則](examples/cross-language/README.ja.md) · [実行と検証の範囲](examples/cross-language/README.ja.md#replay)

<a id="シミュレーション"></a>

### 第2部　シミュレーション

第1部で見たようなネットワークの中で、人々が互いの選択とその結果を見て、自分の行動を変えるとしよう。それが繰り返されると、共同体はどう変わるだろうか。

- **研究テーマ4**　[ゲーム理論と社会的相互作用](references/game-theory/README.ja.md)
- **研究テーマ5**　[権力と処罰、告白の制度](INDEX.ja.md#topic-5)
- **研究テーマ6**　[エージェントベースの社会シミュレーション](INDEX.ja.md#topic-6)

### 第3部　行為者とオブジェクト

第2部のシミュレーションで、処罰を決める側を一つのエージェントとして扱うとしよう。複数の人が規則に従って記録を調べ、判断を下すとすれば、どこまでを一つの行為者とみなせるだろうか。

- **研究テーマ7**　[アクターネットワーク理論](INDEX.ja.md#topic-7)
- **研究テーマ8**　[オブジェクト指向存在論](INDEX.ja.md#topic-8)
- **研究テーマ9**　[アセンブリッジ理論](INDEX.ja.md#topic-9)

### 第4部　アントレプレナーシップ

第3部では、どのようなときに複数の人を一つの行為者とみなせるかを問うた。一人が可能性を見いだし、別の人がそれを実現する方法を考え出したとしよう。一人の起業家によるイノベーションとされているものは、どこまでがその人自身の功績なのか。

- **研究テーマ10**　[アントレプレナーシップの本質とその形成](INDEX.ja.md#topic-10)
- **研究テーマ11**　[機会の発見と創出、イノベーション](INDEX.ja.md#topic-11)
- **研究テーマ12**　[アントレプレナーシップと社会の発展](INDEX.ja.md#topic-12)

### 第5部　機会と報酬

[第4部の例](INDEX.ja.md#topic-12)のように、ある人の失敗が別の人にとっては機会となることがある。新たな機会を生み出した人と、その機会から最も大きな報酬を得た人は同じなのか。

- **研究テーマ13**　[社会的地位と関係の形成](INDEX.ja.md#topic-13)
- **研究テーマ14**　[社会ネットワークと地位達成](INDEX.ja.md#topic-14)
- **研究テーマ15**　[制度と報酬の構造](INDEX.ja.md#topic-15)

### 第6部　言語と人類の相互依存

バベルの塔の物語を逆から考えてみよう。世界各地に散らばり、異なる言語を話すようになった人々が、再び互いの言葉を理解できるようになったら、もう一度一か所に集まって、同じ塔を建てるだろうか。

- **研究テーマ16**　[言語の多様性と文化進化](INDEX.ja.md#topic-16)
- **研究テーマ17**　[翻訳と相互理解](INDEX.ja.md#topic-17)
- **研究テーマ18**　[世界規模のつながりと集団の分化](INDEX.ja.md#topic-18)

## 例と検証資料

- [空の名簿と判定できない回答](references/health-networks/README.ja.md#input-boundaries)
- [高被引用論文の早期識別](references/citation-ranks/README.ja.md)
- [同じ入力を何回数えたか](references/input-checks/README.ja.md) · [研究記録とAIの貢献](RESEARCH.md#ja-input-checks)
- [仲介の試みに関する報告と媒介中心性](examples/02-third-party/README.ja.md)

<details>
<summary>入門例</summary>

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

</details>

## 記録と貢献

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

[初版のトップページと索引](RESEARCH.md#ja) · OpenAI Codex `gpt-6.3-astra` (`high`) · 独立検証なし

研究者の決定により、リポジトリを Metasociology に移管した。OpenAI Codex `gpt-6.3-astra`（`ultra`）が移管、リンクと引用情報の更新、5言語版の編集、自己点検を担当した。同じ設定の補助セッションが移管前のリンクを調べた。研究結果に変更はない。

</details>
