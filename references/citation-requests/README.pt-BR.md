# As citações solicitadas a trabalhos do próprio parecerista são incorporadas com mais frequência?

[English](README.md) · [한국어](README.ko.md) · [日本語](README.ja.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md)

[Primeira linha de pesquisa · wom-research](../../README.pt-BR.md#topics) › [Tema 3 · Citações e avaliação da pesquisa](../../INDEX.pt-BR.md#topic-3)

Sim, na contagem dos pedidos individuais. A comparação se inverte quando contamos separadamente os resultados nos 373 manuscritos. Em 72 houve inclusão de pelo menos uma obra do parecerista (S) e em 102 houve inclusão de pelo menos uma obra classificada na outra categoria (I).

**RC01.3** · [13](../../RESEARCH.md#pt-br-13) · [CITATION.cff](../../CITATION.cff) · [LICENSING.md](../../LICENSING.md)

## CR-U · Fonte e unidades de observação

Erin Peebles, Marissa Scandlyn & Blair R. Hesp (2020-08-20). [A retrospective study investigating requests for self-citation during open peer review in a general medicine journal](https://doi.org/10.1371/journal.pone.0237804). *PLOS ONE* 15(8), e0237804. `sec006–009`.

Escolhemos um estudo que conferiu nas versões publicadas as referências solicitadas durante a avaliação e especificou como classificar os casos com dados insuficientes. Dos 466 artigos publicados na BMC Medicine em 2017–2018, foram incluídos 373. Foram excluídos os artigos sem avaliação por pares, os retratados após a publicação e aqueles com pelo menos um parecer inacessível. Não conhecemos a distribuição das 93 exclusões por motivo. O estudo não acompanhou todas as submissões rejeitadas.

Em sec006–007 e na tabela 1, várias rodadas do mesmo parecerista sobre um manuscrito contam como um parecer. Com exceção das obras já citadas na submissão inicial, toda referência mencionada em um parecer conta como pedido de citação, mesmo sem solicitação explícita. S designa pedidos de citação de obras de autoria ou coautoria do parecerista. I inclui os classificados como outros, inclusive quando faltam dados para identificá-los. Dos 932 pareceres, 241 contêm pedidos e 107 destes contêm S. Pareceres não contam pessoas distintas.

|Unidade|S|I|
|---|---:|---:|
|Pedidos individuais|127/195|201/386|
|Manuscritos que receberam esse tipo|72/94|102/149|
|Todos os manuscritos incluídos|72/373|102/373|

Comparamos as taxas de incorporação na direção S−I. Em 581 pedidos a diferença é de cerca de +13,06 pontos percentuais. Para os manuscritos, contamos a incorporação de pelo menos um pedido daquele tipo entre os que o receberam. Os denominadores têm 59 artigos em comum. Usando os 373 artigos como ambos os denominadores, a diferença é −30/373. O teste de associação entre três grupos de manuscritos do artigo não testa diretamente a diferença das duas taxas condicionais.

## CR-S · Correções hipotéticas dos pedidos

Mantemos fixos os registros S originais. Deixar de detectar mais incorporações reais em I poderia reduzir sua taxa aparente e exagerar S−I. Corrigir um registro I de não incorporado para incorporado reduziria a diferença em 1/386. A falta de informação por si só não determina a direção. Desconhecem-se o número, a composição e os resultados dos casos ambíguos.

Suponha que até k registros I originais possam mudar de classificação, de situação de incorporação ou de ambas e que sua composição seja desconhecida. Transferimos q para S. A expressão abaixo é o limite inferior da diferença multiplicada pelos dois denominadores positivos. S tem pelo menos 127 incorporações e I no máximo 201+k−q. A expressão não é uma porcentagem.

`127(386−q) − (201+k−q)(195+q) = 9827 − 328q − (195+q)(k−q)`

Para 0 ≤ q ≤ k ≤ 30 o mínimo ocorre com q=k. Basta transferir apenas pedidos I não incorporados para S sem incorporá-los. Com o limite de 29 o mínimo é +315 e com 30 é −13. Se exatamente 30 mudarem e pelo menos um já tiver sido incorporado, o mínimo será +212. Com essa condição, se mudar apenas a classificação, será +568. Não estimamos frequências ou probabilidades de erro.

## CR-M · Um contraexemplo por manuscrito

Suponha que cada um de 7 manuscritos distintos tenha recebido um único pedido I não incorporado. Transferir esses sete para S sem incorporá-los dá taxas condicionais de 72/101 e 102/142 e inverte o sinal. Se as transferências ocorrerem em um artigo que já tinha ambos os tipos e restar um I, os denominadores não mudarão. Desconhecemos a localização real dos erros, as intenções e a possível coerção.

## Reprodução e revisão

Execute os comandos aqui com as bibliotecas padrão do Python 3.12 e do Node.js 24. O Python verifica o limite e entradas inválidas. O JavaScript enumera separadamente as combinações de transferências e incorporações. A saída esperada aparece abaixo.

```sh
python -B check.py
node crosscheck.mjs
```

```text
CR-U 9827 72/94 102/149 -30/373
CR-S 315 -13 212 568
CR-M 72/101 102/142 -78
CR-U CR-S CR-M OK
```

[claims.json](claims.json) · [schema.json](schema.json) · [check.py](check.py) · [crosscheck.mjs](crosscheck.mjs)

O índice associa cada id a fonte e localização, condição e unidade, saída ordenada (expected) e item não observado (unknown). O esquema verifica a estrutura. O artigo foi publicado sob CC BY 4.0. Não verificamos nem incluímos registros individuais ou suplementos. As licenças do repositório se aplicam aqui ao nosso texto e código. Não há necessidade de serviços pagos.

A pessoa responsável definiu a direção da pesquisa. OpenAI Codex `gpt-6.3-astra` (ultra) conferiu a fonte, elaborou correções hipotéticas, implementou os cálculos, escreveu as cinco versões e fez a autoverificação. Outra instância do Codex com as mesmas configurações verificou CR01.1 e RC01.1. Anthropic Claude Code `claude-opus-5-6` (high) revisou a análise anterior da fonte e os cálculos. RC01.3 esclarece as unidades de pedido e manuscrito, os limites de alterações e a direção das omissões. A verificação separada do Codex abrange os cinco textos, a ligação com a fonte e o código. Não houve revisão acadêmica ou linguística humana.
