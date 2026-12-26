# Pode haver mais artigos citados e, ao mesmo tempo, maior desigualdade entre eles?

[한국어](README.md) · [English](README.en.md) · [日本語](README.ja.md) · [Español](README.es.md) · [Português do Brasil](README.pt-BR.md)

Sim. Imagine dois grupos de quatro artigos publicados em anos diferentes, observados por períodos de mesma duração. Cada grupo recebeu quatro citações ao todo. No primeiro, os dois artigos citados receberam duas citações cada. No segundo, os três artigos citados receberam uma, uma e duas. **No segundo grupo, a desigualdade é maior entre os artigos citados e menor no conjunto dos quatro artigos.** Nos dois grupos, um artigo com o maior número de citações reúne metade do total.

|Citações recebidas por artigo|Proporção de artigos com ao menos uma citação p|Índice de Gini de todos os artigos G|Índice de Gini dos artigos citados G+|
|---|---:|---:|---:|
|0, 0, 2, 2|1/2|1/2|0|
|0, 1, 1, 2|3/4|3/8|1/6|

Usamos o índice de Gini populacional na escala de 0–1. Somamos as diferenças absolutas entre as contagens de todos os pares ordenados de artigos. Dividimos a soma pelo dobro do produto do número de artigos pelo total de citações. Para contagens não negativas com total positivo, **G = (1 − p) + p × G+**. O primeiro termo corresponde aos pares em que um artigo recebeu zero citações e o outro recebeu pelo menos uma. Se todas as contagens forem zero, deixamos os dois índices indefinidos.

Para calcular G+, contam-se apenas os artigos que receberam pelo menos uma citação. O total de citações permanece o mesmo. Pares de artigos sem citações contribuem com zero. A contribuição dos pares em que ambos foram citados corresponde a p vezes G+, pois p é a razão entre os números de artigos usados nos dois denominadores. A tabela ilustra uma possibilidade. Um valor maior de p, por si só, não determina em que direção varia cada índice.

## O que os estudos anteriores observaram

A versão preliminar pública da referência 4 descreve uma tendência na sociologia e no serviço social. O índice de Gini aumentou entre os artigos citados pelo menos uma vez (G+) e diminuiu no conjunto dos artigos (G) (pp. 10–11, figuras 2–3). Na nota 11 da p. 10, os autores afirmaram que ainda investigavam se essa tendência decorria de mudanças no comportamento dos pesquisadores ou do aumento do número de artigos e do total de citações. Na nota 12 da mesma página, argumentaram que a alta da figura 2 independia do rápido crescimento do número de artigos a partir de 2005, pois o índice de Gini é uma medida relativa.

- Nos dados da referência 1, publicada em 2020, o total de citações em geral cresceu mais rapidamente que o número de artigos (p. 315). Com simulações e reamostragem para igualar os dois totais, os autores atribuíram às variações desses totais a maior parte da queda da desigualdade nas citações observada em quatro áreas da Web of Science em 1996–2014 (pp. 314 e 317–321, notas 11–13). O índice de Gini do conjunto inclui os artigos sem citações.
- As seções 2.1–2.3 da referência 2 distinguem a divulgação de uma pré-publicação da publicação em periódico. Um intervalo curto deixa pouco tempo para receber citações antes da publicação no periódico.
- A versão dos autores da referência 3 (pp. 4–5 e 9) agrupa as referências das publicações de 1980–2012 pelo ano de publicação das obras citadas, de 1650 a 2012.

## Nossa interpretação e seus limites

A referência 1 não aborda diretamente essa versão preliminar. A explicação da queda de G não permite determinar por que G+ aumentou na referência 4. Em nossa avaliação, como as mudanças nos totais podem afetar o índice de Gini, é difícil descartar a influência dessas mudanças apenas com base no caráter relativo da medida apontado na nota 12. Tampouco se pode concluir que G diminua sempre que os dois totais crescem.

Os resultados de busca e as condições de assinatura podem variar mesmo quando os totais coincidem. A ausência de citações não demonstra que ninguém leu um artigo. As citações posteriores não permitem observar os recursos de busca disponíveis quando a obra citada foi publicada.

Compare áreas e períodos de observação equivalentes. Registre separadamente quando as referências foram escolhidas, se o registro bibliográfico podia ser encontrado, se o texto completo estava disponível na internet, se o acesso era gratuito, o que de fato foi lido e o que a base de dados cobria. Identifique os dados desconhecidos. A disponibilidade atual de um arquivo não prova que ele fosse gratuito no passado. Uma diferença entre períodos, por si só, não permite atribuir um efeito causal à internet.

## Referências

1. Lanu Kim, Christopher Adolph, Jevin D. West & Katherine Stovel (2020). [The Influence of Changing Marginals on Measures of Inequality in Scholarly Citations: Evidence of Bias and a Resampling Correction](https://doi.org/10.15195/v7.a13). *Sociological Science* 7, 314–341.
2. Lanu Kim, Jason H. Portenoy, Jevin D. West & Katherine W. Stovel (2020). [Scientific Journals Still Matter in the Era of Academic Search Engines and Preprint Archives](https://doi.org/10.1002/asi.24326). *Journal of the Association for Information Science and Technology* 71(10), 1218–1226.
3. Lutz Bornmann & Rüdiger Mutz (2015). [Growth rates of modern science: A bibliometric analysis based on the number of publications and cited references](https://doi.org/10.1002/asi.23329). *Journal of the Association for Information Science and Technology* 66(11), 2215–2222. [arXiv:1402.4578v3](https://arxiv.org/abs/1402.4578v3).
4. Lanu Kim, Jevin West & Katherine Stovel. [Echo Chambers in Science?](https://jevinwest.org/papers/Kim2017asa.pdf) Versão preliminar pública e inacabada. A capa indica janeiro de 2016, mas a bibliografia inclui uma obra de 2017. A data desta versão é desconhecida.

## Contribuições e verificação

Quem formulou a pesquisa propôs distinguir épocas e condições de acesso às publicações. O OpenAI Codex (modelo gpt-6.3-astra, nível de raciocínio ultra) ficou responsável por conferir as fontes, elaborar o exemplo hipotético, redigir e traduzir as cinco versões. Deduziu a igualdade agrupando os pares de artigos e conferiu o cálculo com todos os 3.900 vetores ordenados de números inteiros de comprimento 1–5, com elementos de 0 a 4 e soma positiva. Na função de integração, o OpenAI Codex, com a mesma configuração, ficou responsável por coordenar o escopo da publicação e as verificações de conjunto.

O mesmo revisor de IA, Anthropic Claude Code 2.1.358 (modelo claude-opus-5-6, nível de raciocínio high), fez as duas revisões independentes. Na versão CN-04, conferiu os cálculos, uma seleção de fontes primárias e a equivalência de sentido nos cinco idiomas. Na CN-04.1, confirmou a resolução dos seis pontos iniciais, reproduziu a tabela e a igualdade com cálculos próprios, voltou a conferir os trechos pertinentes das quatro obras e as traduções e pediu novos ajustes na interpretação e na atribuição das conclusões.

Na versão pública CN-04.2, o Codex esclareceu as duas notas da versão preliminar e as taxas de crescimento e separou os resultados das fontes da nossa interpretação. O Codex verificou as próprias correções, as traduções e a preparação dos arquivos públicos. Essas mudanças finais não passaram por outra revisão independente de IA. A revisão acadêmica e a revisão das traduções por pessoas ainda não foram realizadas. A reestimação com os dados originais e a implementação de programas de pesquisa estão fora do escopo.

[Registro de pesquisa](../../RESEARCH.md#pt-br-09)
