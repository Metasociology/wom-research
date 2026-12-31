# wom-research

[English](README.md) · [한국어](README.ko.md) · [日本語](README.ja.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md)

**O que mais precisamos observar para distinguir duas situações que parecem idênticas nos registros?**

Lemos artigos de ciências sociais para entender como os pesquisadores chegam às suas conclusões a partir do que observam. Traduzimos os métodos de medição e as etapas do raciocínio em código e o executamos em várias linguagens de programação. Mantemos os dados fixos e verificamos se a conclusão muda quando alteramos uma premissa.

[Índice completo](INDEX.pt-BR.md) · [documents.tsv](documents.tsv)

<a id="programa-de-pesquisa-metasociology--14"></a>

## Primeira linha de pesquisa da Metasociology

[Metasociology](https://github.com/Metasociology/.github/blob/main/profile/README.pt-BR.md) · [O problema wom](references/wom-problem/README.pt-BR.md)

**wom-research** · [wom](https://github.com/Metasociology/wom/blob/main/README.pt-BR.md) · [Black Box et al.](https://github.com/Metasociology/black-box-et-al/blob/main/README.pt-BR.md) · [Words & Conditions](https://github.com/Metasociology/words-and-conditions/blob/main/README.pt-BR.md)

[Relações entre os estudos e alcance da revisão editorial](RESEARCH.md#pt-br)

<a id="estudos"></a>
<a id="os-quatro-temas-de-wom-research"></a>
<a id="topics"></a>

## Temas de pesquisa

<a id="conexões"></a>

### Parte I · Conexões

Podemos representar em rede tanto as relações entre as pessoas quanto as citações que ligam um artigo a outro. O que essas redes nos permitem entender?

- **Tema 1** · [Mensuração e inferência em redes sociais](references/social-capital/README.pt-BR.md)
- **Tema 2** · [Relações sociais e saúde](references/health-networks/README.pt-BR.md)
- **Tema 3** · [Citações e avaliação da pesquisa](INDEX.pt-BR.md#topic-3)

<a id="simulação"></a>

### Parte II · Simulação

Imagine que as pessoas mudem a maneira de agir ao observar as escolhas dos outros e suas consequências. Como a comunidade mudaria se isso se repetisse ao longo do tempo?

- **Tema 4** · [Teoria dos jogos e interação social](references/game-theory/README.pt-BR.md)
- **Tema 5** · [Poder, punição e a confissão como instituição](INDEX.pt-BR.md#topic-5)
- **Tema 6** · [Simulação social baseada em agentes](INDEX.pt-BR.md#topic-6)

### Parte III · Atores e objetos

Suponha que, em uma simulação, um único agente decida quem punir. Se várias pessoas, normas e registros influenciam a decisão, onde traçar os limites desse agente?

- **Tema 7** · [Teoria ator-rede](INDEX.pt-BR.md#topic-7)
- **Tema 8** · [Ontologia orientada a objetos](INDEX.pt-BR.md#topic-8)
- **Tema 9** · [Teoria do agenciamento](INDEX.pt-BR.md#topic-9)

[Material de pesquisa · Portfólio inacabado do projeto de conclusão de curso](INDEX.pt-BR.md#capstone-2024)

## Exemplos e verificações

- [Listas vazias e respostas indeterminadas](references/health-networks/README.pt-BR.md#input-boundaries)
- [Identificação precoce de artigos muito citados](references/citation-ranks/README.pt-BR.md)
- [Quantas vezes contamos a mesma entrada?](references/input-checks/README.pt-BR.md) · [Registro da pesquisa e contribuições da IA](RESEARCH.md#pt-br-input-checks)
- [Relatos de tentativas de mediação e centralidade de intermediação](examples/02-third-party/README.pt-BR.md)

<details>
<summary>Exemplo introdutório</summary>

Em uma pesquisa simulada sobre a quem se recorre em busca de orientação, B respondeu que não procurou ninguém. C não respondeu. A indicou B e C.

Execute o exemplo na raiz do repositório com Python 3.12.

PowerShell

```powershell
Get-Content examples/01-advice/responses.tsv | python -B examples/01-advice/advice.py
```

Bash

```sh
python -B examples/01-advice/advice.py < examples/01-advice/responses.tsv
```

B não fez nenhuma indicação. Não se sabe quantas indicações C fez (`UNKNOWN`). C recebeu uma indicação.

[Ausência de resposta e declaração explícita de que ninguém foi indicado](examples/01-advice/README.pt-BR.md) · [responses.tsv](examples/01-advice/responses.tsv)

</details>

## Créditos e contribuições

[Registro da pesquisa e contribuições da IA](RESEARCH.md#pt-br) · [Como citar](CITATION.cff) · [Como contribuir](CONTRIBUTING.md#pt-br) · [Licenças](LICENSING.md#pt-br) · [Instruções para agentes](AGENTS.md)

<details>
<summary>Registro completo</summary>

[01](RESEARCH.md#pt-br-01) · [02](RESEARCH.md#pt-br-02) · [03](RESEARCH.md#pt-br-03) · [04](RESEARCH.md#pt-br-04) · [05](RESEARCH.md#pt-br-05) · [06](RESEARCH.md#pt-br-06) · [07](RESEARCH.md#pt-br-07) · [08](RESEARCH.md#pt-br-08) · [09](RESEARCH.md#pt-br-09) · [10](RESEARCH.md#pt-br-10) · [11](RESEARCH.md#pt-br-11) · [12](RESEARCH.md#pt-br-12) · [13](RESEARCH.md#pt-br-13) · [14](RESEARCH.md#pt-br-14) · [15](RESEARCH.md#pt-br-15) · [16](RESEARCH.md#pt-br-16) · [17](RESEARCH.md#pt-br-17) · [18](RESEARCH.md#pt-br-18) · [Transferência do repositório](RESEARCH.md#pt-br-transfer)

[Apache-2.0](LICENSE) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)

</details>

<details>
<summary>Contribuições da IA aos estudos anteriores</summary>

[Contribuições da IA aos estudos anteriores](RESEARCH.md#pt-br) · OpenAI Codex `gpt-6.3-astra` (`high`, `ultra`) · Anthropic Claude Code `claude-fable-5-2` (`max`, `medium`¹) · `claude-opus-5-6` (`high`)

¹ Apenas para resumir o trabalho interrompido.

[Página inicial e índice](RESEARCH.md#pt-br) · OpenAI Codex `gpt-6.3-astra` (`high`) · Sem revisão independente

Por decisão da pessoa responsável pela pesquisa, o repositório foi transferido para Metasociology. O OpenAI Codex `gpt-6.3-astra` (`ultra`) realizou a transferência, atualizou os links e os dados de citação, editou as cinco versões e fez as próprias verificações. Uma sessão de apoio com a mesma configuração examinou os links antes da transferência. Os resultados da pesquisa permanecem os mesmos.

</details>
