.DEFAULT_GOAL := test
.PHONY: test-unit
.PHONY: test check plan test-ct

# luajit tests/run.lua [pattern] runs a subset, e.g. luajit tests/run.lua trainer
test-unit:
	@luajit tests/run.lua
	@python3 -I -B tools/skip-revision/test_revision3.py
	@python3 -I -B tools/skip-revision/test_revision4.py

test: test-unit
	@if command -v "$(firstword $(CT))" >/dev/null 2>&1; then $(MAKE) --no-print-directory test-ct; else echo "skipping the ct tests: no CheckThat tools ($(CT) not found)"; fi

# The in-game test plans, checked with the installed CheckThat tools (AGENTS.md, Testing). make check never needs them.
# CT may be a command with arguments, e.g. CT="python3 .checkthat/tools/ct.py". A plan's replay hooks are plans/<name>.hooks.lua when that file exists; its offline block runs
# when the plan has one.
CT ?= ct
PLANS ?= plans/dontdothat.yaml plans/dontdothat.purchases.yaml
plan:
	@command -v "$(firstword $(CT))" >/dev/null 2>&1 || { echo "plan: no CheckThat tools ($(CT) not found); install them with make install-skill BIN_DIR=\$$HOME/bin in CheckThat, or set CT=<path to ct>" >&2; exit 1; }
	@mkdir -p build
	@set -e; for plan in $(PLANS); do \
		name=$$(basename "$$plan" .yaml); \
		hooks=""; [ -f "plans/$$name.hooks.lua" ] && hooks="--hooks plans/$$name.hooks.lua"; \
		echo "== $$plan"; \
		$(CT) validate "$$plan" --addon-src DontDoThat; \
		$(CT) compile "$$plan" -o "build/$$name.ct"; \
		$(CT) replay-flow "$$plan" $$hooks; \
		$(CT) lines "$$plan" --addon-src DontDoThat --strict; \
		if grep -q '^offline:' "$$plan"; then $(CT) offline "$$plan" --addons . --client both; fi; \
	done

# Whole-addon tests in CheckThat's fake client (AGENTS.md, Testing). make test runs them when CheckThat is found. CI fetches
# CheckThat at a pinned commit (CONTRIBUTING.md, Raise the CheckThat pin).
test-ct:
	@command -v "$(firstword $(CT))" >/dev/null 2>&1 || { echo "test-ct: no CheckThat tools ($(CT) not found); install them with make install-skill BIN_DIR=\$$HOME/bin in CheckThat, or set CT=<path to ct>" >&2; exit 1; }
	@$(CT) test DontDoThat --tests tests/ct

# The same checks the release workflow runs.
check:
	@for toc in DontDoThat/DontDoThat_*.toc; do sh tools/check-toc.sh "$$toc" || exit 1; done
	@sh tools/check-tocs-match.sh
	@bash tools/check-embeds.sh
	@sh tools/check-version.sh

.PHONY: test-fast ci smoke integration test-full
test-fast:
	@for file in tests/*_test.lua; do test "$$file" != "tests/$$FOCUS" || exit 0; done; echo "Use make test-fast FOCUS=savings_test.lua"; exit 1
	@luajit tests/run.lua "tests/$$FOCUS"

ci: check test-unit smoke

# Load only packaged code so untracked local files cannot hide missing dependencies.
smoke:
	@set -e; stage=$$(mktemp -d); \
	trap 'rm -rf "$$stage"' EXIT; \
	mkdir "$$stage/tests"; cp tests/ct/test_load.lua "$$stage/tests/"; \
	git ls-files -z DontDoThat > "$$stage/manifest"; \
	tar -cf "$$stage/addon.tar" --null -T "$$stage/manifest"; \
	tar -xf "$$stage/addon.tar" -C "$$stage"; \
	$(CT) test "$$stage/DontDoThat" --tests "$$stage/tests" --client both --name "the addon loads and sets up its modules"

integration: test-ct plan

test-full: test-unit integration

include tools/verification.mk
