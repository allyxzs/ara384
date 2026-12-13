# ARA 384 — Aproximação diofantina e transcendência em Koka

![logo](assets/logo.svg)

**A medida exata do quase**

![demo](assets/demo.gif)

Uma oficina de precisão para números irracionais: o paquímetro é a
fração contínua, a régua de aço são os convergentes, e a pergunta é
sempre a mesma — quão bem uma fração p/q consegue encostar num número
que não é fração? Daí saem o teorema de Hurwitz (phi é o pior
aproximável), o número de Liouville (aproximável demais, logo
transcendente), o teorema de Roth (algébrico nenhum passa muito de
1/q²) e a medida de irracionalidade. Todo o núcleo matemático é
escrito em **Koka**, a linguagem funcional com efeitos algébricos da
Microsoft Research — aqui o efeito `div` marca, no tipo de cada
função, onde a recursão pode não terminar.

![print](assets/print.png)

![gráfico](assets/grafico.svg)

## Perguntas e respostas

| Pergunta | Resposta |
|---|---|
| Convergentes de pi? | 3/1, **22/7**, **333/106**, **355/113**, 103993/33102 |
| Erro de 355/113? | **2.667642e-7** — o 292 em pi = [3; 7, 15, 1, 292, ...] explica o salto |
| Fração contínua de e? | **[2; 1, 2, 1, 1, 4, 1, 1, 6, 1, ...]** (padrão de Euler) |
| Pior número de aproximar? | **phi = [1; 1, 1, 1, ...]**, teto de Hurwitz 1/√5 = **0.447214** |
| E √2? | q²·erro → 1/√8 = **0.353553** (segundo degrau do espectro de Lagrange) |
| Número aproximável demais? | Liouville L = **0.110001000000000000000001...** = Σ 10^(−n!), transcendente |
| Algébrico pode ser muito bem aproximado? | Não: Roth (1955), \|x − p/q\| < 1/q^(2+eps) só finitas vezes |
| Medida de irracionalidade de e? | **mu(e) = 2** exato |
| E a de pi? | Desconhecida; cota mu(pi) ≤ **7.103205** (Zeilberger–Zudilin) |
| Período de √61? | [7; (1, 4, 3, 1, 2, 2, 1, 3, 4, 1, 14)], período **11** |
| Convergentes de √2 e Pell? | 17/12: 289−288=**1**; 41/29: 1681−1682=**−1** |

## Como rodar

