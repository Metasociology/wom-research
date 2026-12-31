# Pode haver mais artigos citados e, ao mesmo tempo, maior desigualdade entre eles?

[English](README.md) · [한국어](README.ko.md) · [日本語](README.ja.md) · [Español](README.es.md) · [Português do Brasil](README.pt-BR.md)

[Primeira linha de pesquisa · wom-research](../../README.pt-BR.md#topics) › [Tema 3 · Citações e avaliação da pesquisa](../../INDEX.pt-BR.md#topic-3)

Sim. Imagine dois grupos de quatro artigos publicados em anos diferentes, observados por períodos de mesma duração. Cada grupo recebeu quatro citações ao todo. No primeiro, os dois artigos citados receberam duas citações cada. No segundo, os três artigos citados receberam uma, uma e duas. **No segundo grupo, a desigualdade é maior entre os artigos citados e menor no conjunto dos quatro artigos.** Nos dois grupos, um artigo com o maior número de citações reúne metade do total.

|Citações recebidas por artigo|Proporção de artigos com ao menos uma citação p|Índice de Gini de todos os artigos G|Índice de Gini dos artigos citados G+|
|---|---:|---:|---:|
|0, 0, 2, 2|1/2|1/2|0|
|0, 1, 1, 2|3/4|3/8|1/6|

Usamos o índice de Gini populacional na escala de 0–1. Somamos as diferenças absolutas entre as contagens de todos os pares ordenados de artigos. Dividimos a soma pelo dobro do produto do número de artigos pelo total de citações. Para contagens não negativas com total positivo, **G = (1 − p) + p × G+**. O primeiro termo corresponde aos pares em que um dos valores é zero e o outro é positivo. Se todas as contagens forem zero, deixamos os dois índices indefinidos. Para contagens inteiras, pelo menos uma citação equivale a um valor positivo. Ao generalizar para números reais não negativos, mantemos os valores x > 0. Uma contagem desconhecida não entra como zero.

Para calcular G+, são considerados apenas os artigos com valor positivo (x > 0). A proporção desses artigos no conjunto é p. Excluir os zeros não altera a soma. Pares de zeros não contribuem para G. A contribuição dos pares de valores positivos para G é p × G+. A tabela ilustra uma possibilidade. Um valor maior de p, por si só, não determina em que direção varia cada índice.

## O que os estudos anteriores observaram

A análise principal da referência 4 toma como base o ano de publicação do artigo que cita. Em cada ano de 1998–2014, contaram-se as citações feitas por artigos de sociologia e serviço social a artigos em inglês da mesma área publicados nos dez anos anteriores (de t−10 a t−1). Os dados terminam em meados de 2014 e houve mudanças na cobertura dos periódicos (p. 6, nota 4, pp. 7–8). Um artigo podia fazer parte de vários conjuntos anuais. Uma verificação separada acompanhou por dois anos as citações de qualquer área a artigos de sociologia publicados em 1998–2011.

A versão preliminar pública da referência 4 descreve uma tendência na sociologia e no serviço social. O índice de Gini aumentou entre os artigos citados pelo menos uma vez (G+) e diminuiu no conjunto dos artigos (G) (pp. 10–11, figuras 2–3). Na nota 11 da p. 10, os autores afirmaram que ainda investigavam se essa tendência decorria de mudanças no comportamento dos pesquisadores ou do aumento do número de artigos e do total de citações. Na nota 12 da mesma página, argumentaram que a alta da figura 2 independia do rápido crescimento do número de artigos a partir de 2005, pois o índice de Gini é uma medida relativa.

G e G+ distinguem aqui os conjuntos de artigos considerados. O programa e as opções de correção usados na versão preliminar são desconhecidos. Os autores também atribuíram parte da diferença ao aumento do número de artigos citados uma ou duas vezes (pp. 11–12, figura 4).

A referência 1 agrupa os artigos citados pelo ano de publicação. Contaram-se as citações recebidas ao longo de dois anos dentro da mesma área por artigos de pesquisa publicados em periódicos em inglês em 1996–2014. As quatro áreas foram saúde, ciências sociais, matemática e ciência da computação, e humanidades. Excluíram-se textos que não eram artigos de pesquisa e um artigo de 2004 com número excepcional de citações em matemática e ciência da computação (p. 317).

Nos dados da referência 1, publicada em 2020, o total de citações em geral cresceu mais rapidamente que o número de artigos (p. 315). Com simulações e reamostragem para igualar os dois totais, os autores atribuíram às variações desses totais a maior parte da queda da desigualdade nas citações observada em quatro áreas da Web of Science em 1996–2014 (pp. 314 e 317–321, notas 11–13). O índice de Gini do conjunto inclui os artigos sem citações.

O painel inferior da figura 3 mostra os índices de Gini calculados com os dados observados (Obs) e os obtidos após reamostragem para igualar os totais de artigos e de citações de cada área aos de 1996 (Adj). As duas curvas foram suavizadas. Na saúde, os autores avaliaram que a queda de G parecia real mesmo após o ajuste, com pouca mudança depois de 2005. Nas humanidades, as estimativas ajustadas de 1997–2002 foram omitidas por insuficiência de citações (pp. 323–324 e p. 337, nota 12).

- As seções 2.1–2.3 da referência 2 distinguem a divulgação de uma pré-publicação da publicação em periódico. Um intervalo curto deixa pouco tempo para receber citações antes da publicação no periódico.
- A versão dos autores da referência 3 (pp. 4–5 e 9) agrupa as referências das publicações de 1980–2012 pelo ano de publicação das obras citadas, de 1650 a 2012.

## Nossa interpretação e seus limites

Os estudos usam anos de referência e populações diferentes. Suas tendências não podem ser unidas em uma única série temporal. A referência 1 não aborda diretamente essa versão preliminar. A explicação da queda de G não permite determinar por que G+ aumentou na referência 4. Em nossa avaliação, como as mudanças nos totais podem afetar o índice de Gini, é difícil descartar a influência dessas mudanças apenas com base no caráter relativo da medida apontado na nota 12 da p. 10 da versão preliminar da referência 4. Tampouco se pode concluir que G diminua sempre que os dois totais crescem.

Os resultados de busca e as condições de assinatura podem variar mesmo quando os totais coincidem. A ausência de citações não demonstra que ninguém leu um artigo. As citações posteriores não permitem observar os recursos de busca disponíveis quando a obra citada foi publicada.

Compare áreas e períodos de observação equivalentes. Registre separadamente quando as referências foram escolhidas, se o registro bibliográfico podia ser encontrado, se o texto completo estava disponível na internet, se o acesso era gratuito, o que de fato foi lido e o que a base de dados cobria. Identifique os dados desconhecidos. A disponibilidade atual de um arquivo não prova que ele fosse gratuito no passado. Uma diferença entre períodos, por si só, não permite atribuir um efeito causal à internet.

## Referências

1. Lanu Kim, Christopher Adolph, Jevin D. West & Katherine Stovel (2020). [The Influence of Changing Marginals on Measures of Inequality in Scholarly Citations: Evidence of Bias and a Resampling Correction](https://doi.org/10.15195/v7.a13). *Sociological Science* 7, 314–341.
2. Lanu Kim, Jason H. Portenoy, Jevin D. West & Katherine W. Stovel (2020). [Scientific Journals Still Matter in the Era of Academic Search Engines and Preprint Archives](https://doi.org/10.1002/asi.24326). *Journal of the Association for Information Science and Technology* 71(10), 1218–1226.
3. Lutz Bornmann & Rüdiger Mutz (2015). [Growth rates of modern science: A bibliometric analysis based on the number of publications and cited references](https://doi.org/10.1002/asi.23329). *Journal of the Association for Information Science and Technology* 66(11), 2215–2222. [arXiv:1402.4578v3](https://arxiv.org/abs/1402.4578v3).
4. Lanu Kim, Jevin West & Katherine Stovel. [Echo Chambers in Science?](https://jevinwest.org/papers/Kim2017asa.pdf) Versão preliminar pública e inacabada. A capa indica janeiro de 2016, mas a bibliografia inclui uma obra de 2017. A data desta versão é desconhecida.

Os dois estudos usaram a Web of Science da Clarivate (referência 4, pp. 5–8, e referência 1, p. 317). As versões exatas dos dados são desconhecidas. Os exemplos são fictícios.

## Contribuições e verificação

Quem propôs a pesquisa sugeriu distinguir as épocas e as condições de acesso. O OpenAI Codex (gpt-6.3-astra, ultra) conferiu as fontes, criou o exemplo, redigiu e traduziu o texto e verificou os cálculos. Outra instância do Codex com as mesmas configurações e o Anthropic Claude Code 2.1.358 (claude-opus-5-6, high) revisaram o texto preliminar atualizado. Veja as [fontes e o alcance da revisão da CN-04.3](../../RESEARCH.md#pt-br-09).
