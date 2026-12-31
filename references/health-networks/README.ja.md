# 社会関係と健康

[English](README.md) · [한국어](README.ko.md) · **日本語** · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md)

[第一の柱　wom-research](../../README.ja.md#topics) › [研究テーマ2](../../INDEX.ja.md#topic-2)

一人暮らしという事実から社会的孤立を判断できるだろうか。同居者、相談相手、援助を求められる相手は、それぞれ異なる設問で把握する。本資料では、各研究が誰を数え、回答が欠けたときにどの判断を保留するかを比較する。

[研究別の問いと規則](STUDIES.ja.md) · [文献34件](works.tsv) · [引用の照合](citation-map.tsv) · [08](../../RESEARCH.md#ja-08)

34件のうち32件について本文または該当箇所を確認した。H17では抄録からの推論の限界を反例で示す。H32は書誌情報のみを収録した。H28・H29・H32の引用件数は別途集計していない。実証結果の再現には、元データと推定手順も必要となる。

<a name="input-boundaries"></a>

## 空の名簿と判定できない回答

同居人が一人いる回答者が相談相手を一人も挙げず、ほかに挙げる人もいないと答えた場合、世帯外の相談相手は**0人**となる。氏名欄に空白しか入っていなければ人数は不明である。その欄を一人として数えても、欄ごと削除しても、回答の意味が変わる。

| 入力 | 判定 |
|---|---|
| 健康状態の変化への回答が配列またはオブジェクト | ほかの条件を満たせば、5番目の結果だけを `null` とする。月齢779か月は65歳未満で、780か月から65歳以上となる。 |
| 支援者名簿に空白の氏名がある | 家族と同居人の名簿が有効なら、両方向の差集合の人数を残し、支援に関する3値を不明とする。 |
| 家族、同居人、1日の接触相手、相談相手の識別ができない | 該当する規則の結果全体を `null` とする。 |

空文字列と、[一覧の30個のコードポイント](rules/input-boundaries.json)だけからなる文字列を空白の氏名とする。U+FEFF、U+0085、U+001Cを含め、U+200Bは含めない。ほかの文字が一つでもあれば元の文字列を保つ。例えば `"p"` と `" p"` は別々に数える。これは比較のための取り決めであり、人物の同一性の判定や欠測した回答の復元はできない。

測定対象は[健康保険と主観的健康](STUDIES.ja.md#h25)の127–132頁と137頁表5、[家族研究の書評](STUDIES.ja.md#h27)の208–213頁、[1日の接触](STUDIES.ja.md#h28)の388頁図XII-19注2、[世帯外の関係](STUDIES.ja.md#h30)の69頁注5および95・110頁に基づく。[書誌](works.tsv)と[規則ごとの参照箇所](rules/coverage.tsv)を参照されたい。

リポジトリのルートでPythonとNode.jsを使って実行する。両実装で既存の87規則の仮想例573件と境界例192件を別々に確認する。後者は空文字列と30文字をそれぞれ6か所に置く186件、健康状態の変化への回答3件、一覧外の文字と識別子の保持を扱う3件である。

```sh
python -B references/health-networks/rules/check.py
```

各例は規則名、引数の配列、期待する結果の順である。 [入力仕様](rules/input-boundaries.schema.json) · [検証コード](rules/check.py) · [Python](rules/c/rules.py) · [JavaScript](rules/c/rules.mjs) · [変更の根拠と検討範囲](../../RESEARCH.md#ja-input-boundaries)

## [H29](STUDIES.ja.md#h29) · 休息に関する回答が欠けた場合

H29の入力は、十分に休めたか、休息を妨げられたかを示す二つの指標と、休むための能力に関する2項目の回答番号である。各項目は調査票の1～5を使い、0は無回答を表す。

```python
from runpy import run_path

h29 = run_path("references/health-networks/portable/spec.py")["h29"]
assert h29(1, 0, 0, 3) == 1
assert h29(0, 1, 0, 3) == 0
assert h29(1, 0, 6, 3) == 99
```

第1例は十分に休めたという回答に基づいて分類できる。第2例は必要な回答がないため判定を保留する。第3例は範囲外の値を含むため分類前に除外する。妨害の有無そのものが不明な場合、入力検査では欠測とするが、原著の分類手順では十分に休めたという回答だけで判定できる。

[`printed`](contrasts/trends/contrasts.py) · [`diagnose`](portable/validation.py)

## [H20](STUDIES.ja.md#h20) · モデル間の係数の変化

配偶者との死別前1年以内の係数は、モデル1で0.334、モデル2で−0.040である。著者はこの変化が有意だと報告している。個々の係数の有意性を示す記号の違いだけからは、この結論を導けない。掲載式に数値を代入すると、40件の比較のうち32件では丸め誤差を考慮しても根号の中が負になる。女性の死別前3～7年については、本文の除外表現と括弧内のp値が整合しない。

[H20-tests.tsv](contrasts/limits/H20-tests.tsv) · [check.py](contrasts/limits/check.py)

## 共通入力による検証

リポジトリのルートで Python 3.10 以上と Node.js 18 以上を使って実行する。標準の検査は Python・JavaScript・SQLite を実行し、追加ツールの検査の一部では保存済みの結果を照合する。

```sh
python -B references/health-networks/check.py
python -B references/health-networks/contrasts/limits/check.py --study H20
```

## プログラムと検証範囲

- [Python, JavaScript, SQL, R, Julia, Rust, C#, Java](portable/) · 33件の文献から一つずつ規則を選び、8言語で実装した。各言語1,171例のうち281例の期待値は個別に設定した。翻訳元の式は共通しているため、結果の一致だけでは原文解釈の妥当性を保証できない。 [281](portable/examples.txt) · [check.py](portable/check.py) · [run.json](portable/run.json)
- [Python, JavaScript](rules/coverage.tsv) · Python と JavaScript で別々に実装した87規則を共通の573例で検査する。規則の作成時に用いた根拠と、後に照合した版を区別している。追加の検証では、研究ごとのモデルと個別回答の境界事例も扱う。 [573](rules/examples.jsonl) · [H01–H34](STUDIES.ja.md)
- [Rattle](ports/) · [Lean](proofs/) · Rattle は保存済みの実行記録を照合する。追加検査では Rust 互換部分を実行できる。Lean の定理は、明示した定義と仮定のもとで成り立つ。 `python -B references/health-networks/check.py --rust`

### 追加の検証に必要な環境

以下のコマンドはこのディレクトリから個別に実行する。山括弧内を準備済みのツールのパスに置き換える。

| コマンド | 動作を確認した環境 |
|---|---|
| `python -B portable/check.py --julia <julia>` | Julia 1.10.14の実行ファイル |
| `python -B portable/check.py --webr <npm-project>` | webR 0.6.1を導入したnpmプロジェクトのディレクトリとNode.js 24 |
| `python -B portable/check.py --native` | Windows上のRust stableと.NET Framework 4のC#コンパイラ |
| `python -B portable/check.py --java` | 検証コードが指定するJDK 21のイメージをローカルに保存したDocker環境 |
| `python -B proofs/check.py --lean <lean>` | Lean 4.8.0の実行ファイル。定理26件、計算例566件と意図的に誤りを入れた変形例5件を検証する。 |
| `python -B ports/check.py --stage0 <rattle> --program main.rt` | Linuxで、指定のリビジョンのソースとビルド済みのAnTTが必要となる。148件の事例をコンパイルして実行する。契約の証明は行わない。 |

[Lean](proofs/run.json) · [Rattle](ports/run.json) · [stage0](ports/check.py) `--unproved`

## 引用箇所と文献の同定

印刷された文献一覧の1,545行から同一研究内で重複する2組をまとめると1,543項目になる。引用の文脈が未確定の137行には暫定候補9行を含む。各IDは一覧内の位置を示す。DOIや記録がないことをもって、引用されていないとは判断できない。

H01-001はH01の文献一覧の最初の項目を示す。DOIまたはPMIDがあるのは653件である。各研究の一覧内で重複をまとめた後も、同一の文献が複数の研究に登場し得る。

[citation-map.tsv](citation-map.tsv) · [citation-counts.tsv](citation-counts.tsv)

## [wom · 08](../../RESEARCH.md#ja-08)

- 実装・翻訳・自己検証 · OpenAI Codex · `gpt-6.3-astra` · `ultra`
- 公開前の独立検証3回 · Anthropic Claude Code · `claude-opus-5-6` · `high`

第3回の検証後に著者の報告した検定結果と反例を追加した。公開用の構成と翻訳は内部で確認した。人による学術的な査読と翻訳監修はまだ行われていない。
