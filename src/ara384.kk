// ARA 384 — Aproximação diofantina e transcendência em Koka.
// Oficina de precisão: frações contínuas, convergentes, Hurwitz,
// Liouville, Roth (enunciado) e medida de irracionalidade.
// Todo o núcleo matemático vive neste arquivo; src/web.py só despacha HTTP.

import std/os/env
import std/num/float64
import std/text/parse

// ---------- formatação determinística ----------
fun pot10(n : int) : div float64
  if n <= 0 then 1.0 else 10.0 * pot10(n - 1)

fun zeros(n : int) : div string
  if n <= 0 then "" else "0" ++ zeros(n - 1)

fun fmt(x : float64, dec : int) : div string
  val escala = pot10(dec)
  val r = floor(abs(x) * escala + 0.5)
  val inteiro = floor(r / escala)
  val fracao = (r - inteiro * escala).int
  val fs = show(fracao)
  val sinal = if x < 0.0 && r > 0.0 then "-" else ""
  sinal ++ show(inteiro.int) ++ "." ++ zeros(dec - fs.count) ++ fs

fun fmt6(x : float64) : div string { fmt(x, 6) }

// notação científica curta: 2.667642e-7
fun fmtsci(x : float64) : div string
  if x == 0.0 then "0"
  else
    val e = floor(log10(abs(x))).int
    val m = x / pow(10.0, e.float64)
    fmt(m, 6) ++ "e" ++ show(e)

// ---------- constantes ----------
fun phi() : div float64 { (1.0 + sqrt(5.0)) / 2.0 }
fun euler() : div float64 { exp(1.0) }

fun valor(nome : string) : div float64
  if nome == "e" then euler()
  else if nome == "phi" then phi()
  else if nome == "raiz2" then sqrt(2.0)
  else if nome == "raiz3" then sqrt(3.0)
  else if nome == "raiz5" then sqrt(5.0)
  else pi

fun rotulo(nome : string) : div string
  if nome == "e" then "e"
  else if nome == "phi" then "phi = (1+raiz5)/2"
  else if nome == "raiz2" then "raiz2"
  else if nome == "raiz3" then "raiz3"
  else if nome == "raiz5" then "raiz5"
  else "pi"

// ---------- frações contínuas ----------
fun cf(x : float64, n : int) : div list<int>
  if n <= 0 then Nil
  else
    val a = floor(x)
    val resto = x - a
    if resto < 1.0e-12 then Cons(a.int, Nil)
    else Cons(a.int, cf(1.0 / resto, n - 1))

fun juntar(xs : list<int>, sep : string) : div string
  match xs
    Nil -> ""
    Cons(h, Nil) -> show(h)
    Cons(h, t) -> show(h) ++ sep ++ juntar(t, sep)

fun cf-texto(xs : list<int>) : div string
  match xs
    Nil -> "[]"
    Cons(h, t) -> "[" ++ show(h) ++ "; " ++ juntar(t, ", ") ++ ", ...]"

// convergentes p/q a partir dos quocientes parciais
fun conv-de(xs : list<int>, pm2 : int, pm1 : int, qm2 : int, qm1 : int) : div list<(int, int)>
  match xs
    Nil -> Nil
    Cons(a, t) ->
      val p = a * pm1 + pm2
      val q = a * qm1 + qm2
      Cons((p, q), conv-de(t, pm1, p, qm1, q))

fun convergentes(x : float64, n : int) : div list<(int, int)>
  conv-de(cf(x, n), 0, 1, 1, 0)

fun erro-q2(x : float64, p : int, q : int) : div float64
  val qf = q.float64
  qf * qf * abs(x - p.float64 / qf)

fun ultimo-par(xs : list<(int, int)>, padrao : (int, int)) : div (int, int)
  match xs
    Nil -> padrao
    Cons(h, Nil) -> h
    Cons(_, t) -> ultimo-par(t, padrao)

