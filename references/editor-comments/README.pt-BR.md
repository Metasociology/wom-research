# Um campo confidencial em branco significa que os comentários concordam?

[English](README.md) · [한국어](README.ko.md) · [日本語](README.ja.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md)

[Primeira linha de pesquisa · wom-research](../../README.pt-BR.md#topics) › [Tema 3 · Citações e avaliação da pesquisa](../../INDEX.pt-BR.md#topic-3)

Dos 86 pareceres que recomendavam rejeição, 48 tinham comentários tanto para os autores quanto para os editores. Contar os 38 campos em branco como concordâncias dá 69/86. Comparar apenas os casos com os dois textos dá 31/48. As taxas respondem a perguntas diferentes.

**EC01.2** · [12](../../RESEARCH.md#pt-br-12) · [CITATION.cff](../../CITATION.cff) · [LICENSING.md](../../LICENSING.md)

## Quais avaliações foram observadas?

**E** · Bridget C. O’Brien, Anthony R. Artino Jr, Joseph A. Costello, Erik Driessen & Lauren A. Maggio (2021-11-29). [Transparency in peer review: Exploring the content and tone of reviewers’ confidential comments to editors](https://doi.org/10.1371/journal.pone.0260558). *PLOS ONE* 16(11), e0260558. `sec007–013`, `sec018`.

Periódico estudado · *Perspectives on Medical Education*.

Escolhemos o estudo porque registrou separadamente os comentários que os autores não podiam ver. Na avaliação simples-cega de um periódico, os pareceristas conheciam os nomes dos autores, mas os autores não conheciam os dos pareceristas. Incluíram-se as primeiras avaliações externas de pesquisas originais, descrições de inovações educacionais e artigos de revisão submetidos entre 2019-01-01 e 2020-08-24. Excluíram-se as reavaliações após a revisão do manuscrito. Os comentários ao editor eram opcionais.

Segundo sec011, parágrafo 3, quatro pessoas codificaram os primeiros 15 pareceres de forma independente e discutiram diferenças para revisar o manual. Duas o aplicaram de forma independente aos 35 seguintes e discutiram suas decisões. Duas pessoas por parecer conciliaram os códigos dos demais. O consenso não revela a concordância inicial.

## EC-U · Mudança do denominador

As tabelas 1–2 e sec012–013 registram comentários ao editor em 176 de 358 pareceres. De 233 pareceristas, 136 usaram o campo ao menos uma vez e 29 o usaram e o deixaram em branco em ocasiões diferentes. De 168 manuscritos, 25 tiveram um parecer. A fração 25/168 equivale a aproximadamente 14,88%. A tabela indica 14,8% e o arredondamento para uma casa decimal dá 14,9%. Desconhece-se o motivo.

## EC-C · Concordância de conteúdo

Em sec011 e sec018, a comparação abrange apenas recomendações de rejeição. A discordância se concentra em ressalvas sobre o manuscrito comunicadas apenas ao editor. Com 17 discordâncias, a concordância é de 80,23% incluindo os campos em branco e 64,58% excluindo-os. A primeira taxa mede a ausência de uma ressalva adicional identificada e a segunda mede a concordância quando existem os dois textos. A recomendação não determina a rejeição final. As taxas não medem identidade textual, tom ou omissões de pedidos de citações.

## EC-M · Dois extremos possíveis para o número de manuscritos

Na tabela 1, as quantidades de manuscritos com 1–5 pareceres são 25, 106, 28, 8 e 1. Os 64 manuscritos com mais pareceres comportam apenas 175, de modo que pelo menos 65 tiveram comentários ao editor. Distribuir os comentários pelo maior número possível de manuscritos em cada tipo dá o limite superior de 106 + 50 + 6 = 162.

Comparamos distribuições simuladas com os totais marginais por tipo e situação no momento da observação mantidos fixos. As duas últimas colunas contam pareceres. Os códigos de tipo e situação começam em 0 na ordem da tabela em cada grupo. Tipo e situação classificam os mesmos manuscritos. Não se somam os totais.

|Grupo|Manuscritos|Com comentários|Em branco|
|---|---:|---:|---:|
|Pesquisa original|109|106|120|
|Inovação educacional|50|64|50|
|Artigos de revisão|9|6|12|
|Aceitos|56|57|64|
|Rejeitados|88|99|94|
|Em andamento|23|18|24|
|Retirados|1|2|0|

Cada linha de groups indica tipo, situação, pareceres, pareceres com comentários e número de manuscritos com essa configuração. roster_shifts indica os deslocamentos circulares dos identificadores simulados. De 233 pareceristas, 75 avaliam mais de uma vez, com 1–9 pareceres por pessoa e sem repetir parecerista no mesmo manuscrito. Ambos os exemplos atendem às condições. Os limites 65 e 162 não formam um intervalo de confiança. Não verificamos todos os valores intermediários nem os vínculos reais.

## Reprodução e revisão

Execute os comandos aqui com as bibliotecas padrão do Python 3.12 e do Node.js 24. O Python verifica as duas distribuições e erros de contagem e categoria. O JavaScript desagrega a entrada por parecer para comparação. O índice associa cada id a fonte e localização, condição e unidade, saída ordenada (expected) e item não observado (unknown). O esquema verifica a estrutura do índice. A saída esperada aparece abaixo.

```sh
python -B check.py
node crosscheck.mjs
```

```text
EC-U 176/358 136/233 14.9
EC-C 69/86 31/48
EC-M 65 162
EC-U EC-C EC-M OK
```

[claims.json](claims.json) · [schema.json](schema.json) · [examples.json](examples.json) · [arrangements.py](arrangements.py) · [check.py](check.py) · [crosscheck.mjs](crosscheck.mjs)

Dados indicados no artigo · [10.5281/zenodo.5128723](https://doi.org/10.5281/zenodo.5128723). O artigo publicado traz a indicação CC0 1.0. Citamos separadamente os dados indicados no artigo sem verificar arquivos, direitos ou linhas individuais. Os exemplos dispensam esses dados e serviços pagos. As licenças do repositório se aplicam aqui ao nosso texto e código.

A pessoa responsável definiu a direção da pesquisa. OpenAI Codex `gpt-6.3-astra` (ultra) conferiu o artigo, elaborou as distribuições simuladas, implementou os programas, escreveu as cinco versões e fez a autoverificação. Outra instância do Codex com as mesmas configurações conferiu as contagens e os limites de EC01.1. Anthropic Claude Code `claude-opus-5-6` (high) revisou os cálculos e a análise anterior da fonte. EC01.2 incorpora as etapas de codificação e a divergência nos percentuais publicados. A verificação separada do Codex abrange os cinco textos, a evidência e o código. Não houve revisão acadêmica ou linguística humana.
