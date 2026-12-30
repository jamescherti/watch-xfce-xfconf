# Makefile

RUFF ?= ruff
MYPY ?= mypy
PYTEST ?= pytest
COVERAGE ?= coverage

COVERAGE_FILES := .coverage .coverage.* coverage.json

CLEAN_DIRS := build dist htmlcov .mypy_cache .pytest_cache .ruff_cache

CHECK_TARGETS := lint

ifeq ($(wildcard tests),tests)
CHECK_TARGETS += pytest
endif

.PHONY: all check lint format test pytest ruff-check ruff-format-check mypy-check cov-clean cov-html clean dist help

.NOTPARALLEL: check

all: check

check: $(CHECK_TARGETS)

lint: ruff-format-check ruff-check mypy-check

format:
	@$(RUFF) format .
	@$(RUFF) check --fix .

ruff-format-check:
	@printf '\n%s\n' '==> Checking code formatting'
	@$(RUFF) format --check .

ruff-check:
	@printf '\n%s\n' '==> Running Ruff'
	@$(RUFF) check .

mypy-check:
	@printf '\n%s\n' '==> Running mypy'
	@$(MYPY) .

pytest: cov-clean
	@printf '\n%s\n' '==> Running pytest'
	@PYTHONPATH=$(CURDIR) $(PYTEST)

test: pytest

cov-clean:
	@rm -f $(COVERAGE_FILES)

cov-html: pytest
	@printf '\n%s\n' '==> Generating HTML coverage report in htmlcov/'
	@$(COVERAGE) html

clean: cov-clean
	@rm -rfv $(CLEAN_DIRS) $(wildcard *.egg-info)
	@find . -type d -name __pycache__ -not -path './.git/*' -exec rm -rfv {} +

dist:
	@printf '\n%s\n' '==> Building sdist and wheel with python -m build'
	@python3 -m build

help:
	@printf '%s\n' \
		'Main targets:' \
		'  all                  Alias for check.' \
		'  check                Run every gate: lint, then pytest (only when the' \
		'                       tests/ directory exists). The chain stops at the' \
		'                       first failing step.' \
		'  lint                 Umbrella for the static checks: ruff-format-check,' \
		'                       ruff-check and mypy-check.' \
		'  test                 Run the test suite (alias for pytest, which first' \
		'                       removes stale coverage data). PYTHONPATH is set to' \
		'                       the repository root so no install is required.' \
		'  format               Rewrite the tree: ruff format . then ruff check --fix .' \
		'  ruff-format-check    ruff format --check .' \
		'  ruff-check           ruff check .' \
		'  mypy-check           mypy .' \
		'  cov-clean            Remove coverage data (.coverage, .coverage.*,' \
		'                       coverage.json).' \
		'  cov-html             Run the test suite, then render an HTML report' \
		'                       into htmlcov/.' \
		'  clean                cov-clean, then remove build/, dist/,' \
		'                       htmlcov/, *.egg-info, the tool caches' \
		'                       (.mypy_cache, .pytest_cache, .ruff_cache) and' \
		'                       __pycache__ trees.' \
		'  dist                 Build sdist and wheel into dist/ with the build' \
		'                       module (pip install build; its output is removed' \
		'                       by clean).' \
		'' \
		'Overridable variables: RUFF, MYPY and PYTEST name the tool commands' \
		'(e.g. make PYTEST="pytest -x").'
