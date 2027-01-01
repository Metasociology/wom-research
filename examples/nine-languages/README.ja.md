# 9つのプログラミング言語で比べる157の規則

[English](README.md) · [한국어](README.ko.md) · [日本語](README.ja.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md)

**二つの変数の相関がほぼ1のとき、それぞれの関係をどう見分けられるだろうか。** 格差と不信感の相関を0.9999999999999999、両者と死亡率の相関をそれぞれ0.3と仮定する。[事例734](batch05/cases.jsonl)では、二つの標準化回帰係数を丸めると、どちらも **0.15** になる。最初の相関を計算前に1に丸めると、二つの係数を別々に求められなくなる。

[計算例](batch05/cases.py)では、与えられた十進数で二つの式を解き、最後に丸める。この例から、計算精度が推定値に及ぼす影響がわかる。相関だけから、格差が不信感を介して死亡率に影響すると結論づけることはできない。

| テーマ | グループ | 規則 | 採点対象 | 拒否が正解の事例 |
|---|---|---:|---:|---:|
| [社会ネットワーク](../../references/social-capital/README.ja.md) | 01–23 | 116 | 26805 | 16119 |
| [社会関係と健康](../../references/health-networks/README.ja.md) | 24–25 | 22 | 9762 | 4545 |
| [引用と研究評価](../../INDEX.ja.md#topic-3) | 26 | 19 | 10211 | 4804 |

[規則の一覧](index.tsv) · [check.py](check.py) · [研究記録](../../RESEARCH.md#ja-nine-languages) · [利用条件](../../LICENSING.md#ja)

## 比較を再現する

リポジトリのルートで Python 3.12 を使う。最初のコマンドは一組の事例をメモリ上で再生成し、公開ファイルとバイト単位で照合する。`--batch batch05` を省けば全26組を確認できる。次のコマンドは同じ事例で Python 実装を実行する。

```sh
python -B examples/nine-languages/check.py --batch batch05
python -I -B -X utf8 examples/nine-languages/kit/harness.py run batch05 Python
```

9言語の実装をすべて実行するには、以下のツールがある Windows 環境を使う。SQLite は Python に付属する。各実行ファイルを `PATH` または[実行スクリプト](kit/harness.py)が参照する Windows のインストール先に置く。比較で使用したバージョンを示す。

Python 3.12.10 · JavaScript (Node.js 24.14.0) · R 4.6.2 · Julia 1.13.6 · SQL (SQLite 3.49.1) · Rust 1.97.0 · Java (OpenJDK 21) · C# (.NET Framework 4) · Perl 5.38.2

```sh
python -B examples/nine-languages/check.py --run
```

ファイルを作り直すには `python -I -B -X utf8 examples/nine-languages/kit/harness.py freeze batch05` を実行する。`batch05/cases.jsonl` が置き換わる。同じ版の[研究資料](../../references)を使い、別のコピーを参照する場合に限り `WOM_INPUT` にそのリポジトリのルートを指定する。[追加入力](regression/inputs.jsonl)には正解を含めていない。

## 結果の読み方

各実装に同じ JSON テキストを渡し、[実行スクリプト](kit/harness.py)が新たな応答を各組の `cases.py` で別に計算した期待値と照合する。`compare.tsv` の `same` は値の一致または想定どおりの拒否、`kind` は数値が同じで整数と浮動小数点数の表現だけが異なる場合を示す。`near` は期待値が浮動小数点数で差が `1e-12 × max(1, |期待値|)` 以内の場合を示す。集計は `summary.json` にある。`Python+` と `JavaScript+` は入力検査を加えた実装を指す。

9言語とも **各46,778件** で基準を満たした。うち25,468件は拒否が正解だった。別に観察した23件（`look:`）のうち20件は計算精度を調べ、3件は R の文字列に格納できない U+0000 を名前に含む。架空の入力や公表済みの数値で計算を照合した。一致だけから、各研究が因果関係を示したかどうかは判断できない。

[境界の検査](regression/boundary.py)では、`1/C09.pathway` の行列式がちょうど −10⁻¹² のときにも入力を受け付けることを確かめる。[R13.adjusted](batch22/cases.py) は百分率を小数第6位に丸め、ちょうど中間なら大きい方を選ぶ（−0.1953125 → −0.195312）。いずれも十進数の精度が重要で、SQLite は桁数の多い小数を異なる値として読むことがある。R、SQL、Rust、Perl では百分率の絶対値が90億を超えると浮動小数点演算を使う。

個数には `1.0` を使えるが、`true` や `"1"` は使えない。空の集団のように平均が定義できない場合は `null` を使う。`1/C09` の人数100万人と `R30.losses` のリスト長50は実装上の上限である。ほかの条件は各 `cases.py` の入力規則に記載している。

<a id="design"></a>

## 9言語の比較から見えてきた設計上の問い

事例734では、どの段階で数値を丸めるかによって、二つの係数を別々に推定できるかどうかが変わった。別の研究者が同じ式を使っても、ソフトウェアが相関係数を読み込む時点で1に丸めてしまえば、同じ計算を再現できない。

入力値をどの精度で読み込み、どの段階で丸めたのかを、研究者は [wom](https://github.com/Metasociology/wom/blob/main/README.ja.md) にどう記述できればよいか。どちらかを変えたら、どの推定値を確かめ直す必要があるか。研究を一つずつ検討するなかで、こうした問いが言語の形を決めていく。
