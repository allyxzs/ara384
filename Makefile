# Makefile do ARA 384 — Aproximação diofantina e transcendência em Koka.

.PHONY: build test demo grafico serve clean

build:
	./bin/ara384 --version

test:
	sh tests/testes.sh

demo:
	./bin/ara384 demo

grafico:
	./bin/ara384 grafico > assets/grafico.svg

serve:
	python3 src/web.py 3840

clean:
	rm -rf build
