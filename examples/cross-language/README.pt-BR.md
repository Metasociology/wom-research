# Comparação de implementações em várias linguagens

[English](README.md) · [한국어](README.ko.md) · [日本語](README.ja.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md)

A [edição publicada](edition-321f5eb.json) preserva as entradas, os resultados esperados, as contagens de regras e o índice desta comparação. O [registro](registry.json) identifica os temas, os comandos e as implementações de cada lote. Cada novo lote pode usar um conjunto diferente.

## 157 regras em nove linguagens de programação

**Como distinguir duas variáveis cuja correlação é quase perfeita?** Suponha que a correlação entre desigualdade e desconfiança seja 0,9999999999999999 e que a correlação de cada uma delas com a mortalidade seja 0,3. No [caso 734](batch05/cases.jsonl), os dois coeficientes de regressão padronizados valem **0,15** após o arredondamento. Se arredondarmos a primeira correlação para 1 antes do cálculo, deixamos de conseguir estimar os dois coeficientes separadamente.

[O cálculo](batch05/cases.py) resolve duas equações com os valores decimais e arredonda no fim. O exemplo mostra como a precisão afeta uma estimativa. Só as correlações não permitem concluir que a desigualdade afeta a mortalidade por meio da desconfiança.

| Tema | Lotes | Regras | Casos avaliados | Rejeições esperadas |
|---|---|---:|---:|---:|
| [Redes sociais](../../references/social-capital/README.pt-BR.md) | 01–23 | 116 | 26805 | 16119 |
| [Relações sociais e saúde](../../references/health-networks/README.pt-BR.md) | 24–25 | 22 | 9762 | 4545 |
| [Citações e avaliação da pesquisa](../../INDEX.pt-BR.md#topic-3) | 26 | 19 | 10211 | 4804 |

[Índice de regras](index.tsv) · [check.py](check.py) · [Registro da pesquisa](../../RESEARCH.md#pt-br-nine-languages) · [Licenças](../../LICENSING.md#pt-br)

## Como reproduzir a comparação

Na raiz do repositório, use Python 3.12. O primeiro comando gera um lote de novo na memória e o compara byte a byte com os casos publicados. Omita `--batch batch05` para verificar os 26 lotes. O segundo comando executa a implementação em Python com os mesmos casos.

```sh
python -B examples/cross-language/check.py --batch batch05
python -I -B -X utf8 examples/cross-language/kit/harness.py run batch05 Python
```

A comparação original no Windows utilizou as versões indicadas abaixo. O Python inclui o SQLite. O [programa de execução](kit/registry.py) consulta as variáveis de ambiente e o `PATH` antes de procurar nos locais de instalação padrão do Windows.

Python 3.12.10 · JavaScript (Node.js 24.14.0) · R 4.6.2 · Julia 1.13.6 · SQL (SQLite 3.49.1) · Rust 1.97.0 · Java (OpenJDK 21) · C# (.NET Framework 4) · Perl 5.38.2

```sh
python -B examples/cross-language/check.py --run
```

Use os [materiais de pesquisa](../../references) da mesma revisão. Só defina `WOM_INPUT` se eles estiverem em outra cópia, indicando a raiz desse repositório. As [entradas adicionais](regression/inputs.jsonl) não contêm as respostas.

## Como interpretar os resultados

Cada implementação recebe o mesmo texto JSON. O [programa](kit/harness.py) compara as respostas de cada execução com os valores que o arquivo `cases.py` de cada lote calcula separadamente. Em `compare.tsv`, `same` indica coincidência exata ou rejeição esperada. Com `kind`, o número é igual e só muda sua representação como inteiro ou número de ponto flutuante. Para valores esperados de ponto flutuante, `near` permite uma diferença de até `1e-12 × max(1, |valor esperado|)`. Os totais ficam em `summary.json`. `Python+` e `JavaScript+` identificam as versões que validam as entradas.

As nove implementações atenderam aos critérios em **46.778 casos cada uma**, incluindo 25.468 rejeições esperadas. Observamos outros 23 casos em separado (`look:`). Vinte exploram a precisão numérica e três incluem em um nome o caractere U+0000, que o R não consegue armazenar em uma cadeia de caracteres. Os cálculos usam dados fictícios ou números publicados. A concordância não permite concluir que os estudos demonstraram um efeito causal.

Os [testes de limite](regression/boundary.py) verificam se `1/C09.pathway` aceita um determinante igual a −10⁻¹². [R13.adjusted](batch22/cases.py) arredonda a porcentagem para seis casas decimais e, em caso de empate, escolhe o valor maior (−0,1953125 → −0,195312). Nas duas regras a precisão decimal é importante. O SQLite pode ler números com muitas casas decimais de outra forma. R, SQL, Rust e Perl usam aritmética de ponto flutuante para porcentagens cujo valor absoluto ultrapassa nove bilhões.

Uma contagem aceita `1.0` e exclui `true` e `"1"`. Uma média indefinida para um grupo vazio é representada por `null`. A implementação limita `1/C09` a um milhão de pessoas e `R30.losses` a uma lista de 50 elementos. As regras de entrada de cada `cases.py` detalham as demais condições.

<a id="replay"></a>

## Execução e alcance das verificações

```sh
python -B ci/check.py core
python -B ci/check.py core --language Python
```

O primeiro comando regenera todos os lotes e compara os resultados de uma execução de cada implementação registrada. O segundo seleciona apenas o Python. Com `--available`, o programa indica as ferramentas indisponíveis e retorna o código 2 se a execução ficar incompleta. Uma resposta incorreta ou um erro inesperado faz a verificação falhar. Para guardar as tabelas, acrescente `--reports` a `check.py --run`. O comando `freeze` impede a substituição dos casos publicados.

Os [perfis de integração contínua](../../ci/checks.json) exigem as nove linguagens desta edição no Ubuntu, no Windows e no macOS. O Windows usa o compilador do .NET Framework. Os demais sistemas usam o SDK do .NET 8 ou posterior com os respectivos assemblies de referência. Os registros de execução de cada revisão indicam quais testes foram realizados.

Os lotes 22 e 23 não incluem os resultados esperados dos programas originais. Uma [verificação separada](kit/source_checks.py) confere um campo de cada uma de 3 entradas entre as 173 de referência do lote 22. As outras 170 continuam sem comparação direta. No lote 23, comparam-se os resultados completos das 80 entradas após a harmonização dos formatos. A verificação dos 274 casos de `R13.adjusted` parte dos valores decimais e inclui 74 pontos médios exatos e 17 rejeições previstas. O valor arredondado deve coincidir exatamente. Uma exceção interna ou falha de serialização não conta como rejeição prevista.

<a id="design"></a>

## O que a comparação traz para o projeto de wom

No caso 734, a possibilidade de estimar os dois coeficientes separadamente dependia do momento em que arredondávamos os valores. Mesmo usando as mesmas equações, outro pesquisador não conseguiria reproduzir o cálculo se o programa arredondasse a correlação para 1 ao ler os dados.

Como registrar em [wom](https://github.com/Metasociology/wom/blob/main/README.pt-BR.md) a precisão usada na leitura dos dados e a etapa em que os valores foram arredondados? Se uma dessas escolhas mudar, quais estimativas teremos de rever? A linguagem vai tomando forma à medida que cada estudo levanta questões como essas.