fun pegar(xs : list<(int, int)>, i : int) : div (int, int)
  match xs
    Nil -> (0, 1)
    Cons(h, t) -> if i <= 0 then h else pegar(t, i - 1)

fun pegar-int(xs : list<int>, i : int) : div int
  match xs
    Nil -> 0
    Cons(h, t) -> if i <= 0 then h else pegar-int(t, i - 1)

// ---------- período de raiz(D) (algoritmo inteiro exato) ----------
fun isqrt(n : int) : div int
  // busca simples; D pequeno neste agente
  fun vai(k : int) : div int
    if (k + 1) * (k + 1) <= n then vai(k + 1) else k
  vai(0)

fun periodo-de(d : int, m : int, den : int, a : int, a0 : int) : div list<int>
  val m2 = den * a - m
  val den2 = (d - m2 * m2) / den
  val a2 = (a0 + m2) / den2
  if a2 == 2 * a0 then Cons(a2, Nil)
  else Cons(a2, periodo-de(d, m2, den2, a2, a0))

fun periodo-raiz(d : int) : div (int, list<int>)
  val a0 = isqrt(d)
  if a0 * a0 == d then (a0, Nil)
  else (a0, periodo-de(d, 0, 1, a0, a0))

// ---------- Liouville ----------
fun fatorial(n : int) : div int
  if n <= 1 then 1 else n * fatorial(n - 1)

// dígitos decimais de soma 10^(-n!) até a casa limite
fun digitos-liouville(casa : int, limite : int) : div string
  if casa > limite then ""
  else
    val d = if casa == 1 || casa == 2 || casa == 6 || casa == 24 || casa == 120
            then "1" else "0"
    d ++ digitos-liouville(casa + 1, limite)

fun liouville-aprox() : div float64
  0.1 + 0.01 + 1.0e-6 + 1.0e-24

// ---------- comandos ----------
fun cmd-fracoes(nome : string, n : int) : div string
  val x = valor(nome)
  val termos = cf(x, n)
  val convs = convergentes(x, n)
  fun linhas(cs : list<(int, int)>, i : int) : div string
    match cs
      Nil -> ""
      Cons((p, q), t) ->
        "  p" ++ show(i) ++ "/q" ++ show(i) ++ " = " ++ show(p) ++ "/" ++ show(q)
        ++ " = " ++ fmt(p.float64 / q.float64, 9)
        ++ "  erro " ++ fmtsci(abs(x - p.float64 / q.float64))
        ++ "  q^2*erro " ++ fmt6(erro-q2(x, p, q)) ++ "\n"
        ++ linhas(t, i + 1)
  "Fração contínua de " ++ rotulo(nome) ++ " = " ++ fmt(x, 12) ++ "\n"
  ++ rotulo(nome) ++ " = " ++ cf-texto(termos) ++ "\n"
  ++ "Convergentes (melhores aproximações racionais):\n"
  ++ linhas(convs, 0)
  ++ "Teorema de Legendre: se |x - p/q| < 1/(2q^2), p/q é convergente.\n"

fun cmd-hurwitz() : div string
  val c-phi = erro-q2(phi(), 89, 55)
  val c-r2 = erro-q2(sqrt(2.0), 1393, 985)
  "Teorema de Hurwitz (1891): todo irracional x tem infinitos p/q com\n"
  ++ "  |x - p/q| < 1/(raiz5 * q^2),  1/raiz5 = " ++ fmt6(1.0 / sqrt(5.0)) ++ "\n"
  ++ "A constante raiz5 = " ++ fmt6(sqrt(5.0)) ++ " é ótima: phi = " ++ fmt6(phi())
  ++ " é o pior aproximável.\n"
  ++ "  phi:  q^2*erro em 89/55    = " ++ fmt6(c-phi) ++ "  (tende a 1/raiz5)\n"
  ++ "  raiz2: q^2*erro em 1393/985 = " ++ fmt6(c-r2) ++ "  (tende a 1/raiz8 = "
  ++ fmt6(1.0 / sqrt(8.0)) ++ ")\n"
  ++ "Espectro de Lagrange: raiz5 = " ++ fmt6(sqrt(5.0)) ++ ", raiz8 = "
  ++ fmt6(sqrt(8.0)) ++ ", raiz221/5 = " ++ fmt6(sqrt(221.0) / 5.0)
  ++ ", ... e todo valor >= 3.\n"
  ++ "phi = [1; 1, 1, 1, ...]: quocientes parciais mínimos, aproximação mais lenta.\n"
  ++ "Mal aproximáveis (badly approximable) = quocientes parciais limitados.\n"

