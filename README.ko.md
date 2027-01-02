# wom-research

[English](README.md) · [한국어](README.ko.md) · [日本語](README.ja.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md)

**기록만 보면 똑같은 두 상황을 구별하려면 무엇을 더 관측해야 할까?**

사회과학 논문에 쓰인 측정 방법과 추론 과정을 여러 프로그래밍 언어로 옮겨 실행한다. 연구자가 관측한 사실과 세운 가정에서 결론이 따라 나오는지, 같은 자료를 두고도 가정 하나를 바꾸면 결론이 달라지는지 확인한다.

[전체 목록](INDEX.ko.md) · [documents.tsv](documents.tsv)

<a id="metasociology-연구-프로그램--14"></a>

## Metasociology의 첫 번째 갈래

추론을 코드로 옮기다 보면 논문에 쓰이지 않은 가정이 드러나기도 한다. AI가 같은 연구를 재현하면서 그 가정을 보탰다면, 다른 연구자는 어디서부터 AI의 해석이 들어갔는지 알 수 있어야 한다. 첫 번째 갈래에서 모은 이런 사례들이 두 번째 갈래의 출발점이다. 이를 바탕으로 AI 친화적인 프로그래밍 언어 wom에 무엇을 어떻게 기록할 수 있어야 하는지 정해 간다.

