# Descobrir citações mais tarde pode mudar qual previsão acerta mais?

[English](README.md) · [한국어](README.ko.md) · [日本語](README.ja.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md)

[Primeira linha de pesquisa · wom-research](../../README.pt-BR.md#topics) › [Tema 3 · Citações e avaliação da pesquisa](../../INDEX.pt-BR.md#topic-3)

Imagine 200 artigos de 2004. Encontramos citações de 13 artigos registrados como não citados. Dependendo de quais sejam esses 13, o modelo pode empatar com a regra de classificar todos como citados ou acertar 26 artigos a mais. A diferença depende da previsão inicial para cada artigo.

**CT01.3** · [16](../../RESEARCH.md#pt-br-16) · [CITATION.cff](../../CITATION.cff) · [LICENSING.md](../../LICENSING.md)

## CT-W · Quando a citação ocorreu e quando foi identificada

Dani Yogatama, Michael Heilman, Brendan O’Connor, Chris Dyer, Bryan R. Routledge & Noah A. Smith (2011). [Predicting a Scientific Community’s Response to an Article](https://aclanthology.org/D11-1055/). *Proceedings of EMNLP*, 594–604. D11-1055. §2.2 (595), Fig. 3 (599), §5.3 (600).

A tabela 1 e a seção §2.2 abrangem 4026 artigos de ACL, EACL, HLT e NAACL publicados em 1980–2006. Os autores incluíram trabalhos curtos, demonstrações e pesquisas de estudantes nos volumes complementares. Excluíram periódicos, oficinas e, nesta coleção, a EMNLP. Um artigo conta como citado se recebeu ao menos uma citação de trabalhos dessas conferências nos três anos após a publicação, excluídas as autocitações. A proporção global de 54% sem citações não identifica a classe majoritária de cada ano.

§2.2 → D. R. Radev, M. T. Joseph, B. Gibson & P. Muthukrishnan (2009a). *A bibliometric and network analysis of the field of computational linguistics*. JASIST. D. R. Radev, P. Muthukrishnan & V. Qazvinian (2009b). *The ACL Anthology Network corpus*. ACL Workshop on Natural Language Processing and Information Retrieval for Digital Libraries.

Na figura 3 e na seção §5.3, os autores extrapolaram resultados incompletos dos últimos anos de treinamento. Após ler as previsões anuais da tabela 4, examinamos a sensibilidade dos rótulos de avaliação. Uma citação feita nos três anos entra no cálculo mesmo se identificada depois. Uma citação feita após essa janela fica de fora. Não há evidências de omissões reais.

## CT-J · Quando o modelo perde a vantagem

Fixamos as previsões para os mesmos n artigos de teste de um ano, com pesos iguais. Inicialmente, P artigos foram citados e o modelo de séries temporais com texto e metadados teve T acertos. Supomos T > max(P, n−P). Mudamos apenas k rótulos de não citado para citado. O modelo perde j acertos nos artigos que havia classificado corretamente como não citados e ganha k−j nos demais.

O modelo passa a ter T+k−2j acertos. A vantagem sobre prever sempre citado é T−P−2j. Sobre prever sempre não citado, é T−(n−P)+2(k−j) e não diminui. A vantagem estrita sobre a melhor previsão constante após a correção desaparece pela primeira vez em j=⌈(T−P)/2⌉. Como havia ao menos T−P acertos entre os não citados, é possível escolher essa quantidade em um exemplo hipotético. Se T−P for par, há empate. Se for ímpar, o modelo fica um acerto atrás.

M é a acurácia de prever sempre a classe majoritária no treinamento. Se a maioria era de citados, P/n=M. Se era de não citados, P/n=1−M. Admitimos ±0,5 ponto percentual em cada acurácia publicada. Os intervalos mostram (T−P)/(2n) em porcentagem antes do arredondamento para o inteiro superior em cada hipótese. A última coluna dá j para 200 artigos hipotéticos com as taxas publicadas.

| Ano | M | T/n | Maioria citada no treinamento | Maioria não citada no treinamento | j nessa ordem |
|---|---:|---:|---:|---:|---:|
|2004|56%|69%|6–7%|12–13%|13 · 25|
|2005|60%|70%|4,5–5,5%|14,5–15,5%|10 · 30|
|2006|50%|72%|10,5–11,5%|10,5–11,5%|22 · 22|

Os limites inferiores conservadores da parcela necessária do total avaliado são 6%, 4,5% e 10,5%, respectivamente. A taxa real de correção é desconhecida. Diante de uma regra fixa que continua prevendo não citado porque essa era a maioria no treinamento, a vantagem do modelo não diminui.

## CT-P · Mesmo número de correções, resultados diferentes

No exemplo hipotético de 2004, o modelo acerta os 112 artigos citados e 26 dos 88 não citados, num total de 138. Se corrigirmos 13 desses 26, os acertos serão 125, 125 e 75. Se corrigirmos 13 dos 62 erros, serão 151, 125 e 75. A ordem é modelo, sempre citado e sempre não citado.

A amostra de teste e as previsões ficam fixas e as correções vão apenas de não citado para citado. Acrescentar ou excluir artigos, permitir correções no sentido inverso ou treinar novamente exige outro cálculo. A comparação empírica requer previsões individuais, datas das citações e de sua identificação, fim da observação e classe majoritária no treinamento.

## Reprodução e limites

`check.py` não lê nem verifica o texto ou as tabelas deste documento. Nesta pasta, use os recursos padrão do Python 3.12 e do Node.js 24. O Python verifica as fórmulas, os limiares inteiros, um artigo de cada lado e quatro entradas inválidas. O JavaScript constrói os rótulos e as previsões de 200 artigos individuais. A saída segue a ordem dos comandos.

```sh
python -B check.py
node crosscheck.mjs
```

```text
CT-W 6-7 12-13 4.5-5.5 14.5-15.5 10.5-11.5 10.5-11.5
CT-J 13 25 10 30 22 22
CT-P 125 125 75 / 151 125 75
CT-J 13 25 10 30 22 22 OK
```

[claims.json](claims.json) · [schema.json](schema.json) · [check.py](check.py) · [crosscheck.mjs](crosscheck.mjs)

No índice, forecast apresenta ano, M e T/n, com as duas taxas em porcentagem. fields indica as unidades e a ordem da saída. unknown registra as informações não confirmadas. O esquema fixa a estrutura e os valores desta edição. Distinguem-se os dados publicados e os exemplos hipotéticos. Não verificamos a versão dos dados originais nem as previsões individuais e não treinamos os modelos novamente. Os direitos sobre o artigo e o corpus permanecem com os respectivos titulares.

A pessoa responsável pela pesquisa definiu o rumo. OpenAI Codex `gpt-6.3-astra` (ultra) conferiu a literatura, deduziu as fórmulas, preparou exemplos e código, redigiu as cinco versões e realizou as verificações internas. Outro Codex com a mesma configuração revisou CT01.1 e o esclarecimento temporal CT01.2. Anthropic Claude Code `claude-opus-5-6` (high) revisou as análises anteriores. CT01.3 reúne a janela de observação e as duas referências em um exemplo. O Codex responsável por esta edição verificou a edição, as traduções e as implementações. Não houve revisão acadêmica nem de tradução por uma pessoa.
