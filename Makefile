# Makefile for RedsysPhp (nowo-tech/redsys-php)
# REQ-MAKE-001 / REQ-MAKE-002 / REQ-MAKE-006 / REQ-MAKE-008 / REQ-MAKE-010

.PHONY: help ensure-up up down down-dev build shell install assets test test-coverage cs-check cs-fix rector rector-dry phpstan igor qa release-check composer-sync clean update validate setup-hooks check-no-cursor-coauthor strip-cursor-coauthor-from-history \
	check-open-prs check-no-raw-html-form check-version bump-version demo-smoke

COMPOSER_BIN := /usr/bin/composer
COMPOSE := $(shell docker compose version >/dev/null 2>&1 && echo "docker compose" || echo "docker-compose")

help:
	@echo "Redsys PHP SDK — Development Commands"
	@echo ""
	@echo "Usage: make <target>"
	@echo ""
	@echo "Targets:"
	@echo "  up            Start Docker container"
	@echo "  down          Stop Docker container"
	@echo "  down-dev      Stop root compose and remove orphans"
	@echo "  build         Build Docker image"
	@echo "  shell         Open shell in container"
	@echo "  install       Install Composer dependencies"
	@echo "  test          Run PHPUnit tests"
	@echo "  test-coverage Run tests with code coverage"
	@echo "  cs-check      Check code style"
	@echo "  cs-fix        Fix code style"
	@echo "  rector        Apply Rector refactoring"
	@echo "  rector-dry    Run Rector in dry-run mode"
	@echo "  phpstan       Run PHPStan static analysis"
	@echo "  igor          Run Igor worker-state audit (REQ-CS-008)"
	@echo "  qa            Run QA checks (cs-check + phpstan + test)"
	@echo "  release-check Full pre-release chain (REQ-MAKE-002): hygiene, open PRs, raw-form gate, QA, Igor, coverage, demo"
	@echo "  demo-smoke    Boot demo/symfony8 and assert HTTP 200 (REQ-TEST-011)"
	@echo "  check-version Fail if src/Version.php, composer extra.nowo-package-version and the release tag disagree"
	@echo "  bump-version  Set Version::VERSION + extra.nowo-package-version (make bump-version VERSION=X.Y.Z)"
	@echo "  setup-hooks   Install git hooks (REQ-GIT-001)"

ensure-up:
	@if ! $(COMPOSE) exec -T php true 2>/dev/null; then \
		echo "Starting container..."; \
		$(COMPOSE) up -d --build; \
		sleep 3; \
		$(COMPOSE) exec -T php $(COMPOSER_BIN) install --no-interaction; \
	fi

build:
	$(COMPOSE) build

up:
	@echo "Building Docker image..."
	$(COMPOSE) build
	@echo "Starting container..."
	$(COMPOSE) up -d
	@echo "Waiting for container to be ready..."
	@sleep 2
	@echo "Installing dependencies..."
	$(COMPOSE) exec -T php $(COMPOSER_BIN) install --no-interaction
	@echo "Container ready"

down:
	$(COMPOSE) down

down-dev:
	$(COMPOSE) down --remove-orphans

shell: ensure-up
	$(COMPOSE) exec php sh

install: ensure-up
	$(COMPOSE) exec -T php $(COMPOSER_BIN) install --no-interaction

assets:
	@echo "No frontend assets in this library."

test: ensure-up
	$(COMPOSE) exec php $(COMPOSER_BIN) test

test-coverage: ensure-up
	bash -o pipefail -c '$(COMPOSE) exec php $(COMPOSER_BIN) test-coverage | tee coverage-php.txt'
	sh ./.scripts/php-coverage-percent.sh coverage-php.txt

cs-check: ensure-up
	$(COMPOSE) exec -T php $(COMPOSER_BIN) cs-check

cs-fix: ensure-up
	$(COMPOSE) exec -T php $(COMPOSER_BIN) cs-fix

rector: ensure-up
	$(COMPOSE) exec -T php $(COMPOSER_BIN) rector

rector-dry: ensure-up
	$(COMPOSE) exec -T php $(COMPOSER_BIN) rector-dry

phpstan: ensure-up
	$(COMPOSE) exec -T php $(COMPOSER_BIN) phpstan

qa: ensure-up
	$(COMPOSE) exec -T php $(COMPOSER_BIN) qa

composer-sync: ensure-up
	$(COMPOSE) exec -T php $(COMPOSER_BIN) validate --strict
	$(COMPOSE) exec -T php $(COMPOSER_BIN) update --lock --no-interaction --no-install


# Run Igor worker-state audit (REQ-CS-008)
igor: ensure-up
	@$(COMPOSE) exec -T php composer igor

check-open-prs:
	@bash .scripts/check-open-prs.sh

check-version:
	@bash .scripts/check-version.sh

bump-version:
	@echo "$(VERSION)" | grep -Eq '^[0-9]+\.[0-9]+\.[0-9]+$$' || { echo "Usage: make bump-version VERSION=X.Y.Z"; exit 1; }
	@sed -i.bak -E "s/(const string VERSION = ')[^']*'/\1$(VERSION)'/" src/Version.php && rm -f src/Version.php.bak
	@sed -i.bak -E 's/("nowo-package-version": ")[^"]*"/\1$(VERSION)"/' composer.json && rm -f composer.json.bak
	@bash .scripts/check-version.sh v$(VERSION)

check-no-raw-html-form:
	@bash .scripts/check-no-raw-html-form.sh

# REQ-TEST-011: boot the demo and assert HTTP 200.
demo-smoke:
	@$(MAKE) -C demo demo-smoke

# REQ-MAKE-002 order (plain library: no Twig of its own; the raw-form gate covers demo templates).
release-check:
	@$(MAKE) ensure-up
	@$(MAKE) check-no-cursor-coauthor
	@$(MAKE) check-open-prs
	@$(MAKE) check-version
	@$(MAKE) check-no-raw-html-form
	@$(MAKE) composer-sync
	@$(MAKE) cs-fix
	@$(MAKE) cs-check
	@$(MAKE) rector-dry
	@$(MAKE) phpstan
	@$(MAKE) igor
	@$(MAKE) test-coverage
	@$(MAKE) -C demo release-check
	@$(MAKE) demo-smoke

update: ensure-up
	$(COMPOSE) exec -T php $(COMPOSER_BIN) update --no-interaction

validate: ensure-up
	$(COMPOSE) exec -T php $(COMPOSER_BIN) validate --strict

clean:
	rm -rf vendor
	rm -rf .phpunit.cache
	rm -rf coverage
	rm -f coverage.xml
	rm -f coverage-php.txt
	rm -f .php-cs-fixer.cache

check-no-cursor-coauthor:
	@chmod +x .scripts/check-no-cursor-coauthor.sh
	@./.scripts/check-no-cursor-coauthor.sh HEAD

setup-hooks:
	@chmod +x .githooks/pre-commit 2>/dev/null || true
	@chmod +x .githooks/commit-msg 2>/dev/null || true
	@git config core.hooksPath .githooks
	@echo "Git hooks installed (.githooks — includes commit-msg for REQ-GIT-001)."

# REQ-MAKE-008: update-deps (REQ-MAKE-008)
BUNDLE_ROOT := $(abspath $(dir $(lastword $(MAKEFILE_LIST))))
-include $(BUNDLE_ROOT)/../.scripts/Makefile.update-deps.mk

strip-cursor-coauthor-from-history:
	@chmod +x .scripts/strip-cursor-coauthor-from-history.sh
	@./.scripts/strip-cursor-coauthor-from-history.sh main
