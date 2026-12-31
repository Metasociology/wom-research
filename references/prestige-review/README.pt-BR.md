# Artigos de autores de prestígio têm maior probabilidade de aceitação?

[English](README.md) · [한국어](README.ko.md) · [日本語](README.ja.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md)

[Primeira linha de pesquisa · wom-research](../../README.pt-BR.md#topics) › [Tema 3 · Citações e avaliação da pesquisa](../../INDEX.pt-BR.md#topic-3)

Suponha que, de 10 artigos aceitos, 6 tenham autores de prestígio na avaliação simples-cega e 4 na duplo-cega. Alterar apenas os denominadores das submissões pode inverter a ordem das taxas de aceitação com os mesmos 6 e 4 artigos.

**PV01.2** · [11](../../RESEARCH.md#pt-br-11) · [CITATION.cff](../../CITATION.cff) · [LICENSING.md](../../LICENSING.md)

## Por que comparar esses estudos?

F classifica o prestígio dos autores de artigos aceitos. S relaciona citações de trabalhos do parecerista à nota inicial. Escolhemos esses estudos para distinguir a visibilidade do nome do autor, a presença de uma citação ao parecerista e a percepção desses sinais antes da avaliação. Não agregamos as estimativas.

- **F** · Eitan Frachtenberg & Kelly S. McConville (2022-02-25). [Metrics and methods in the evaluation of prestige bias in peer review: A case study in computer systems conferences](https://doi.org/10.1371/journal.pone.0264131). *PLOS ONE* 17(2), e0264131.
- **S** · Ivan Stelmakh, Charvi Rastogi, Ryan Liu, Shuchi Chawla, Federico Echenique & Nihar B. Shah (2023-07-07). [Cite-seeing and reviewing: A study on citation bias in peer review](https://doi.org/10.1371/journal.pone.0283980). *PLOS ONE* 18(7), e0283980.

### F

F, tabela 1 e figuras 5–6, compara 2439 artigos aceitos em 56 conferências de 2017. A avaliação simples-cega (SB) oculta a identidade do parecerista e a duplo-cega (DB) oculta também a do autor. Quando bastava que um coautor atingisse ou superasse um limiar de publicações, a proporção em SB era maior para limiares acima de cerca de 100 artigos. Quando o índice h precisava superar o limiar, DB ficava à frente por cerca de 5–10 pontos percentuais. Desconhece-se o prestígio dos autores dos trabalhos rejeitados.

Em F, sec004 e sec019 e as legendas das figuras 3–4 divergem entre Welch e Student para as médias e entre o teste dos postos sinalizados de Wilcoxon e o teste bilateral não pareado para outra comparação. Com as linhas disponíveis para cada par na tabela 1, os testes bilaterais da correlação de Pearson não atendem a p < 0,01 em 2 dos 6 pares. Como as linhas e os comandos originais são desconhecidos, deixamos em aberto a afirmação de significância para todos os pares.

Os pares são submissões com tempo de existência da conferência (54 conferências, p ≈ 0,0479) e submissões com citações históricas por artigo (40 conferências, p ≈ 0,2804). Aplicamos `pearsonr` do SciPy 1.17.1 às linhas completas para cada par entre taxa de aceitação, submissões, tempo de existência e citações históricas por artigo da tabela 1.

### S · EC 2021 / ICML 2020

S, sec009–016 e tabelas 1–2, parte das submissões ainda ativas ao final da primeira avaliação em duas conferências. A EC aumentou as atribuições a pareceristas citados. A ICML não as alterou com base nesse critério. As citações não foram aleatorizadas. Com 283 submissões e 840 pares de parecerista e submissão, a análise paramétrica da EC estimou uma diferença inicial de +0,23 em uma escala de 5 pontos, subtraindo a nota do parecerista não citado da nota do citado. Os trabalhos mantidos tiveram notas maiores que os excluídos (sec021). A generalização para trabalhos com notas baixas ou para a aceitação final é incerta.

Se um parecerista não citado descontar pontos pela omissão de uma citação pertinente, a diferença poderá aumentar. Se o citado penalizar outra omissão, poderá ocorrer o inverso. A análise paramétrica da ICML não ajustou separadamente esse mecanismo. O dado de 3/63 vem da comparação não paramétrica. Em sec020, os erros de 1/50 entre as relações classificadas como citações e 0/50 entre as classificadas como ausências vêm de amostras distintas conforme a classificação observada.

## PV-A · Mudança do denominador

Cada modalidade recebe 20 trabalhos e aceita 10. No conjunto, 20 submissões têm um autor de prestígio. Se x delas vão para SB, os inteiros viáveis são 6–16. A diferença de proporções entre os aceitos é 1/5. A diferença nas taxas de aceitação entre as submissões com autor de prestígio é 6/x − 4/(20−x). Para x igual a 10, 12 e 14, obtêm-se 1/5, 0 e −5/21. Não estimamos a composição real das conferências.

|x|SB|DB|SB − DB|
|---:|---:|---:|---:|
|10|6/10|4/10|1/5|
|12|6/12|4/8|0|
|14|6/14|4/6|−5/21|

## PV-B · Em qual par está o erro?

Para cada uma de 50 submissões, pareamos as notas de um parecerista classificado como citado e outro como não citado. Os primeiros pares são (5,1) e (1,3). Os outros 48 são (3,3). A diferença média é 1/25. Ao corrigir um falso positivo, aquela submissão fica sem parecerista citado e sai da comparação. Excluir a primeira, a segunda ou qualquer outra dá −2/49, 4/49 ou 2/49. As amostras separadas de S não permitem reconstruir esses pares.

## PV-C · E se só soubermos o número de citações percebidas?

O indicador vale 1 se o parecerista percebeu a citação e 0 caso contrário.

Mantemos as notas e todos os vínculos corretos. Os 25 casos em que o parecerista percebeu a citação não exigem 25 pessoas diferentes. Comparamos a média das diferenças dentro de cada submissão entre esses 25 casos e os demais 25. Quando os dois primeiros são codificados como 00, 01, 10 e 11, as diferenças são −2/25, −6/25, 6/25 e 2/25. Há 126410606437752 configurações. Para estimar um efeito, seria preciso observar a percepção antes da atribuição da nota e distinguir outras explicações, como a especialização.

## Reprodução e revisão

Os três exemplos são simulados. Execute os comandos neste diretório com as bibliotecas padrão do Python 3.12 e do Node.js 24. O Python também rejeita contagens inviáveis, indicadores inválidos e notas incorretas. O JavaScript conta as configurações separadamente por tamanho do grupo e soma das notas. A saída esperada aparece abaixo.

```sh
python -B check.py
node crosscheck.mjs
```

```text
PV-A 1/5 0 -5/21
PV-B 1/25 -2/49 4/49 2/49
PV-C -2/25 -6/25 6/25 2/25 126410606437752
PV-A PV-B PV-C OK
```

[claims.json](claims.json) · [schema.json](schema.json) · [check.py](check.py) · [crosscheck.mjs](crosscheck.mjs)

Para cada id, o índice indica a fonte e a localização em source e locator, a condição e a unidade em condition e unit, a saída ordenada em expected e o que não foi observado em unknown. O esquema verifica a estrutura e os identificadores. Não coletamos os registros originais nem reestimamos os modelos. Os artigos F e S foram publicados sob CC BY 4.0. As licenças do repositório se aplicam aqui ao nosso texto e código. Não há necessidade de serviços pagos.

A pessoa responsável pela pesquisa definiu a direção. OpenAI Codex `gpt-6.3-astra` (ultra) conferiu as fontes, calculou os exemplos, elaborou os contraexemplos, redigiu as cinco versões e fez a autoverificação. Outra instância do Codex com as mesmas configurações conferiu as tabelas e os cálculos de PV01.1. Anthropic Claude Code `claude-opus-5-6` (high) revisou a análise anterior das fontes e os exemplos. PV01.2 esclarece as divergências nos testes, as exclusões, a direção do viés por omissão de citações e a unidade de percepção. A verificação separada do Codex nesta versão abrange os cinco textos e a ligação com as fontes e o código. Não houve revisão acadêmica ou linguística humana.