fun cmd-liouville() : div string
  fun linha(k : int) : div string
    val fk = fatorial(k)
    val prox = fatorial(k + 1)
    "  k=" ++ show(k) ++ ": q = 10^" ++ show(fk)
    ++ ", erro < 2*10^-" ++ show(prox)
    ++ ", expoente > " ++ show(prox) ++ "/" ++ show(fk)
    ++ " = " ++ show(k + 1) ++ "\n"
  "Número de Liouville (1844): L = soma 10^(-n!) para n = 1, 2, 3, ...\n"
  ++ "  L = 0." ++ digitos-liouville(1, 30) ++ "...\n"
  ++ "Truncar em k! casas dá p/q com q = 10^(k!) e erro da ordem de 10^(-(k+1)!):\n"
  ++ linha(1) ++ linha(2) ++ linha(3) ++ linha(4)
  ++ "Logo |L - p/q| < 1/q^m para todo m: L não é algébrico (transcendente).\n"
  ++ "Teorema de Liouville: algébrico de grau d admite |x - p/q| > c/q^d.\n"
  ++ "Aproximação em float64: L = " ++ fmt(liouville-aprox(), 12)
  ++ " (os dígitos exatos estão acima).\n"

fun cmd-roth() : div string
  "Teorema de Roth (1955, medalha Fields): se x é algébrico irracional\n"
  ++ "e eps > 0, a desigualdade |x - p/q| < 1/q^(2+eps) tem só finitas soluções.\n"
  ++ "Ou seja: nenhum algébrico é aproximável muito melhor que 1/q^2.\n"
  ++ "Escala histórica do expoente permitido:\n"
  ++ "  Liouville 1844: grau d      -> expoente d\n"
  ++ "  Thue 1909:      d/2 + 1\n"
  ++ "  Siegel 1921:    2*raiz(d)\n"
  ++ "  Dyson/Gelfond 1947: raiz(2d)\n"
  ++ "  Roth 1955:      2 + eps (ótimo, pelo teorema de Dirichlet)\n"
  ++ "Dirichlet: todo irracional tem infinitos p/q com |x - p/q| < 1/q^2.\n"
  ++ "Exemplo: raiz2 (grau 2) tem q^2*erro -> " ++ fmt6(1.0 / sqrt(8.0))
  ++ ", nunca da ordem de 1/q^3.\n"
  ++ "Ressalva: Roth é inefetivo — não diz onde as finitas exceções acabam.\n"

fun cmd-medida() : div string
  "Medida de irracionalidade mu(x): supremo dos mu com |x - p/q| < 1/q^mu\n"
  ++ "para infinitos p/q. Racional: mu = 1. Irracional: mu >= 2 (Dirichlet).\n"
  ++ "  mu(phi) = 2 (algébrico, Roth); pior constante de Hurwitz\n"
  ++ "  mu(raiz2) = 2 (algébrico, Roth)\n"
  ++ "  mu(e) = 2 exato (quocientes [2;1,2,1,1,4,1,1,6,...] crescem devagar)\n"
  ++ "  mu(pi) <= 7.103205 (cota de Zeilberger-Zudilin); valor exato desconhecido\n"
  ++ "  mu(L) = infinito para o número de Liouville (transcendente)\n"
  ++ "355/113 aproxima pi com erro " ++ fmtsci(abs(pi - 355.0 / 113.0))
  ++ ": expoente log(1/erro)/log(q) = "
  ++ fmt(log10(1.0 / abs(pi - 355.0 / 113.0)) / log10(113.0), 4)
  ++ " nessa fração isolada (o 292 em pi = [3;7,15,1,292,...] explica o salto).\n"
  ++ "Transcendência: e (Hermite 1873) e pi (Lindemann 1882) não são algébricos;\n"
  ++ "a medida finita de pi é compatível com Roth não se aplicar a ele.\n"

