# 아홉 프로그래밍 언어로 비교한 157개 규칙

[English](README.md) · [한국어](README.ko.md) · [日本語](README.ja.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md)

**두 변수가 거의 완벽하게 함께 움직이면 각각의 관계를 어떻게 구별할까?** 불평등과 불신의 상관이 0.9999999999999999이고, 두 변수와 사망률의 상관은 각각 0.3이라고 가정하자. [734번 사례](batch05/cases.jsonl)에서 두 표준화 회귀계수를 반올림하면 둘 다 **0.15**다. 첫 번째 상관을 계산 전에 1로 반올림하면 두 계수를 따로 구할 수 없다.

[계산 과정](batch05/cases.py)에서는 주어진 소수로 두 식을 먼저 풀고 마지막에 반올림한다. 계산 정밀도가 추정값에 어떤 영향을 주는지 보여 주는 예다. 이 상관만으로 불평등이 불신을 거쳐 사망률에 영향을 준다고 결론 내릴 수는 없다.

| 연구 주제 | 묶음 | 규칙 | 채점 사례 | 거절이 정답인 사례 |
|---|---|---:|---:|---:|
| [사회연결망](../../references/social-capital/README.ko.md) | 01–23 | 116 | 26805 | 16119 |
| [사회적 관계와 건강](../../references/health-networks/README.ko.md) | 24–25 | 22 | 9762 | 4545 |
| [인용과 학술 평가](../../INDEX.ko.md#topic-3) | 26 | 19 | 10211 | 4804 |

[규칙별 목록](index.tsv) · [check.py](check.py) · [연구 기록](../../RESEARCH.md#ko-nine-languages) · [이용 조건](../../LICENSING.md#ko)

## 직접 비교하기

저장소의 최상위 폴더에서 Python 3.12로 실행한다. 첫 명령은 한 묶음의 사례를 메모리에서 다시 만들어 공개 파일과 바이트 단위로 비교한다. `--batch batch05`를 빼면 26묶음 모두를 확인한다. 둘째 명령은 같은 사례로 Python 구현을 실행한다.

```sh
python -B examples/nine-languages/check.py --batch batch05
python -I -B -X utf8 examples/nine-languages/kit/harness.py run batch05 Python
```

아홉 언어를 모두 실행하려면 아래 도구가 있는 Windows 환경을 쓴다. SQLite는 Python에 포함돼 있다. 각 실행 파일이 `PATH`에 있거나 [실행기](kit/harness.py)가 찾는 Windows 설치 위치에 있어야 한다. 비교에 사용한 버전은 다음과 같다.

Python 3.12.10 · JavaScript (Node.js 24.14.0) · R 4.6.2 · Julia 1.13.6 · SQL (SQLite 3.49.1) · Rust 1.97.0 · Java (OpenJDK 21) · C# (.NET Framework 4) · Perl 5.38.2

```sh
python -B examples/nine-languages/check.py --run
```

파일을 새로 만들려면 `python -I -B -X utf8 examples/nine-languages/kit/harness.py freeze batch05`를 실행한다. 이 명령은 `batch05/cases.jsonl`을 교체한다. 같은 판본의 [연구 자료](../../references)를 함께 둔다. 별도 사본에서 자료를 읽을 때만 `WOM_INPUT`에 그 저장소의 최상위 폴더를 지정한다. [추가 입력](regression/inputs.jsonl)에는 정답을 넣지 않았다.

## 결과 읽기

각 구현에 같은 JSON 원문을 주고 [실행기](kit/harness.py)가 각 묶음의 `cases.py`에서 별도로 계산한 기대값과 새로 받은 답을 비교한다. `compare.tsv`에서 `same`은 값이 같거나 거절해야 할 입력을 거절했다는 뜻이다. `kind`는 값이 같고 정수와 실수 표기만 다르다. `near`는 실수 기대값과의 차이가 `1e-12 × max(1, |기대값|)` 이내인 경우다. `summary.json`에 합계가 있다. `Python+`와 `JavaScript+`는 입력을 검사하는 구현이다.

아홉 언어 모두 **각각 46,778건**에서 기준을 충족했다. 이 중 25,468건은 거절이 정답이다. 별도로 관찰한 23건(`look:`) 중 20건은 계산 정밀도를 살피고, 3건은 R 문자열에 담을 수 없는 U+0000을 이름에 넣었다. 가상 입력이나 공개된 수치로 계산을 대조했다. 일치 여부만으로 각 연구가 인과관계를 밝혔는지 판단할 수 없다.

[경계 검사](regression/boundary.py)에서는 `1/C09.pathway`의 행렬식이 정확히 −10⁻¹²일 때도 입력을 받는지 확인한다. [R13.adjusted](batch22/cases.py)는 백분율을 소수점 아래 여섯 자리로 반올림하며 정확히 중간이면 큰 쪽을 택한다(−0.1953125 → −0.195312). 두 규칙 모두 소수의 정밀도가 중요하다. SQLite는 자릿수가 긴 소수를 다르게 읽을 수 있다. R·SQL·Rust·Perl은 백분율의 절댓값이 90억을 넘으면 부동소수점으로 계산한다.

개수를 적는 자리에 `1.0`은 쓸 수 있고 `true`와 `"1"`은 쓸 수 없다. 빈 집단처럼 평균을 정의할 수 없을 때는 `null`을 쓴다. `1/C09`의 인원 100만 명과 `R30.losses`의 목록 길이 50은 구현에서 정한 상한이다. 나머지 조건은 각 `cases.py`의 입력 규칙에 있다.

<a id="design"></a>

## 이 비교가 wom의 설계에 남긴 질문

734번 사례를 다른 연구자가 재현한다고 하자. 프로그램이 입력값을 읽을 때 상관계수를 이미 1로 반올림했다면, 같은 식을 써도 두 계수를 따로 구할 수 없다.

그렇다면 입력값을 어느 정도의 정밀도로 읽고 어느 단계에서 반올림했는지 [wom](https://github.com/Metasociology/wom/blob/main/README.ko.md)에 어떻게 기록해야 할까? 둘 중 하나를 바꾸면 어떤 추정값을 다시 확인해야 할까? 연구를 거듭하면서 이런 질문에 답해 가는 과정이 곧 언어를 설계하는 과정이다.