Requer o Koka 3.2.9 (release oficial em
<https://github.com/koka-lang/koka/releases>) e um compilador C
(gcc/clang), que o Koka usa como backend. O lançador procura, nesta
ordem: `$KOKA_BIN`, `~/koka-ara384/bin/koka` e `koka` no PATH;
compila `src/ara384.kk` uma vez para `build/ara384-bin` (com TMPDIR
próprio em `build/tmp`) e executa o binário nas chamadas seguintes.

```sh
chmod +x bin/ara384
./bin/ara384 --version
./bin/ara384 demo
./bin/ara384 fracoes pi 5
make test
make serve   # http://127.0.0.1:3840
```

Saída real de `./bin/ara384 fracoes pi 5`:

```text
Fração contínua de pi = 3.141592653590
pi = [3; 7, 15, 1, 292, ...]
Convergentes (melhores aproximações racionais):
  p0/q0 = 3/1 = 3.000000000  erro 1.415927e-1  q^2*erro 0.141593
  p1/q1 = 22/7 = 3.142857143  erro 1.264489e-3  q^2*erro 0.061960
  p2/q2 = 333/106 = 3.141509434  erro 8.321963e-5  q^2*erro 0.935056
  p3/q3 = 355/113 = 3.141592920  erro 2.667642e-7  q^2*erro 0.003406
  p4/q4 = 103993/33102 = 3.141592653  erro 5.778906e-10  q^2*erro 0.633219
Teorema de Legendre: se |x - p/q| < 1/(2q^2), p/q é convergente.
```

Saída real de `./bin/ara384 hurwitz`:

```text
Teorema de Hurwitz (1891): todo irracional x tem infinitos p/q com
  |x - p/q| < 1/(raiz5 * q^2),  1/raiz5 = 0.447214
A constante raiz5 = 2.236068 é ótima: phi = 1.618034 é o pior aproximável.
  phi:  q^2*erro em 89/55    = 0.447184  (tende a 1/raiz5)
  raiz2: q^2*erro em 1393/985 = 0.353553  (tende a 1/raiz8 = 0.353553)
Espectro de Lagrange: raiz5 = 2.236068, raiz8 = 2.828427, raiz221/5 = 2.973214, ... e todo valor >= 3.
phi = [1; 1, 1, 1, ...]: quocientes parciais mínimos, aproximação mais lenta.
Mal aproximáveis (badly approximable) = quocientes parciais limitados.
```

## Comandos

| Comando | O que faz |
|---|---|
| `--version` | `ARA 384 1.0.0` |
| `demo` | demonstração determinística completa (76 linhas) |
| `fracoes [nome] [n]` | fração contínua e convergentes de pi, e, phi, raiz2 ou raiz3 |
| `hurwitz` | teorema de Hurwitz, phi pior aproximável, espectro de Lagrange |
| `liouville` | número de Liouville, dígitos exatos e transcendência |
| `roth` | teorema de Roth (enunciado) e escala histórica Liouville→Roth |
| `medida` | medida de irracionalidade: e, algébricos, cota de pi, Liouville |
| `periodicas` | períodos de √D (algoritmo inteiro) e equação de Pell |
| `grafico` | SVG de q²·erro dos convergentes, gerado pelo núcleo (stdout) |
| `pagina` | página HTML da oficina (stdout) |
| `api <rota> [n]` | JSON: `resumo`, `fracoes`, `hurwitz`, `liouville`, `medida` |
| `testes` | testes internos do núcleo em Koka |
| `ajuda` | lista de comandos |

## Web e API

`make serve` sobe um despachante Python mínimo (`src/web.py`,
documentado no próprio arquivo) que escuta **só em 127.0.0.1:3840** e
repassa cada rota ao executável Koka — nenhuma conta é feita em
Python, porque a biblioteca padrão mínima do Koka não traz servidor
HTTP.

| Rota | Resposta |
|---|---|
| `GET /` | página HTML gerada pelo núcleo (`pagina`) |
| `GET /api/resumo` | JSON com agente, linguagem, porta e âncoras |
| `GET /api/fracoes?n=5` | termos de pi e último convergente (n de 1 a 12) |
| `GET /api/hurwitz` | constante 0.447214 e q²·erro de phi e √2 |
| `GET /api/liouville` | dígitos de L e transcendência |
| `GET /api/medida` | mu(e), mu algébrico, cota de mu(pi) |
| n fora de 1–12 | `400` |
| rota desconhecida | `404` |
| POST/PUT/DELETE | `405` |

Exemplo real de `GET /api/resumo`:

```json
{"agente":"ARA 384","versao":"1.0.0","linguagem":"Koka","tema":"aproximacao diofantina e transcendencia","porta":3840,"pi_355_113_erro":2.667642e-7,"hurwitz":0.447214}
```

## Testes

```sh
make test
```

Roda 63 verificações internas em Koka (`./bin/ara384 testes`:
convergentes 22/7, 333/106, 355/113, padrão de e, phi só uns,
Hurwitz, períodos de √2/√7/√61, dígitos de Liouville, Pell,
formatação) e a integração em shell (`tests/testes.sh`), que inclui
comparar byte a byte o `assets/grafico.svg` versionado com o gerado
pelo núcleo. O CI (`.github/workflows/ci.yml`, ubuntu-24.04) baixa o
tarball oficial do Koka 3.2.9, roda os testes e confere o gráfico
com `git diff --exit-code`.

## Estrutura

```text
src/ara384.kk     núcleo matemático completo em Koka
src/web.py        despachante HTTP mínimo (só 127.0.0.1:3840)
bin/ara384        lançador: compila uma vez p/ build/ e executa
tests/testes.sh   integração + gráfico byte a byte
tools/make_gifs.py gera assets/demo.gif e assets/print.png (820x460)
assets/           logo.svg, grafico.svg, demo.gif, print.png
```

## Ressalvas honestas

- As frações contínuas de pi/e/phi são calculadas em float64: os
  primeiros ~12 quocientes parciais são exatos (conferidos contra
  âncoras conhecidas), mas termos muito além disso sofreriam com o
  erro de arredondamento. Os períodos de √D, ao contrário, usam o
  algoritmo inteiro exato.
- Roth e Hurwitz são **enunciados e ilustrados** numericamente, não
  provados — a prova de Roth é um dos resultados profundos do século
  XX, e o teorema é inefetivo (não localiza as exceções).
- mu(pi) ≤ 7.103205 é uma cota superior publicada, não o valor: a
  medida exata de pi é problema aberto.
- Os dígitos de Liouville são gerados pela definição (1 nas casas
  1!, 2!, 6, 24, 120...), não lidos de uma constante float — em
  float64, L só carrega ~15 casas.
- A primeira chamada compila o núcleo (e a kklib) e pode levar
  minutos numa máquina carregada; as seguintes executam o binário
  em `build/` direto. `make clean` apaga `build/`.

## Licença

MIT © 2026 allyxzs. Veja [LICENSE](LICENSE).