fun cmd-periodicas() : div string
  fun linha(d : int) : div string
    val (a0, per) = periodo-raiz(d)
    if per.length == 0 then "  raiz" ++ show(d) ++ " = " ++ show(a0) ++ " (racional)\n"
    else "  raiz" ++ show(d) ++ " = [" ++ show(a0) ++ "; (" ++ juntar(per, ", ")
         ++ ")] período " ++ show(per.length) ++ "\n"
  "Teorema de Lagrange: fração contínua periódica <=> quadrático irracional.\n"
  ++ linha(2) ++ linha(3) ++ linha(5) ++ linha(7) ++ linha(13) ++ linha(61)
  ++ "Período limitado => mal aproximável; convergentes de raiz2 dão Pell:\n"
  ++ "  3/2: 3^2-2*2^2=1   7/5: 49-50=-1   17/12: 289-288=1   41/29: 1681-1682=-1\n"

// ---------- gráfico SVG (gerado pelo núcleo) ----------
fun barra(x : float64, y : int, rot : string, cor : string) : div string
  val w = x * 560.0
  "<rect x=\"150\" y=\"" ++ show(y) ++ "\" width=\"" ++ fmt(w, 1)
  ++ "\" height=\"16\" fill=\"" ++ cor ++ "\"/>"
  ++ "<text x=\"146\" y=\"" ++ show(y + 13) ++ "\" text-anchor=\"end\" font-size=\"12\">"
  ++ rot ++ "</text>"
  ++ "<text x=\"" ++ fmt(156.0 + w, 1) ++ "\" y=\"" ++ show(y + 13)
  ++ "\" font-size=\"12\">" ++ fmt6(x) ++ "</text>\n"

fun cmd-grafico() : div string
  val cab = "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"820\" height=\"460\" viewBox=\"0 0 820 460\">\n"
    ++ "<rect width=\"820\" height=\"460\" fill=\"#f4f1e8\"/>\n"
    ++ "<text x=\"24\" y=\"36\" font-size=\"20\" font-family=\"monospace\" fill=\"#2b2b26\">ARA 384 — q^2|x - p/q| dos convergentes</text>\n"
    ++ "<text x=\"24\" y=\"58\" font-size=\"13\" font-family=\"monospace\" fill=\"#55534a\">menor = melhor aproximação; linha tracejada = teto de Hurwitz 1/raiz5</text>\n"
  val linha-h = "<line x1=\"" ++ fmt(150.0 + 560.0 / sqrt(5.0), 1)
    ++ "\" y1=\"76\" x2=\"" ++ fmt(150.0 + 560.0 / sqrt(5.0), 1)
    ++ "\" y2=\"410\" stroke=\"#a33b2e\" stroke-dasharray=\"5 4\"/>\n"
  cab ++ linha-h
  ++ barra(erro-q2(pi, 22, 7), 84, "pi 22/7", "#3d5a73")
  ++ barra(erro-q2(pi, 333, 106), 112, "pi 333/106", "#3d5a73")
  ++ barra(erro-q2(pi, 355, 113), 140, "pi 355/113", "#3d5a73")
  ++ barra(erro-q2(phi(), 34, 21), 180, "phi 34/21", "#a33b2e")
  ++ barra(erro-q2(phi(), 89, 55), 208, "phi 89/55", "#a33b2e")
  ++ barra(erro-q2(sqrt(2.0), 99, 70), 248, "raiz2 99/70", "#4c6b4f")
  ++ barra(erro-q2(sqrt(2.0), 1393, 985), 276, "raiz2 1393/985", "#4c6b4f")
  ++ barra(erro-q2(euler(), 193, 71), 316, "e 193/71", "#8a6d2f")
  ++ barra(erro-q2(euler(), 1264, 465), 344, "e 1264/465", "#8a6d2f")
  ++ "<text x=\"24\" y=\"436\" font-size=\"12\" font-family=\"monospace\" fill=\"#55534a\">phi encosta no teto de Hurwitz: é o pior aproximável. 355/113 quase some.</text>\n"
  ++ "</svg>\n"

