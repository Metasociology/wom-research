# Os pareceristas concordam menos quando a avaliação bibliométrica é inconclusiva?

[English](README.md) · [한국어](README.ko.md) · [日本語](README.ja.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md)

[Primeira linha de pesquisa · wom-research](../../README.pt-BR.md#topics) › [Tema 3 · Citações e avaliação da pesquisa](../../INDEX.pt-BR.md#topic-3)

Depende do grupo de referência. No segundo exercício, a concordância no grupo inconclusivo foi maior em seis de dez áreas na comparação com o grupo de classificação definitiva e em cinco na comparação com toda a área.

**AM01.3** · [15](../../RESEARCH.md#pt-br-15) · [CITATION.cff](../../CITATION.cff) · [LICENSING.md](../../LICENSING.md)

## AM-N · Amostras e avaliações ausentes

Alberto Baccini, Lucio Barabesi & Giuseppe De Nicolao (2020-11-18). [On the agreement between bibliometrics and peer review: Evidence from the Italian research assessment exercises](https://doi.org/10.1371/journal.pone.0242520). *PLOS ONE* 15(11), e0242520. § 1 ¶ 4, §§ 3–6. AM-K · § 5 ¶¶ 11–12 (3)–(4), ¶¶ 5, 8 (1)–(2).

Escolhemos um estudo que aplicou a bibliometria e a avaliação por pares aos mesmos artigos e também informou a concordância entre dois pareceristas. As amostras foram estratificadas por área entre artigos de periódicos submetidos aos exercícios italianos de avaliação da pesquisa. EXP1 cobre os trabalhos de 2004–2010 e EXP2 os de 2011–2014. Esses anos não bastam para conhecer a janela de citações de cada artigo.

A primeira amostra da tabela 1 tem 9.199 artigos. Para a segunda, a soma por área na tabela 2 é 7.559 e o total publicado é 7.667. Desconhece-se a razão da diferença de 108. Separadamente, faltam avaliações por pares de 503 artigos. O período, o número de categorias, o conhecimento da participação no experimento e os dados ausentes variaram juntos. Não se pode atribuir a diferença apenas ao tempo.

## AM-R · Concordância entre dois pareceristas

DBR indica o grupo com classificação definitiva baseada em citações e indicadores de periódicos, IR o grupo com avaliação inconclusiva e ALL a área inteira. A área 13 usou apenas a classificação de periódicos e não tem IR, por isso ficou fora das duas comparações. Os pareceristas também receberam informações bibliométricas quando disponíveis. Distinguimos as duas notas individuais da nota final atribuída depois.

Nas tabelas 5–6 comparamos as estimativas pontuais do coeficiente kappa ponderado κ₁ entre os dois pareceristas nos artigos com ambas as notas. Cada célula mostra o número de áreas com estimativa mais alta em IR dividido pelo número de áreas comparáveis. Cada área conta uma vez. Nenhuma coluna mede a concordância entre os dois métodos de avaliação.

|Exercício|IR > DBR|IR > ALL|
|---|---:|---:|
|EXP1|2/9|2/9|
|EXP2|6/10|5/10|

Na área 2 do EXP2, DBR 19,50 < IR 20,29 < ALL 21,13. Os números equivalem a 100 vezes κ₁ e diferem do percentual de notas idênticas. Só essa área muda de classificação entre as duas comparações. Não testamos a significância estatística nem o efeito causal da avaliação inconclusiva.

## AM-K · O que fica em aberto quando faltam notas

Comparamos agora a classificação bibliométrica com a nota final da avaliação por pares. Nos artigos com ambas, usamos `o` para a concordância observada e `e` para a esperada ao combinar as distribuições marginais de forma independente. Assim, κ=(o−e)/(1−e). O coeficiente não é definido se e=1 ou se não há casos completos. Simplificamos os pesos de concordância parcial e de amostragem em um exemplo sintético com duas categorias, um ponto apenas por coincidência exata e pesos iguais por artigo.

As linhas representam as categorias bibliométricas e as colunas as duas categorias finais da avaliação por pares e a ausência de nota. Com as linhas (3,1,0) e (1,3,2), seis de oito casos completos coincidem e κ=1/2. Atribuindo a primeira categoria a zero, um ou dois casos ausentes, o κ dos dez artigos passa a 7/12, 2/5 ou 3/13, respectivamente. O valor pode aumentar ou diminuir. Esses exemplos não estimam as notas ausentes reais.

## Reprodução e revisão

Execute nesta pasta com os recursos padrão do Python 3.12 e do Node.js 24. O Python usa inteiros e frações. O JavaScript enumera os pares de notas e as atribuições aos casos ausentes. O Python rejeita contagens negativas ou fracionárias e tabelas com dimensões incorretas.

```sh
python -B check.py
node crosscheck.mjs
```

```text
AM-N 7559 7667 108 503
AM-R 2/9 2/9 6/10 5/10
AM-K 1/2 7/12 2/5 3/13
AM-N AM-R AM-K OK
```

[claims.json](claims.json) · [schema.json](schema.json) · [check.py](check.py) · [crosscheck.mjs](crosscheck.mjs)

O índice relaciona cada id com a localização na fonte, as condições, as unidades, as saídas em ordem (expected) e as lacunas (unknown). O campo inputs inclui os pares de contagens de amostra e dados ausentes por área da tabela 2, o total publicado da amostra e duas diferenças por área elegível (IR−DBR, IR−ALL) em unidades de 1/10000 de κ. O esquema confere a versão, a estrutura e os valores especificados. O artigo foi publicado sob CC BY 4.0. Não verificamos os [dados citados](https://doi.org/10.5281/zenodo.3727460) nem reproduzimos a estimação original. Os termos do repositório regem nossos comentários e código. Não são necessários serviços pagos.

A pessoa responsável definiu a direção da pesquisa. OpenAI Codex `gpt-6.3-astra` (ultra) conferiu a fonte, construiu os exemplos, implementou os cálculos, escreveu as cinco versões e fez a autoverificação. Outra instância do Codex com as mesmas configurações verificou AM01.1 e AM01.A05.1. Anthropic Claude Code `claude-opus-5-6` (high) revisou a análise anterior. AM01.3 distingue os dois grupos de referência do exemplo de notas ausentes. A revisão separada do Codex abrange os cinco textos, a ligação com a fonte e o código. Não houve revisão acadêmica ou linguística humana.
