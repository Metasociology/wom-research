# wom-research

[English](README.md) · [한국어](README.ko.md) · [日本語](README.ja.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md)

**O que mais precisamos observar para distinguir duas situações que parecem idênticas nos registros?**

Traduzimos para código os métodos de mensuração e as etapas do raciocínio de artigos de ciências sociais. Ao executar o código em várias linguagens de programação, verificamos se as conclusões decorrem das observações e das premissas dos pesquisadores. Depois, mantemos os dados fixos e verificamos se a conclusão muda quando alteramos uma premissa.

[Índice completo](INDEX.pt-BR.md) · [documents.tsv](documents.tsv)

<a id="programa-de-pesquisa-metasociology--14"></a>

## Primeira linha de pesquisa da Metasociology

Ao traduzir o raciocínio para código, podemos identificar premissas que o artigo deixa implícitas. Se uma IA acrescenta uma dessas premissas ao reproduzir um estudo, outros pesquisadores precisam saber em que ponto a interpretação da IA entrou na análise. Os casos que reunimos na primeira linha orientam as escolhas da segunda. É com base neles que decidimos o que será preciso expressar em wom, uma linguagem de programação pensada desde o início para ser usada pela IA.

Ao reproduzir o mesmo estudo em várias linguagens, conseguimos distinguir as escolhas de quem pesquisa dos efeitos das configurações padrão de cada linguagem. Como mostra a [comparação entre nove linguagens](examples/cross-language/README.pt-BR.md#design), essas diferenças nos ajudam a decidir quais regras o pesquisador deve poder explicitar em wom.

[Metasociology](https://github.com/Metasociology/.github/blob/main/profile/README.pt-BR.md) · [O problema wom](references/wom-problem/README.pt-BR.md) · [O sentido do nome](references/wom-problem/README.pt-BR.md#name-and-scope)

**wom-research** · [wom](https://github.com/Metasociology/wom/blob/main/README.pt-BR.md) · [Black Box et al.](https://github.com/Metasociology/black-box-et-al/blob/main/README.pt-BR.md) · [Words & Conditions](https://github.com/Metasociology/words-and-conditions/blob/main/README.pt-BR.md)

[Registro de edição e revisão](RESEARCH.md#pt-br-research-design)

<a id="estudos"></a>
<a id="os-quatro-temas-de-wom-research"></a>
<a id="topics"></a>

## Temas de pesquisa

A Parte I inclui exemplos que você pode executar e código para verificar o raciocínio dos estudos publicados. As partes II a VI apresentam as perguntas de cada tema. As partes II e III também trazem sugestões de leitura.

<a id="conexões"></a>

### Parte I · Conexões

Para explicar como os resultados de uma pesquisa influenciaram o comportamento das pessoas, precisamos saber primeiro a quem chegaram e por quais caminhos. Podemos representar em rede tanto as relações entre as pessoas quanto as citações que ligam um artigo a outro. O que essas redes nos permitem entender?

- **Tema 1** · [Mensuração e inferência em redes sociais](references/social-capital/README.pt-BR.md)
- **Tema 2** · [Relações sociais e saúde](references/health-networks/README.pt-BR.md)
- **Tema 3** · [Citações e avaliação da pesquisa](INDEX.pt-BR.md#topic-3)

[157 regras em nove linguagens de programação](examples/cross-language/README.pt-BR.md) · [Execução e alcance das verificações](examples/cross-language/README.pt-BR.md#replay)

<a id="simulação"></a>

### Parte II · Simulação

Imagine que, em uma rede como as da Parte I, as pessoas mudem a maneira de agir ao observar as escolhas dos outros e suas consequências. Como a comunidade mudaria se isso se repetisse ao longo do tempo?

- **Tema 4** · [Teoria dos jogos e interação social](references/game-theory/README.pt-BR.md)
- **Tema 5** · [Poder, punição e a confissão como instituição](INDEX.pt-BR.md#topic-5)
- **Tema 6** · [Simulação social baseada em agentes](INDEX.pt-BR.md#topic-6)

### Parte III · Atores e objetos

Imagine que, em uma simulação da Parte II, um único agente decida sobre a punição. Se várias pessoas seguem normas para examinar os registros e tomar a decisão, onde traçar os limites desse agente?

- **Tema 7** · [Teoria ator-rede](INDEX.pt-BR.md#topic-7)
- **Tema 8** · [Ontologia orientada a objetos](INDEX.pt-BR.md#topic-8)
- **Tema 9** · [Teoria do agenciamento](INDEX.pt-BR.md#topic-9)

### Parte IV · Empreendedorismo

Na Parte III, perguntamos em que condições podemos tratar várias pessoas como um único ator. Imagine que uma pessoa tenha percebido uma possibilidade e outra tenha encontrado uma forma de concretizá-la. Quando atribuímos uma inovação a um único empreendedor, até que ponto o mérito é dele?

- **Tema 10** · [A natureza e a formação do espírito empreendedor](INDEX.pt-BR.md#topic-10)
- **Tema 11** · [Inovação, descoberta e criação de oportunidades](INDEX.pt-BR.md#topic-11)
- **Tema 12** · [Empreendedorismo e desenvolvimento social](INDEX.pt-BR.md#topic-12)

### Parte V · Oportunidades e recompensas

Como sugere [o exemplo da Parte IV](INDEX.pt-BR.md#topic-12), o fracasso de uma pessoa pode abrir uma oportunidade para outra. Quem cria uma oportunidade é também quem recebe a maior recompensa por ela?

- **Tema 13** · [Posição social e formação de laços](INDEX.pt-BR.md#topic-13)
- **Tema 14** · [Redes sociais e aquisição de status](INDEX.pt-BR.md#topic-14)
- **Tema 15** · [Instituições e estrutura de recompensas](INDEX.pt-BR.md#topic-15)

### Parte VI · Línguas e interdependência humana

Imagine a história da Torre de Babel ao contrário. Se os seres humanos, que se espalharam pelo mundo e passaram a falar línguas diferentes, voltassem a se entender, será que se reuniriam de novo em um só lugar para construir a mesma torre?

- **Tema 16** · [Diversidade linguística e evolução cultural](INDEX.pt-BR.md#topic-16)
- **Tema 17** · [Tradução e compreensão mútua](INDEX.pt-BR.md#topic-17)
- **Tema 18** · [Conexões globais e diferenciação dos grupos](INDEX.pt-BR.md#topic-18)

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

[Página inicial e índice originais](RESEARCH.md#pt-br) · OpenAI Codex `gpt-6.3-astra` (`high`) · Sem revisão independente

Por decisão da pessoa responsável pela pesquisa, o repositório foi transferido para Metasociology. O OpenAI Codex `gpt-6.3-astra` (`ultra`) realizou a transferência, atualizou os links e os dados de citação, editou as cinco versões e fez as próprias verificações. Uma sessão de apoio com a mesma configuração examinou os links antes da transferência. Os resultados da pesquisa permanecem os mesmos.

</details>