// ---------- página HTML ----------
fun cmd-pagina() : div string
  "<!DOCTYPE html>\n<html lang=\"pt-BR\"><head><meta charset=\"utf-8\">"
  ++ "<title>ARA 384 — Aproximação diofantina</title><style>"
  ++ "body{font-family:Georgia,serif;background:#ece7da;color:#2b2b26;margin:0}"
  ++ "main{max-width:820px;margin:0 auto;padding:28px 20px 40px;"
  ++ "background:#f7f4ec;border-left:1px solid #c9c2ae;border-right:1px solid #c9c2ae}"
  ++ "h1{font-size:26px;margin:0 0 4px}.slogan{font-style:italic;color:#6b675a}"
  ++ ".regua{height:22px;border:1px solid #9a947f;background:#d8d2bf;margin:16px 0;"
  ++ "background-image:repeating-linear-gradient(90deg,#8a8570 0 1px,transparent 1px 10px)}"
  ++ "table{border-collapse:collapse;width:100%}td,th{border:1px solid #c9c2ae;padding:6px 10px;text-align:left}"
  ++ "code,pre{font-family:ui-monospace,monospace}pre{background:#efeadd;padding:12px;overflow:auto}"
  ++ "</style></head><body><main>"
  ++ "<h1>ARA 384 — Aproximação diofantina e transcendência</h1>"
  ++ "<p class=\"slogan\">A medida exata do quase — núcleo em Koka, porta 3840.</p>"
  ++ "<div class=\"regua\"></div>"
  ++ "<table><tr><th>Pergunta</th><th>Resposta</th></tr>"
  ++ "<tr><td>Melhor fração para pi com q &lt;= 113?</td><td>355/113, erro "
  ++ fmtsci(abs(pi - 355.0 / 113.0)) ++ "</td></tr>"
  ++ "<tr><td>Pior aproximável?</td><td>phi, teto de Hurwitz 1/raiz5 = "
  ++ fmt6(1.0 / sqrt(5.0)) ++ "</td></tr>"
  ++ "<tr><td>Transcendente por aproximação?</td><td>Liouville L = 0."
  ++ digitos-liouville(1, 24) ++ "...</td></tr>"
  ++ "<tr><td>Algébrico pode ser bem aproximado?</td><td>Não além de 1/q^(2+eps): Roth (1955)</td></tr>"
  ++ "</table>"
  ++ "<h2>Convergentes de pi</h2><pre>" ++ cmd-fracoes("pi", 5) ++ "</pre>"
  ++ "<p>API: <code>/api/resumo</code>, <code>/api/fracoes?n=8</code>, "
  ++ "<code>/api/hurwitz</code>, <code>/api/liouville</code>, <code>/api/medida</code></p>"
  ++ "</main></body></html>\n"

