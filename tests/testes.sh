#!/bin/sh
# Testes de integração do ARA 384.
set -eu
cd "$(dirname "$0")/.."
falhas=0
total=0
conferir() {
    total=$((total + 1))
    if [ "$1" = "$2" ]; then
        :
    else
        falhas=$((falhas + 1))
        echo "FALHOU: $3 (esperado [$2], obtido [$1])"
    fi
}
contem() {
    total=$((total + 1))
    case "$1" in
        *"$2"*) : ;;
        *) falhas=$((falhas + 1)); echo "FALHOU: $3 não contém [$2]" ;;
    esac
}

conferir "$(./bin/ara384 --version)" "ARA 384 1.0.0" "versão"
demo=$(./bin/ara384 demo)
contem "$demo" "pi = [3; 7, 15, 1, 292, ...]" "demo cf pi"
contem "$demo" "p1/q1 = 22/7" "demo 22/7"
contem "$demo" "p2/q2 = 333/106" "demo 333/106"
contem "$demo" "p3/q3 = 355/113" "demo 355/113"
contem "$demo" "e = [2; 1, 2, 1, 1, 4, 1, 1, 6, 1, ...]" "demo cf e"
contem "$demo" "1/raiz5 = 0.447214" "demo hurwitz"
contem "$demo" "L = 0.110001000000000000000001000000..." "demo liouville"
contem "$demo" "Roth 1955" "demo roth"
contem "$demo" "mu(pi) <= 7.103205" "demo medida"
contem "$demo" "raiz61 = [7; (1, 4, 3, 1, 2, 2, 1, 3, 4, 1, 14)]" "demo periodicas"
contem "$(./bin/ara384 fracoes phi 6)" "[1; 1, 1, 1, 1, 1, ...]" "fracoes phi"
contem "$(./bin/ara384 fracoes raiz2 5)" "17/12" "fracoes raiz2"
contem "$(./bin/ara384 hurwitz)" "pior aproximável" "hurwitz"
contem "$(./bin/ara384 liouville)" "transcendente" "liouville"
contem "$(./bin/ara384 roth)" "inefetivo" "roth"
contem "$(./bin/ara384 medida)" "mu(e) = 2" "medida"
contem "$(./bin/ara384 periodicas)" "Pell" "periodicas"
contem "$(./bin/ara384 api resumo)" '"linguagem":"Koka"' "api resumo"
contem "$(./bin/ara384 api fracoes 5)" '"ultimo_convergente":"103993/33102"' "api fracoes"
contem "$(./bin/ara384 api hurwitz)" '"constante":0.447214' "api hurwitz"
contem "$(./bin/ara384 api liouville)" '"transcendente":true' "api liouville"
contem "$(./bin/ara384 pagina)" "A medida exata do quase" "página"
contem "$(./bin/ara384 ajuda)" "grafico" "ajuda"

# grafico.svg gerado pelo núcleo deve ser byte-idêntico ao versionado
./bin/ara384 grafico > build/grafico-teste.svg
total=$((total + 1))
if ! cmp -s build/grafico-teste.svg assets/grafico.svg; then
    falhas=$((falhas + 1)); echo "FALHOU: grafico.svg difere do gerado"
fi

# testes internos em Koka (63 verificações)
./bin/ara384 testes > build/testes-teste.txt
contem "$(cat build/testes-teste.txt)" "63/63" "testes Koka"

echo "Integração: $((total - falhas))/$total passaram"
[ "$falhas" -eq 0 ]
