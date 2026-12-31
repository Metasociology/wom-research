# As listas de autores e de referências permitem saber quem leu cada artigo?

[English](README.md) · [한국어](README.ko.md) · [日本語](README.ja.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md)

[Primeira linha de pesquisa · wom-research](../../README.pt-BR.md#topics) › [Tema 3 · Citações e avaliação da pesquisa](../../INDEX.pt-BR.md#topic-3)

Uma **rede de coautoria** mostra quem escreveu artigos em conjunto. Uma **rede de acoplamento bibliográfico** mostra quais artigos citam as mesmas fontes.

Na primeira rede, cada ponto representa uma pessoa. Ligamos duas pessoas quando elas assinam um mesmo artigo. Na segunda, cada ponto representa um artigo. Ligamos dois artigos quando eles têm pelo menos uma referência em comum.

Dois artigos podem citar o mesmo livro sem que os autores de um conheçam o trabalho dos autores do outro. É preciso verificar separadamente quem teve a oportunidade de ler um artigo, quem de fato o leu e quem concordou com o que leu.

O artigo H mantém as referências e os mesmos quatro vizinhos, mas sua centralidade de intermediação cai de 1/2 para 0. Basta que os vizinhos citem uma mesma obra. Seus autores podem nunca ter lido os trabalhos uns dos outros. O que esses vínculos permitem inferir sobre a leitura ou o reconhecimento individual?

**N4.2** · [10](../../RESEARCH.md#pt-br-10) · [CITATION.cff](../../CITATION.cff) · [LICENSING.md](../../LICENSING.md)

## Reprodução e citação

Execute os comandos neste diretório com as bibliotecas padrão do Python 3.12 e do Node.js 24. O primeiro verifica os quatro casos, uma rede desconectada e totais inviáveis. O segundo verifica N4-B e N4-D de forma independente. A saída esperada aparece abaixo. Não coletamos os registros originais, não reestimamos as regressões nem reconstruímos figuras ou equações fornecidas como imagens.

```sh
python -B check.py
node crosscheck.mjs
```

```text
N4-A 3 6/11 9
N4-B 1 3 3 1
N4-T 1 0
N4-D 1606 1561
N4-B N4-D OK
```

[claims.json](claims.json) · [schema.json](schema.json) · [networks.py](networks.py) · [check.py](check.py) · [crosscheck.mjs](crosscheck.mjs)

Localize cada caso pelo id. O índice indica a fonte e sua localização em source e locator, a condição e a unidade em condition e unit, a saída ordenada em expected e o que não foi medido em unknown. O esquema verifica estrutura e identificadores. Execute os programas para conferir números e contraexemplos.

## Por que comparar esses estudos?

Escolhemos B por relacionar uma rede de autores e outra de artigos para as mesmas publicações. Seguimos a referência 9 de B até Z. Este estudo de caso compara os máximos e o controle da reputação em B com as taxas de citação de trabalhos anteriores em Z. Não realizamos uma revisão sistemática.

- **B** · Claudio Biscaro & Carlo Giupponi (2014-06-09). [Co-Authorship and Bibliographic Coupling Network Effects on Citations](https://doi.org/10.1371/journal.pone.0099502). *PLOS ONE* 9(6), e99502. `s2a–b`, `s2c1`, `s2d7`, `s3a–c`.
- **Z** · Amin Mazloumian, Young-Ho Eom, Dirk Helbing, Sergi Lozano & Santo Fortunato (2011-05-04). [How Citation Boosts Promote Scientific Paradigm Shifts and Nobel Prizes](https://doi.org/10.1371/journal.pone.0018975). *PLOS ONE* 6(5), e18975. `s1`, `s2`, `s4`.

B, em Métodos e nas tabelas 1–3, analisa 3343 de 5585 artigos sobre vulnerabilidade, publicados entre 1989 e 2010. Os autores usaram 75 tópicos extraídos de títulos e resumos para a seleção e o ajuste. Excluíram artigos posteriores, de fora da área ou sem referências. Identificamos 270 exclusões temáticas, mas não todas as exclusões por etapa. Os vínculos se acumulam até o fim do ano de publicação. Contam-se as citações nos dois anos civis seguintes. Após a exclusão de três valores atípicos, restaram 3340 artigos para a regressão. Para o período mais recente, o texto indica 1683 e a tabela 3 indica 1684. A correlação de postos da intermediação dos autores com as citações é 0,31 e o coeficiente ajustado do modelo 2 é −51,98. As diferenças de escala e de ajuste impedem a comparação direta das magnitudes.

B atribui a cada artigo o máximo entre os coautores para cada indicador separadamente. Distinguimos a correlação de postos de Spearman da regressão binomial negativa para contagens com sobredispersão. O modelo 3 abrange 2008–2010.

Z, em Resultados e nas figuras 1–4, compara as citações anuais por artigo antes e depois de uma data de referência para um conjunto fixo de trabalhos anteriores, incluindo os de 124 laureados. Citar Z não demonstra que a centralidade máxima entre os coautores se traduza em visibilidade para o artigo.

Nas referências 4–7 da introdução de Z, a obra de Merton de 1968 é a 4 e a de 1988 é a 5. Atribuímos esse vínculo a Z e não o contamos como citação direta de B.

## O que muda nas redes simuladas?

As letras maiúsculas identificam autores e as minúsculas, obras citadas. Uma aresta não direcionada e sem peso liga dois coautores ou dois artigos com pelo menos uma referência em comum na respectiva rede. O grau conta vizinhos. A proximidade divide o número de outros nós pela soma das distâncias. A intermediação soma, para cada par não ordenado dos demais nós, a fração de caminhos mínimos que passam pelo nó. Para normalizá-la, divide-se pelo número de pares. O coeficiente de agrupamento é a proporção de pares de vizinhos ligados entre si.

|Artigo|Autores|Referências I|Referências II|
|---|---|---|---|
|H|A, B|u, v|u, v|
|L|A, C, D|u, x|u, x|
|R|B, E|v, y|v, x|
|S|E, F|v, z|v, x|
|T|F, G|v, w|v, x|

Comparamos I com 0 substituições e II com 3. As regras de intermediação e agrupamento foram definidas para este exemplo.

### N4-A

Na rede de coautoria, os valores de (grau, proximidade, intermediação sem normalização) são (3, 1/2, 8) para A e (2, 6/11, 9) para B. Ninguém reúne os máximos (3, 6/11, 9). Retirar H desconecta a rede e o programa interrompe o cálculo de proximidade.

### N4-B

Nas duas versões da rede de acoplamento bibliográfico, H tem quatro vizinhos e duas referências. A razão entre esses números é 2. R, S e T podem substituir sua segunda referência por x separadamente. A tabela mostra as quatro combinações de intermediação normalizada e agrupamento. Não se observam a leitura nem a concordância com o texto.

|Substituições|Intermediação normalizada|Agrupamento|Configurações|
|---|---|---|---|
|0|1/2|1/2|1|
|1|1/6|2/3|3|
|2|1/18|5/6|3|
|3|0|1|1|

### N4-T

B identificou 309 autores de 33 artigos entre os 1% mais citados no fim de 2012 e marcou outros 199 artigos a partir de dois anos antes do trabalho de destaque. Em um exemplo separado com três artigos, as citações acumuladas no fim de 2010 são H 8, K 1 e U 10. H e K têm um autor em comum. Se apenas K receber mais 11 citações ou se nada mudar, em 2012 o líder será K ou U, respectivamente. O indicador de autor em comum com o líder para H vale 1 ou 0, embora H continue com 8 citações em dois anos. O exemplo ilustra o uso de informação posterior sem reproduzir a seleção do 1% mais citado.

## N4-D · A legenda e a distribuição são compatíveis?

Em B, a legenda da figura 5 informa 1164 artigos e 72,48%, o que implica um denominador de 1606 com o arredondamento usual. A legenda usa tanto o limite de pelo menos 10 citações quanto o de mais de 10. Para 3343 artigos usamos o intervalo de inteiros de 0 a 273, a média 4,95 e o desvio padrão 9,890 com a precisão indicada no primeiro parágrafo de Resultados.

A soma S vai de 16532 a 16564. Se 1606 artigos tiverem mais de 10 citações, serão necessárias pelo menos 17666. Para o limite inclusivo, atribuímos 10 a cada um de 1562 artigos e concentramos o restante nos maiores valores até 273. Transferir uma unidade de um valor menor para outro maior aumenta a soma dos quadrados. Mesmo esse máximo fica aquém do limite inferior indicado para todas as 33 somas. A distribuição simulada alcança 1561 com o desvio padrão amostral. N4.2 refina o limite conservador de 1567 de N4.1. A janela e a população efetivas da figura continuam desconhecidas.

`Σx² ≥ S²/3343 + 3342 × 9.8895²`

|Citações|Artigos|
|---|---|
|0|1782|
|10|1556|
|13|1|
|172|1|
|273|3|

## Fontes e alcance da revisão

A versão publicada de B remete à licença CC BY 4.0. Z indica CC BY sem que tenhamos conseguido confirmar a versão. As licenças do repositório se aplicam aqui apenas ao nosso texto e código. Os exemplos dispensam os dados originais e serviços pagos.

A pessoa responsável pela pesquisa definiu a direção do estudo. OpenAI Codex `gpt-6.3-astra` (ultra) conferiu os artigos, elaborou os contraexemplos, programou os cálculos, escreveu as cinco versões e fez a autoverificação. Outra instância do Codex com o mesmo modelo e nível de raciocínio verificou N4.1 de forma independente e refinou o limite inteiro. Anthropic Claude Code `claude-opus-5-6` (high) revisou a análise anterior das fontes e os cálculos simulados. O texto completo e os programas de N4.2 foram preparados depois. Não houve revisão acadêmica ou linguística humana. A verificação separada do Codex para N4.2 abrange os cinco textos, os exemplos e os links para as fontes.