같은 연구를 여러 언어로 구현해 보면 연구자가 정한 조건과 프로그램의 기본 설정을 구별할 수 있다. [아홉 언어로 비교한 사례](examples/cross-language/README.ko.md#design)에서 보듯, 어떤 선택을 프로그램에 맡기느냐에 따라 결과가 달라지기도 한다. 이런 사례를 통해 연구자가 wom에서 직접 정할 수 있어야 하는 규칙을 찾아간다.

[Metasociology](https://github.com/Metasociology/.github/blob/main/profile/README.ko.md) · [wom 문제](references/wom-problem/README.ko.md) · [이름에 담긴 뜻](references/wom-problem/README.ko.md#name-and-scope)

**wom-research** · [wom](https://github.com/Metasociology/wom/blob/main/README.ko.md) · [Black Box et al.](https://github.com/Metasociology/black-box-et-al/blob/main/README.ko.md) · [Words & Conditions](https://github.com/Metasociology/words-and-conditions/blob/main/README.ko.md)

[편집·검토 기록](RESEARCH.md#ko-research-design)

<a id="연구-자료"></a>
<a id="wom-research의-네-꼭지"></a>
<a id="topics"></a>

## 꼭지별 안내

제1부에는 논문의 추론을 따라가며 직접 실행해 볼 수 있는 예제와 검증 코드가 있다. 제2부부터 제6부까지는 각 꼭지에서 다룰 질문을 소개한다. 제2부와 제3부에는 함께 읽을 문헌도 실었다.

<a id="연결"></a>

### 제1부 · 연결

연구 결과가 사람들의 행동에 영향을 미쳤다고 설명하려면, 그 결과가 누구에게 어떻게 전해졌는지부터 살펴야 한다. 사람과 사람을 잇는 사회적 관계도, 논문과 논문을 잇는 인용도 연결망으로 그릴 수 있다. 이 연결망을 보면 무엇을 알 수 있을까?

- **첫 번째 꼭지** · [사회연결망의 측정과 추론](references/social-capital/README.ko.md)
- **두 번째 꼭지** · [사회적 관계와 건강](references/health-networks/README.ko.md)
- **세 번째 꼭지** · [인용과 학술 평가](INDEX.ko.md#topic-3)

[아홉 프로그래밍 언어로 비교한 157개 규칙](examples/cross-language/README.ko.md) · [실행과 검증 범위](examples/cross-language/README.ko.md#replay)

<a id="시뮬레이션"></a>

### 제2부 · 시뮬레이션

제1부에서 살핀 것과 같은 연결망 안에서 사람들이 서로의 선택과 그 결과를 보고 행동을 바꾼다고 하자. 이런 일이 반복되면 공동체는 어떻게 달라질까?

- **네 번째 꼭지** · [게임이론과 사회적 상호작용](references/game-theory/README.ko.md)
- **다섯 번째 꼭지** · [권력과 처벌, 고백의 제도](INDEX.ko.md#topic-5)
- **여섯 번째 꼭지** · [행위자 기반 사회 시뮬레이션](INDEX.ko.md#topic-6)

### 제3부 · 행위자와 객체

제2부의 시뮬레이션에서 처벌을 결정하는 쪽을 하나의 행위자로 놓았다고 하자. 여러 사람이 규정에 따라 기록을 검토해 결정을 내린다면, 어디까지를 하나의 행위자로 봐도 될까?

- **일곱 번째 꼭지** · [행위자-연결망 이론](INDEX.ko.md#topic-7)
- **여덟 번째 꼭지** · [객체지향존재론](INDEX.ko.md#topic-8)
- **아홉 번째 꼭지** · [어셈블리지 이론](INDEX.ko.md#topic-9)

### 제4부 · 기업가정신

제3부에서는 여러 사람을 언제 하나의 행위자로 볼 수 있는지 물었다. 한 사람이 가능성을 알아보고 다른 사람이 이를 실현할 방법을 찾았다고 하자. 우리가 한 기업가의 혁신이라고 부르는 것은 어디까지 그 개인의 성취인가?

- **열 번째 꼭지** · [기업가정신의 본질과 형성](INDEX.ko.md#topic-10)
- **열한 번째 꼭지** · [기회의 발견과 창출, 혁신](INDEX.ko.md#topic-11)
- **열두 번째 꼭지** · [기업가정신과 사회의 발전](INDEX.ko.md#topic-12)

### 제5부 · 기회와 보상

[제4부의 마지막 사례](INDEX.ko.md#topic-12)처럼 한 사람의 실패가 다른 사람에게는 기회가 될 수 있다. 새로운 기회를 만들어 낸 사람과 그 기회로 가장 큰 보상을 받은 사람은 같은 사람인가?

- **열세 번째 꼭지** · [사회적 지위와 관계의 형성](INDEX.ko.md#topic-13)
- **열네 번째 꼭지** · [사회연결망과 지위 획득](INDEX.ko.md#topic-14)
- **열다섯 번째 꼭지** · [제도와 보상 구조](INDEX.ko.md#topic-15)

### 제6부 · 언어와 인류의 상호의존

바벨탑 이야기를 거꾸로 생각해 보자. 세계 각지로 흩어져 서로 다른 언어를 사용하게 된 인류가 다시 서로의 말을 알아들을 수 있게 된다면, 사람들은 다시 한곳에 모여 같은 탑을 쌓게 될까?

- **열여섯 번째 꼭지** · [언어의 다양성과 문화적 진화](INDEX.ko.md#topic-16)
- **열일곱 번째 꼭지** · [번역과 상호 이해](INDEX.ko.md#topic-17)
- **열여덟 번째 꼭지** · [세계적 연결과 집단의 분화](INDEX.ko.md#topic-18)

## 예제와 검증 자료

- [빈 명단과 판정할 수 없는 응답](references/health-networks/README.ko.md#input-boundaries)
- [상위 논문의 조기 식별](references/citation-ranks/README.ko.md)
- [같은 입력을 몇 번 셌는가](references/input-checks/README.ko.md) · [연구 기록과 AI 기여](RESEARCH.md#ko-input-checks)
- [제3자의 조정 시도와 매개중심성](examples/02-third-party/README.ko.md)

<details>
<summary>입문 예제</summary>

조언을 구한 사람을 묻는 가상 조사에서 B는 아무도 지명하지 않았고 C는 응답하지 않았다. A는 B와 C를 모두 지명했다.

저장소 최상위에서 Python 3.12로 실행한다.

PowerShell

```powershell
Get-Content examples/01-advice/responses.tsv | python -B examples/01-advice/advice.py
```

Bash

```sh
python -B examples/01-advice/advice.py < examples/01-advice/responses.tsv
```

B가 지명한 사람은 0명이다. C가 지명한 사람 수는 알 수 없다(`UNKNOWN`). C가 지명받은 횟수는 1회다.

[설문 무응답과 명시적 비지명](examples/01-advice/README.ko.md) · [responses.tsv](examples/01-advice/responses.tsv)

</details>

## 기록과 기여

[연구 기록과 AI 기여](RESEARCH.md#ko) · [인용](CITATION.cff) · [기여 방법](CONTRIBUTING.md#ko) · [이용 조건](LICENSING.md#ko) · [AI 작업 지침](AGENTS.md)

<details>
<summary>전체 연구 기록</summary>

[01](RESEARCH.md#ko-01) · [02](RESEARCH.md#ko-02) · [03](RESEARCH.md#ko-03) · [04](RESEARCH.md#ko-04) · [05](RESEARCH.md#ko-05) · [06](RESEARCH.md#ko-06) · [07](RESEARCH.md#ko-07) · [08](RESEARCH.md#ko-08) · [09](RESEARCH.md#ko-09) · [10](RESEARCH.md#ko-10) · [11](RESEARCH.md#ko-11) · [12](RESEARCH.md#ko-12) · [13](RESEARCH.md#ko-13) · [14](RESEARCH.md#ko-14) · [15](RESEARCH.md#ko-15) · [16](RESEARCH.md#ko-16) · [17](RESEARCH.md#ko-17) · [18](RESEARCH.md#ko-18) · [저장소 이전](RESEARCH.md#ko-transfer)

[Apache-2.0](LICENSE) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)

</details>

<details>
<summary>기존 연구의 AI 기여</summary>

[기존 연구의 AI 기여](RESEARCH.md#ko) · OpenAI Codex `gpt-6.3-astra` (`high`, `ultra`) · Anthropic Claude Code `claude-fable-5-2` (`max`, `medium`¹) · `claude-opus-5-6` (`high`)

¹ 중단된 작업의 정리에만 사용.

[초기 첫 화면과 색인](RESEARCH.md#ko) · OpenAI Codex `gpt-6.3-astra` (`high`) · 별도 검토 없음

연구자의 결정으로 저장소를 Metasociology로 옮겼다. OpenAI Codex `gpt-6.3-astra` (`ultra`)가 이전과 주소·인용 정보 갱신, 다섯 언어 문서 수정 및 자체 점검을 맡았다. 같은 설정의 보조 세션이 이전 전 링크를 조사했다. 연구 결과는 그대로다.

</details>