// ---------- API JSON ----------
fun cmd-api(rota : string, n : int) : div string
  if rota == "fracoes" then
    val convs = convergentes(pi, n)
    val (p, q) = ultimo-par(convs, (3, 1))
    "{\"rota\":\"fracoes\",\"numero\":\"pi\",\"termos\":[" ++ juntar(cf(pi, n), ",")
    ++ "],\"ultimo_convergente\":\"" ++ show(p) ++ "/" ++ show(q)
    ++ "\",\"erro\":" ++ fmtsci(abs(pi - p.float64 / q.float64))
    ++ ",\"q2_erro\":" ++ fmt6(erro-q2(pi, p, q)) ++ "}"
  else if rota == "hurwitz" then
    "{\"rota\":\"hurwitz\",\"constante\":" ++ fmt6(1.0 / sqrt(5.0))
    ++ ",\"phi\":" ++ fmt6(phi())
    ++ ",\"q2_erro_phi_89_55\":" ++ fmt6(erro-q2(phi(), 89, 55))
    ++ ",\"q2_erro_raiz2\":" ++ fmt6(erro-q2(sqrt(2.0), 1393, 985)) ++ "}"
  else if rota == "liouville" then
    "{\"rota\":\"liouville\",\"digitos\":\"0." ++ digitos-liouville(1, 30)
    ++ "\",\"medida\":\"infinita\",\"transcendente\":true}"
  else if rota == "medida" then
    "{\"rota\":\"medida\",\"mu_e\":2,\"mu_algebrico\":2,"
    ++ "\"mu_pi_cota\":7.103205,\"mu_liouville\":\"infinita\"}"
  else
    "{\"agente\":\"ARA 384\",\"versao\":\"1.0.0\",\"linguagem\":\"Koka\","
    ++ "\"tema\":\"aproximacao diofantina e transcendencia\",\"porta\":3840,"
    ++ "\"pi_355_113_erro\":" ++ fmtsci(abs(pi - 355.0 / 113.0))
    ++ ",\"hurwitz\":" ++ fmt6(1.0 / sqrt(5.0)) ++ "}"

// ---------- demo ----------
fun cmd-demo() : div string
  "ARA 384 — Aproximação diofantina e transcendência (Koka)\n"
  ++ "A medida exata do quase\n"
  ++ "\n[1] Frações contínuas e convergentes de pi\n"
  ++ cmd-fracoes("pi", 5)
  ++ "\n[2] e = [2; 1, 2, 1, 1, 4, 1, 1, 6, ...] — padrão de Euler\n"
  ++ "e = " ++ cf-texto(cf(euler(), 10)) ++ "\n"
  ++ "phi = " ++ cf-texto(cf(phi(), 8)) ++ " (só uns: o pior aproximável)\n"
  ++ "\n[3] Hurwitz\n" ++ cmd-hurwitz()
  ++ "\n[4] Liouville\n" ++ cmd-liouville()
  ++ "\n[5] Roth\n" ++ cmd-roth()
  ++ "\n[6] Medida de irracionalidade\n" ++ cmd-medida()
  ++ "\n[7] Periódicas\n" ++ cmd-periodicas()

fun cmd-ajuda() : div string
  "ARA 384 — Aproximação diofantina e transcendência em Koka\n"
  ++ "Uso: ara384 <comando> [args]\n"
  ++ "  --version            versão\n"
  ++ "  demo                 demonstração determinística completa\n"
  ++ "  fracoes [nome] [n]   fração contínua e convergentes (pi, e, phi, raiz2, raiz3)\n"
  ++ "  hurwitz              teorema de Hurwitz e espectro de Lagrange\n"
  ++ "  liouville            número de Liouville e transcendência\n"
  ++ "  roth                 teorema de Roth (enunciado e escala histórica)\n"
  ++ "  medida               medida de irracionalidade\n"
  ++ "  periodicas           períodos de raiz(D) e equação de Pell\n"
  ++ "  grafico              SVG de q^2*erro dos convergentes (stdout)\n"
  ++ "  pagina               página HTML (stdout)\n"
  ++ "  api <rota> [n]       JSON: resumo, fracoes, hurwitz, liouville, medida\n"
  ++ "  testes               testes internos do núcleo\n"
  ++ "  ajuda                esta ajuda\n"
  ++ "Web: make serve -> http://127.0.0.1:3840 (despachante Python, núcleo Koka)\n"

// ---------- testes internos ----------
fun perto(a : float64, b : float64, tol : float64) : div bool
  abs(a - b) < tol

