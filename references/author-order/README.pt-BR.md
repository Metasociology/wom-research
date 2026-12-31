# As equipes que assinam em ordem alfabética são menores dentro da mesma área?

[English](README.md) · [한국어](README.ko.md) · [日本語](README.ja.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md)

[Primeira linha de pesquisa · wom-research](../../README.pt-BR.md#topics) › [Tema 3 · Citações e avaliação da pesquisa](../../INDEX.pt-BR.md#topic-3)

Depois de subtrair as médias de cada área e reunir todos os artigos, a correlação continua negativa. Na contabilidade, os mesmos resumos publicados admitem uma correlação tanto positiva quanto negativa.

**FC01.3** · [14](../../RESEARCH.md#pt-br-14) · [CITATION.cff](../../CITATION.cff) · [LICENSING.md](../../LICENSING.md)

## FC-Q · Ordem alfabética por acaso

Steven T. Joanis & Vivek H. Patil (2021-05-05). [Alphabetical ordering of author surnames in academic publishing: A detriment to teamwork](https://doi.org/10.1371/journal.pone.0251176). *PLOS ONE* 16(5), e0251176. `sec009–011, sec013–014`.

Escolhemos um estudo que apresenta o tamanho das equipes, a ordem de autoria e a composição por área. Em cada ano de 1999–2018, os autores selecionaram periódicos nas posições 1–4 e 11–14 do SJR em quatro áreas de administração. Na falta de artigos elegíveis, usaram o periódico seguinte. Dos 31.512 registros, restaram 26.720 após os filtros de tipo de documento e tamanho. A exclusão de 5.358 artigos com um único autor deixou 21.362 artigos em coautoria. O limite de exclusão difere entre sec009 (mais de oito coautores) e sec013 (61 artigos com mais de sete). Usamos a amostra final da tabela 1 sem subtrair os 61 novamente.

A vale 1 se a lista completa segue a ordem alfabética dos sobrenomes e 0 caso contrário. A proporção observada foi de 56,0%. Como os artigos com um único autor foram excluídos e a tabela 1 indica de 1 a 7 coautores, interpretamos C como o número de autores menos um. O código original de construção da variável não foi verificado. Sem empates na ordenação dos nomes e com permutações equiprováveis, a probabilidade de ordem alfabética para C=c é 1/(c+1)!, ou seja, 1/2 para dois autores e 1/6 para três.

Ponderamos as probabilidades pelo número de artigos. Enumeramos as contagens inteiras compatíveis com as médias e os desvios padrão dos indicadores de tamanho e de C na tabela 1, com margem de ±0,0005 e divisores n e n−1 para a variância em cálculos separados. A proporção esperada pelo modelo é de aproximadamente 30,7421–30,7652%. Embora 30,8% seja uma aproximação, o limite inferior arredondado para uma casa decimal dá 30,7%. Desconhece-se a fração das listas em ordem alfabética observadas que resultou do acaso.

## FC-P · Após subtrair as médias de quatro áreas

A tabela 2 informa correlação simples r(A,C) de −0,307. Aqui p é a proporção da área na amostra final. As correlações do indicador da área com A e C são a e c. Supomos os mesmos artigos com pesos iguais e exatamente uma área por artigo. As duas variáveis precisam manter variação depois de subtraídas as médias de cada área.

|Área|p|a|c|
|---|---:|---:|---:|
|Contabilidade|0,284|0,454|−0,067|
|Comportamento organizacional|0,188|−0,129|0,056|
|Tecnologia empresarial|0,268|−0,150|0,015|
|Marketing|0,260|−0,200|0,003|

A média por área de A padronizada na amostra inteira é a√((1−p)/p), pois a covariância com o indicador da área equivale a p vezes essa média. Repetimos o cálculo com C. Subtraímos B, a soma dos produtos das duas médias ponderados por p, e dividimos pelo produto dos desvios padrão residuais.

`B = Σ(1−p)ac`

`ρ = (r−B) / √[(1−Σ(1−p)a²)(1−Σ(1−p)c²)]`

Com os valores publicados, ρ ≈ −0,312315. Ao permitir ±0,0005 separadamente para p, a, c e r e combinar os extremos de cada termo, obtemos o intervalo conservador −0,314 < ρ < −0,311. Ele não representa um intervalo de confiança nem os extremos exatos. Não calculamos a média das correlações das áreas. Na tabela 3, modelo 2, a regressão de Poisson ajustada por ano tem C−1 como resposta. O coeficiente de A, −0,731, está em uma escala diferente da de ρ.

## FC-W · Duas tabelas sintéticas com sinais opostos na contabilidade

Construímos duas tabelas com 21.362 artigos cada. Da tabela I para a II, na contabilidade passamos 200 artigos com C=1 sem ordem alfabética para a categoria com essa ordem e fizemos o inverso com 200 artigos com C=2. Em comportamento organizacional invertemos as duas mudanças. Ambas as tabelas reproduzem, na precisão publicada, alguns resumos da tabela 1 e as 15 correlações entre seis variáveis da tabela 2. A correlação residual conjunta permanece em −0,31232433, enquanto a da contabilidade passa de +0,04364 para −0,16462.

O cruzamento de tamanho e ordem por área permite calcular a correlação interna. Com variâncias positivas, basta comparar as médias do número de coautores nos grupos com e sem ordem alfabética para conhecer o sinal. Dentro de uma área, equipes pequenas têm maior probabilidade de ficar em ordem alfabética por acaso. Para inferir que regras de autoria inibiram a colaboração, seriam necessárias mais evidências sobre normas e decisões de participação anteriores à lista final.

## Reprodução e revisão

Execute nesta pasta com os recursos padrão do Python 3.12 e do Node.js 24. O Python verifica os limites com números racionais e constrói as duas tabelas de inteiros. O JavaScript enumera novamente as distribuições de tamanho e confere as correlações por diferenças entre células ponderadas pelas frequências. Ambos rejeitam exemplos com contagens negativas ou sem variação residual.

```sh
python -B check.py
node crosscheck.mjs
```

```text
FC-Q 30.7421 30.7652
FC-P -0.312315 -0.314 -0.311
FC-W +0.04364 -0.16462 -0.31232433
FC-Q FC-P FC-W OK
```

[claims.json](claims.json) · [schema.json](schema.json) · [check.py](check.py) · [crosscheck.mjs](crosscheck.mjs)

O índice relaciona cada id com a localização na fonte, as condições, as unidades, os resultados em ordem (expected) e as lacunas (unknown). O esquema confere a versão, a estrutura e as saídas especificadas. O artigo foi publicado sob CC BY 4.0. Não examinamos nem incluímos o [conjunto de dados citado](https://doi.org/10.17026/dans-z72-4qp3). Os termos do repositório regem nossos comentários e código. Não são necessários serviços pagos.

A pessoa responsável definiu a direção da pesquisa. OpenAI Codex `gpt-6.3-astra` (ultra) conferiu a fonte, construiu as tabelas, implementou os cálculos, escreveu as cinco versões e fez a autoverificação. Outra instância do Codex com as mesmas configurações verificou FC01.1. Anthropic Claude Code `claude-opus-5-6` (high) revisou a análise anterior. FC01.3 reúne a interpretação do tamanho da equipe, o intervalo sob ordenação aleatória e a condição de variação residual. A revisão separada do Codex abrange os cinco textos, a ligação com a fonte e o código. Não houve revisão acadêmica ou linguística humana.
