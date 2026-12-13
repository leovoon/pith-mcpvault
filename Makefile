.PHONY: check test fmt lint doc build smoke

PITH ?= pith
MODULES := $(wildcard src/*.pith)

check:
	$(PITH) package check

# `pith package test` cannot link a root that imports package modules, so
# every module is tested on its own.
test:
	@set -e; for m in $(MODULES); do if grep -q '^test "' $$m; then echo "== $$m"; $(PITH) test $$m; fi; done

fmt:
	$(PITH) fmt lib.pith main.pith $(MODULES)

lint:
	$(PITH) package lint

doc:
	$(PITH) package doc

build:
	$(PITH) build main.pith -o mcpvault

smoke: build
	./scripts/smoke.sh