fun lista-testes() : div list<(string, bool)>
  val cpi = cf(pi, 6)
  val ce = cf(euler(), 10)
  val cphi = cf(phi(), 8)
  val conv-pi = convergentes(pi, 6)
  val (a2, per2) = periodo-raiz(2)
  val (a7, per7) = periodo-raiz(7)
  val (a61, per61) = periodo-raiz(61)
  [ ("pi cf[0]=3", pegar-int(cpi, 0) == 3)
  , ("pi cf[1]=7", pegar-int(cpi, 1) == 7)
  , ("pi cf[2]=15", pegar-int(cpi, 2) == 15)
  , ("pi cf[3]=1", pegar-int(cpi, 3) == 1)
  , ("pi cf[4]=292", pegar-int(cpi, 4) == 292)
  , ("conv pi 22/7", pegar(conv-pi, 1) == (22, 7))
  , ("conv pi 333/106", pegar(conv-pi, 2) == (333, 106))
  , ("conv pi 355/113", pegar(conv-pi, 3) == (355, 113))
  , ("conv pi 103993/33102", pegar(conv-pi, 4) == (103993, 33102))
  , ("erro 355/113", perto(abs(pi - 355.0 / 113.0), 2.667642e-7, 1.0e-12))
  , ("q2erro 355/113", perto(erro-q2(pi, 355, 113), 0.003406, 1.0e-6))
  , ("q2erro 22/7", perto(erro-q2(pi, 22, 7), 0.061960, 1.0e-6))
  , ("e cf[0]=2", pegar-int(ce, 0) == 2)
  , ("e cf[1]=1", pegar-int(ce, 1) == 1)
  , ("e cf[2]=2", pegar-int(ce, 2) == 2)
  , ("e cf[5]=4", pegar-int(ce, 5) == 4)
  , ("e cf[8]=6", pegar-int(ce, 8) == 6)
  , ("phi cf so uns", cphi == [1, 1, 1, 1, 1, 1, 1, 1])
  , ("phi^2=phi+1", perto(phi() * phi(), phi() + 1.0, 1.0e-12))
  , ("hurwitz 1/raiz5", perto(1.0 / sqrt(5.0), 0.447214, 1.0e-6))
  , ("q2erro phi 89/55", perto(erro-q2(phi(), 89, 55), 0.447184, 1.0e-6))
  , ("q2erro raiz2", perto(erro-q2(sqrt(2.0), 1393, 985), 0.353553, 1.0e-6))
  , ("lagrange raiz8", perto(sqrt(8.0), 2.828427, 1.0e-6))
  , ("lagrange raiz221/5", perto(sqrt(221.0) / 5.0, 2.973214, 1.0e-6))
  , ("conv phi 34/21", pegar(convergentes(phi(), 8), 7) == (34, 21))
  , ("conv raiz2 99/70", pegar(convergentes(sqrt(2.0), 6), 5) == (99, 70))
  , ("pell 17/12", 17 * 17 - 2 * 12 * 12 == 1)
  , ("pell 41/29", 41 * 41 - 2 * 29 * 29 == -1)
  , ("periodo raiz2 a0", a2 == 1)
  , ("periodo raiz2", per2 == [2])
  , ("periodo raiz7 a0", a7 == 2)
  , ("periodo raiz7", per7 == [1, 1, 1, 4])
  , ("periodo raiz61 a0", a61 == 7)
  , ("periodo raiz61 tam", per61.length == 11)
  , ("periodo raiz61 ultimo", pegar-int(per61, 10) == 14)
  , ("fatorial 4", fatorial(4) == 24)
  , ("fatorial 5", fatorial(5) == 120)
  , ("liouville digitos", digitos-liouville(1, 10) == "1100010000")
  , ("liouville casa 24", digitos-liouville(24, 24) == "1")
  , ("liouville aprox", perto(liouville-aprox(), 0.110001, 1.0e-9))
  , ("fmt pi", fmt(pi, 6) == "3.141593")
  , ("fmt negativo", fmt(-1.5, 2) == "-1.50")
  , ("fmt zero frac", fmt(2.0, 3) == "2.000")
  , ("fmtsci", fmtsci(2.667642e-7) == "2.667642e-7")
  , ("legendre 355/113", abs(pi - 355.0 / 113.0) < 1.0 / (2.0 * 113.0 * 113.0))
  , ("dirichlet 22/7", abs(pi - 22.0 / 7.0) < 1.0 / 49.0)
  , ("hurwitz phi nao melhora", erro-q2(phi(), 89, 55) > 0.44)
  , ("e convergente 193/71", pegar(convergentes(euler(), 8), 7) == (193, 71))
  , ("raiz3 cf", cf(sqrt(3.0), 5) == [1, 1, 2, 1, 2])
  , ("isqrt 61", isqrt(61) == 7)
  , ("isqrt 144", isqrt(144) == 12)
  , ("grafico svg", cmd-grafico().count > 500)
  , ("pagina html", cmd-pagina().count > 500)
  , ("api resumo", cmd-api("resumo", 5).count > 50)
  , ("api fracoes", cmd-api("fracoes", 5).count > 50)
  , ("demo longa", cmd-demo().count > 2000)
  , ("ajuda grafico", cmd-ajuda().count > 200)
  , ("medida expoente 355", perto(log10(1.0 / abs(pi - 355.0 / 113.0)) / log10(113.0), 3.2020, 1.0e-3))
  , ("khinchin gauss-kuzmin 1", perto(log(1.0 + 1.0 / 3.0, 2.0), 0.415037, 1.0e-6))
  , ("cf texto pi", cf-texto(cf(pi, 4)) == "[3; 7, 15, 1, ...]")
  , ("ultimo conv pi", ultimo-par(convergentes(pi, 4), (0, 1)) == (355, 113))
  , ("erro-q2 zero", erro-q2(0.5, 1, 2) == 0.0)
  , ("pot10", pot10(3) == 1000.0)
  ]

