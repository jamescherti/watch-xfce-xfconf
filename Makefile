# Makefile

RUFF ?= ruff
MYPY ?= mypy
PYTEST ?= pytest

COVERAGE_FILES := .coverage .coverage.* coverage.json

CHECK_TARGETS := format-check ruff-check typecheck

ifeq ($(wildcard tests),tests)
CHECK_TARGETS += pytest
endif

.PHONY: all check pytest ruff-check format-check typecheck coverage-clean

.NOTPARALLEL: check

all: check

check: $(CHECK_TARGETS)

format-check:
	@printf '\n%s\n' '==> Checking code formatting'
	@$(RUFF) format --check .

ruff-check:
	@printf '\n%s\n' '==> Running Ruff'
	@$(RUFF) check .

typecheck:
	@printf '\n%s\n' '==> Running mypy'
	@$(MYPY) .

pytest: coverage-clean
	@printf '\n%s\n' '==> Running pytest'
	@$(PYTEST)

coverage-clean:
	@rm -f $(COVERAGE_FILES)