fun cmd-testes() : div string
  val ts = lista-testes()
  fun conta(xs : list<(string, bool)>, ok : int, tot : int, falhas : string) : div string
    match xs
      Nil -> "Testes Koka: " ++ show(ok) ++ "/" ++ show(tot) ++ " passaram\n" ++ falhas
      Cons((nome, passou), t) ->
        if passou then conta(t, ok + 1, tot + 1, falhas)
        else conta(t, ok, tot + 1, falhas ++ "FALHOU: " ++ nome ++ "\n")
  conta(ts, 0, 0, "")

// ---------- entrada ----------
fun arg-ou(args : list<string>, i : int, padrao : string) : div string
  match args
    Nil -> padrao
    Cons(h, t) -> if i <= 0 then h else arg-ou(t, i - 1, padrao)

fun inteiro-ou(s : string, padrao : int) : div int
  match parse-int(s)
    Just(n) -> n
    Nothing -> padrao

pub fun main()
  val args = get-args()
  val cmd = arg-ou(args, 0, "ajuda")
  if cmd == "--version" || cmd == "versao" then println("ARA 384 1.0.0")
  else if cmd == "demo" then print(cmd-demo())
  else if cmd == "fracoes" then
    print(cmd-fracoes(arg-ou(args, 1, "pi"), inteiro-ou(arg-ou(args, 2, "8"), 8)))
  else if cmd == "hurwitz" then print(cmd-hurwitz())
  else if cmd == "liouville" then print(cmd-liouville())
  else if cmd == "roth" then print(cmd-roth())
  else if cmd == "medida" then print(cmd-medida())
  else if cmd == "periodicas" then print(cmd-periodicas())
  else if cmd == "grafico" then print(cmd-grafico())
  else if cmd == "pagina" then print(cmd-pagina())
  else if cmd == "api" then
    println(cmd-api(arg-ou(args, 1, "resumo"), inteiro-ou(arg-ou(args, 2, "8"), 8)))
  else if cmd == "testes" then print(cmd-testes())
  else print(cmd-ajuda())
