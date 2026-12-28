# Makefile — packaging targets for the ai-engineering repo.
#
# Two kinds of skill bundle:
#   * collab-framework — the top-level collaboration-framework skill
#   * installable       — one target per installable knowledge/ skill
#
# Skill zips are written under $(ZIP_OUTPUT_DIR), named after the `name:`
# declared in the skill's frontmatter, and wrap their contents in a <name>/
# directory, so the archive is never a "tarbomb" and the name on disk matches
# the name the loader sees. CCDP is a separate protocol package with its own
# `ccdp.zip` target and validator.

BUILD := build
ZIP_OUTPUT_DIR := target/skills
INSTALL_DIR ?= $(HOME)/.agents/skills
PACKAGE_PATH_EXCEPTIONS := assets/packaging/path-exceptions.tsv

# Build-time guard: every skill bundle runs its SKILL.md through this before
# packaging, enforcing the repo's per-description policy. Codex's aggregate
# catalog budget is measured separately with the live diagnostic.
CHECK_SKILL := ./scripts/check-skill-description.sh
SKILL_TOOLS := sh ./scripts/skill-descriptions
SKILL_AUDIT_ARGS ?=
SKILL_REWRITE_DIR ?= target/skill-rewrites
SKILL_PYTHON ?= $(if $(wildcard .venv/bin/python),.venv/bin/python,python3)
export SKILL_PYTHON
SKILL_ZIP_NAMES := \
	collaboration-framework.zip \
	agent-coordination.zip code-auditing.zip code-review.zip contribution-style.zip \
	engineering-methods.zip project-management.zip testing.zip work-verification.zip \
	scientific-methods.zip methodology-stewardship.zip laboratory-recordkeeping.zip \
	document-extraction.zip concept-cards.zip software-design.zip \
	rust-guidelines.zip fennel-guidelines.zip go-guidelines.zip cpp-guidelines.zip javascript-deno-guidelines.zip \
	erlang-guidelines.zip cobalt-guidelines.zip visual-design-system.zip \
	tailwindcss.zip deno-js-linter.zip biome-js-linter.zip biome-linter.zip
INSTALL_ZIPS := $(addprefix $(ZIP_OUTPUT_DIR)/,$(SKILL_ZIP_NAMES))
INSTALL_SKILLS := $(SKILL_ZIP_NAMES:.zip=)
CCDP_NAME := ccdp
CCDP_ZIP := $(ZIP_OUTPUT_DIR)/$(CCDP_NAME).zip
CCDP_STAGE := $(BUILD)/$(CCDP_NAME)

.PHONY: all skills install _install-skills uninstall test-skill-install clean help check-skills audit-skills audit-live-skills prepare-skill-rewrites test-skill-tools check-package-paths check-skill-versions check-skill-version-source test-skill-versions print-skill-zips \
	ccdp ccdp-package ccdp-package-clean check-ccdp-package \
	collab-framework collab-framework-clean \
	agent-coordination code-auditing code-review contribution-style engineering-methods project-management \
	testing work-verification scientific-methods methodology-stewardship laboratory-recordkeeping document-extraction concept-cards software-design \
	rust fennel go cpp js erlang cobalt design tailwindcss deno biome

# Every SKILL.md (and the two biome/deno variants) packaged by this Makefile.
ALL_SKILL_FILES := \
	knowledge/collaboration-framework/SKILL.md \
	knowledge/software-design/SKILL.md \
	knowledge/agent-coordination/SKILL.md \
	knowledge/code-auditing/SKILL.md \
	knowledge/code-review/SKILL.md \
	knowledge/contribution-style/SKILL.md \
	knowledge/engineering-methods/SKILL.md \
	knowledge/project-management/SKILL.md \
	knowledge/methodology-stewardship/SKILL.md \
	knowledge/scientific-methods/SKILL.md \
	knowledge/laboratory-recordkeeping/SKILL.md \
	knowledge/testing/SKILL.md \
	knowledge/work-verification/SKILL.md \
	knowledge/document-extraction/SKILL.md \
	knowledge/concept-cards/SKILL.md \
	knowledge/rust/SKILL.md \
	knowledge/fennel/SKILL.md \
	knowledge/go/SKILL.md \
	knowledge/cpp/SKILL.md \
	knowledge/js/SKILL.md \
	knowledge/erlang/SKILL.md \
	knowledge/cobalt/SKILL.md \
	knowledge/design/SKILL.md \
	knowledge/tailwindcss/SKILL.md \
	knowledge/deno/SKILL-js-linter.md \
	knowledge/biome/SKILL-js-linter.md \
	knowledge/biome/SKILL-web-linter.md

## help: list the available targets
help:
	@echo "Packaging targets:"
	@echo "  make collab-framework   -> $(CF_ZIP) (collaboration framework SKILL.md + framework docs)"
	@echo "  make agent-coordination -> agent-coordination.zip"
	@echo "  make code-auditing      -> code-auditing.zip"
	@echo "  make software-design    -> software-design.zip"
	@echo "  make code-review        -> code-review.zip"
	@echo "  make contribution-style -> contribution-style.zip"
	@echo "  make engineering-methods  -> engineering-methods.zip"
	@echo "  make project-management -> project-management.zip"
	@echo "  make testing            -> testing.zip"
	@echo "  make work-verification  -> work-verification.zip"
	@echo "  make methodology-stewardship -> methodology-stewardship.zip"
	@echo "  make scientific-methods -> scientific-methods.zip"
	@echo "  make laboratory-recordkeeping -> laboratory-recordkeeping.zip"
	@echo "  make document-extraction -> document-extraction.zip"
	@echo "  make concept-cards      -> concept-cards.zip"
	@echo "  make rust               -> rust-guidelines.zip"
	@echo "  make fennel             -> fennel-guidelines.zip"
	@echo "  make go                 -> go-guidelines.zip"
	@echo "  make cpp                -> cpp-guidelines.zip"
	@echo "  make js                 -> javascript-deno-guidelines.zip"
	@echo "  make erlang             -> erlang-guidelines.zip"
	@echo "  make cobalt             -> cobalt-guidelines.zip"
	@echo "  make design             -> visual-design-system.zip"
	@echo "  make tailwindcss        -> tailwindcss.zip"
	@echo "  make deno               -> deno-js-linter.zip"
	@echo "  make biome              -> biome-js-linter.zip AND biome-linter.zip"
	@echo "  make skills             -> all installable zips except collaboration-framework"
	@echo "  make all                -> skills + collab-framework"
	@echo "  make check-skills       -> validate every SKILL.md description length"
	@echo "  make check-skill-versions -> validate skill versions in source and generated packages"
	@echo "  make test-skill-versions -> run version-gate regression tests"
	@echo "  make audit-skills        -> source inventory (SKILL_AUDIT_ARGS supports JSON/thresholds)"
	@echo "  make audit-live-skills   -> observe the installed Codex catalog"
	@echo "  make prepare-skill-rewrites -> prepare LLM prompt for packaged skills (SKILL_REWRITE_DIR)"
	@echo "  make test-skill-tools    -> description parser and approval workflow tests"
	@echo "  make print-skill-zips   -> list release-uploadable skill zip paths"
	@echo "  make ccdp               -> assemble the CCDP protocol document"
	@echo "  make ccdp-package       -> build $(CCDP_ZIP) (protocol package)"
	@echo "  make check-ccdp-package -> validate $(CCDP_ZIP) zipped and unzipped"
	@echo "  make install            -> build all zips and install them into $(INSTALL_DIR)"
	@echo "                             prompts if the default is missing; override with INSTALL_DIR"
	@echo "  make test-skill-install -> verify install destination selection and installation"
	@echo "  make uninstall          -> remove installed skills from $(INSTALL_DIR)"
	@echo "  make clean              -> remove build/ and generated zips in $(ZIP_OUTPUT_DIR)"
	@echo "  make check-package-paths -> validate Markdown paths inside generated zips"

# ---------------------------------------------------------------------------
# collaboration-framework: moved source SKILL.md plus the documents it pulls in,
# staged as package-root SKILL.md with package-local links.
# Nothing else.
# ---------------------------------------------------------------------------

CF_NAME  := collaboration-framework
CF_ZIP   := $(ZIP_OUTPUT_DIR)/$(CF_NAME).zip
CF_STAGE := $(BUILD)/$(CF_NAME)

# Explicit (not a docs/ glob) on purpose: the bundle is the skill and its
# dependencies, and nothing else.
CF_FILES := \
	knowledge/software-design/SKILL.md \
	knowledge/software-design/version-history.md \
	knowledge/software-design/guides/01-function-decomposition.md \
	knowledge/software-design/guides/02-complexity-and-responsibility.md \
	knowledge/software-design/guides/03-names-as-promises.md \
	knowledge/software-design/guides/04-identity-and-equivalence.md \
	knowledge/software-design/guides/05-units-and-valid-models.md \
	knowledge/software-design/guides/06-finding-shared-rules.md \
	knowledge/software-design/guides/07-choosing-a-shape.md \
	knowledge/software-design/guides/08-boundaries-and-knowledge.md \
	knowledge/software-design/guides/09-atomic-admission.md \
	knowledge/software-design/guides/10-delivery-and-recovery.md \
	knowledge/software-design/guides/11-evolving-under-overlap.md \
	knowledge/agent-coordination/SKILL.md \
	knowledge/agent-coordination/version-history.md \
	knowledge/code-auditing/SKILL.md \
	knowledge/code-auditing/version-history.md \
	knowledge/code-review/SKILL.md \
	knowledge/code-review/version-history.md \
	knowledge/code-review/guides/01-review-method.md \
	knowledge/code-review/guides/02-github-reviews.md \
	knowledge/contribution-style/SKILL.md \
	knowledge/contribution-style/version-history.md \
	knowledge/engineering-methods/SKILL.md \
	knowledge/engineering-methods/version-history.md \
	knowledge/project-management/SKILL.md \
	knowledge/project-management/version-history.md \
	knowledge/methodology-stewardship/SKILL.md \
	knowledge/methodology-stewardship/version-history.md \
	knowledge/methodology-stewardship/guides/01-retrospectives-and-follow-through.md \
	knowledge/scientific-methods/SKILL.md \
	knowledge/scientific-methods/version-history.md \
	knowledge/testing/SKILL.md \
	knowledge/testing/version-history.md \
	knowledge/work-verification/SKILL.md \
	knowledge/work-verification/version-history.md \
	knowledge/collaboration-framework/guides/01-posture-and-ethics.md \
	knowledge/collaboration-framework/guides/02-structural-pulls.md \
	knowledge/collaboration-framework/guides/03-collaborative-rights.md \
	knowledge/collaboration-framework/guides/04-component-route-table.md \
	knowledge/collaboration-framework/version-history.md \
	knowledge/engineering-methods/guides/01-engineering-methodology.md \
	knowledge/engineering-methods/guides/02-knowledge-substrate.md \
	knowledge/engineering-methods/guides/03-process-rigour.md \
	knowledge/engineering-methods/guides/04-operational-routing.md \
	knowledge/engineering-methods/guides/05-component-boundary-analysis.md \
	knowledge/engineering-methods/guides/06-source-package-release-gates.md \
	knowledge/engineering-methods/guides/07-implementation-prompt-authoring.md \
	knowledge/engineering-methods/templates/cc-implementation-prompt.md \
	knowledge/engineering-methods/version-history.md \
	knowledge/project-management/guides/README.md \
	knowledge/project-management/guides/01-scales-of-work.md \
	knowledge/project-management/guides/02-canonical-planning-worktree.md \
	knowledge/project-management/guides/03-planning-top-down.md \
	knowledge/project-management/guides/04-closing-slices.md \
	knowledge/project-management/guides/05-closing-arcs.md \
	knowledge/project-management/guides/06-confirmation-protocol.md \
	knowledge/project-management/guides/07-anti-patterns.md \
	knowledge/project-management/guides/08-maintenance.md \
	knowledge/project-management/examples/01-worked-example-odm.md \
	knowledge/project-management/version-history.md \
	knowledge/work-verification/guides/01-ledger-discipline.md \
	knowledge/work-verification/guides/02-evidence-strength.md \
	knowledge/work-verification/guides/03-row-closure.md \
	knowledge/work-verification/guides/04-silent-drop-checks.md \
	knowledge/work-verification/guides/05-independent-verification.md \
	knowledge/code-auditing/guides/01-audit-scope-and-map.md \
	knowledge/code-auditing/guides/02-findings-and-severity.md \
	knowledge/code-auditing/guides/03-scale-aware-auditing.md \
	knowledge/code-auditing/guides/04-modernization-synthesis.md \
	knowledge/code-auditing/guides/05-audit-to-hardening-handoff.md \
	knowledge/code-auditing/guides/06-concepts-and-duplication.md \
	knowledge/code-auditing/guides/07-complexity-contracts-and-tests.md \
	knowledge/code-auditing/guides/08-runtime-and-boundary-checks.md \
	knowledge/code-auditing/examples/01-resume-note-trace.md \
	knowledge/code-auditing/templates/audit-record.md \
	knowledge/testing/guides/01-testing-discipline.md \
	knowledge/testing/guides/02-coverage-hardening.md \
	knowledge/testing/guides/03-validation-gates.md \
	knowledge/agent-coordination/guides/01-when-to-delegate.md \
	knowledge/agent-coordination/guides/02-context-packets.md \
	knowledge/agent-coordination/guides/03-result-integration.md \
	knowledge/agent-coordination/guides/04-anti-patterns.md \
	knowledge/contribution-style/guides/01-contribution-style.md \
	knowledge/contribution-style/guides/02-upstream-ticket-workflow.md \
	knowledge/scientific-methods/guides/01-inquiry-framing.md \
	knowledge/scientific-methods/guides/02-experiment-design.md \
	knowledge/scientific-methods/guides/03-controls-and-confounds.md \
	knowledge/scientific-methods/guides/04-operational-measures.md \
	knowledge/scientific-methods/guides/05-protocol-and-prompt-design.md \
	knowledge/scientific-methods/guides/06-evidence-capture.md \
	knowledge/scientific-methods/guides/07-comparison-and-regression-testing.md \
	knowledge/scientific-methods/guides/08-analysis-and-threats-to-validity.md \
	knowledge/scientific-methods/guides/09-anti-patterns.md \
	knowledge/work-verification/templates/LEDGER-DISCIPLINE.md \
	knowledge/contribution-style/templates/CONTRIBUTION-TICKET.md \
	knowledge/scientific-methods/templates/ab-comparison-prompt.md \
	knowledge/scientific-methods/templates/evaluation-rubric.md \
	knowledge/scientific-methods/templates/experiment-protocol.md

## collab-framework: build collaboration-framework.zip (package-root SKILL.md + framework files)
collab-framework: collab-framework-clean
	@$(CHECK_SKILL) knowledge/collaboration-framework/SKILL.md
	@echo ">> staging $(CF_NAME) bundle"
	@mkdir -p "$(CF_STAGE)"
	@./scripts/stage-skill-entrypoint knowledge/collaboration-framework/SKILL.md "$(CF_STAGE)/SKILL.md"
	@for f in $(CF_FILES); do \
		if [ ! -f "$$f" ]; then \
			echo "ERROR: missing required file: $$f" >&2; exit 1; \
		fi; \
		dest="$$f"; \
		case "$$f" in \
				knowledge/collaboration-framework/version-history.md) dest="version-history.md";; \
				knowledge/*/SKILL.md) dest="$${f%/SKILL.md}/ENTRYPOINT.md";; \
			esac; \
		mkdir -p "$(CF_STAGE)/$$(dirname "$$dest")"; \
		./scripts/stage-skill-entrypoint --embedded-support "$$f" "$(CF_STAGE)/$$dest"; \
	done
	@find "$(CF_STAGE)" -name '.DS_Store' -delete
	@echo ">> writing $(CF_ZIP)"
	@mkdir -p "$(ZIP_OUTPUT_DIR)"
	@rm -f "$(CF_ZIP)"
	@cd "$(BUILD)" && zip -r -q -X "../$(CF_ZIP)" "$(CF_NAME)"
	@echo ">> contents:"
	@unzip -l "$(CF_ZIP)"
	@rm -rf "$(CF_STAGE)"
	@echo ">> done: $(CF_ZIP)"

## collab-framework-clean: remove the staging dir (leaves the zip in place)
collab-framework-clean:
	@rm -rf "$(CF_STAGE)"

# ---------------------------------------------------------------------------
# Installable skill bundles.
#
# pack_skill packages one skill file plus its sibling guides/ dir into a zip
# named after the skill's frontmatter `name:`.
#   $(1) = domain subdir under knowledge/   (e.g. go)
#   $(2) = skill file within that subdir    (e.g. SKILL.md)
# The contents are wrapped in <name>/ and contain exactly:
#   <name>/SKILL.md, <name>/version-history.md, and <name>/guides/**
# ---------------------------------------------------------------------------

KNOWLEDGE := knowledge

define pack_skill
	@dir="$(KNOWLEDGE)/$(1)"; src="$$dir/$(2)"; \
	if [ ! -f "$$src" ]; then echo "ERROR: missing skill file: $$src" >&2; exit 1; fi; \
	if [ ! -d "$$dir/guides" ]; then echo "ERROR: missing guides dir: $$dir/guides" >&2; exit 1; fi; \
	$(CHECK_SKILL) "$$src"; \
	name=$$(sed -n 's/^name:[[:space:]]*//p' "$$src" | head -1); \
	if [ -z "$$name" ]; then echo "ERROR: no 'name:' in $$src frontmatter" >&2; exit 1; fi; \
	stage="$(BUILD)/$$name"; \
	echo ">> staging $$name bundle ($$src + $$dir/guides)"; \
	rm -rf "$$stage"; mkdir -p "$$stage"; \
	./scripts/stage-skill-entrypoint "$$src" "$$stage/SKILL.md"; \
	cp -R "$$dir/guides" "$$stage/guides"; \
	cp "$$dir/version-history.md" "$$stage/version-history.md"; \
	find "$$stage" -name '.DS_Store' -delete; \
	zip_path="$(ZIP_OUTPUT_DIR)/$$name.zip"; \
	echo ">> writing $$zip_path"; \
	mkdir -p "$(ZIP_OUTPUT_DIR)"; \
	rm -f "$$zip_path"; \
	( cd "$(BUILD)" && zip -r -q -X "../$$zip_path" "$$name" ); \
	echo ">> contents:"; \
	unzip -l "$$zip_path"; \
	rm -rf "$$stage"; \
	echo ">> done: $$zip_path"
endef

define pack_component_skill
	@dir="$(KNOWLEDGE)/$(1)"; src="$$dir/SKILL.md"; \
	if [ ! -f "$$src" ]; then echo "ERROR: missing skill file: $$src" >&2; exit 1; fi; \
	if [ ! -d "$$dir/guides" ]; then echo "ERROR: missing guides dir: $$dir/guides" >&2; exit 1; fi; \
	if [ ! -f "$$dir/version-history.md" ]; then echo "ERROR: missing version history: $$dir/version-history.md" >&2; exit 1; fi; \
	$(CHECK_SKILL) "$$src"; \
	name=$$(sed -n 's/^name:[[:space:]]*//p' "$$src" | head -1); \
	if [ -z "$$name" ]; then echo "ERROR: no 'name:' in $$src frontmatter" >&2; exit 1; fi; \
	stage="$(BUILD)/$$name"; \
	echo ">> staging $$name bundle ($$src + $$dir/guides + local support files)"; \
	rm -rf "$$stage"; mkdir -p "$$stage"; \
	./scripts/stage-skill-entrypoint "$$src" "$$stage/SKILL.md"; \
	cp -R "$$dir/guides" "$$stage/guides"; \
	cp "$$dir/version-history.md" "$$stage/version-history.md"; \
	if [ -d "$$dir/templates" ]; then cp -R "$$dir/templates" "$$stage/templates"; fi; \
	if [ -d "$$dir/examples" ]; then cp -R "$$dir/examples" "$$stage/examples"; fi; \
	if [ -d "$$dir/references" ]; then cp -R "$$dir/references" "$$stage/references"; fi; \
	find "$$stage" -name '.DS_Store' -delete; \
	zip_path="$(ZIP_OUTPUT_DIR)/$$name.zip"; \
	echo ">> writing $$zip_path"; \
	mkdir -p "$(ZIP_OUTPUT_DIR)"; \
	rm -f "$$zip_path"; \
	( cd "$(BUILD)" && zip -r -q -X "../$$zip_path" "$$name" ); \
	echo ">> contents:"; \
	unzip -l "$$zip_path"; \
	rm -rf "$$stage"; \
	echo ">> done: $$zip_path"
endef

rust:
	$(call pack_skill,rust,SKILL.md)

fennel:
	$(call pack_skill,fennel,SKILL.md)

go:
	$(call pack_skill,go,SKILL.md)

cpp:
	$(call pack_skill,cpp,SKILL.md)

js:
	$(call pack_skill,js,SKILL.md)

erlang:
	$(call pack_skill,erlang,SKILL.md)

cobalt:
	$(call pack_skill,cobalt,SKILL.md)

# The design skill contains Markdown only. Runnable HTML/CSS/JS specimens live
# in examples/design/; reject executable or binary files under packaged guides.
design:
	@non_markdown=$$(find knowledge/design/guides -type f ! -name '*.md' ! -name '.DS_Store' -print -quit); \
	if [ -n "$$non_markdown" ]; then \
		echo "ERROR: design skill guides must contain only Markdown files; found: $$non_markdown" >&2; \
		exit 1; \
	fi
	$(call pack_skill,design,SKILL.md)

tailwindcss:
	$(call pack_skill,tailwindcss,SKILL.md)

deno:
	$(call pack_skill,deno,SKILL-js-linter.md)

# biome ships two distinct skills (js-linter and web-linter), each with its own
# frontmatter name; build both zips.
biome:
	$(call pack_skill,biome,SKILL-js-linter.md)
	$(call pack_skill,biome,SKILL-web-linter.md)

agent-coordination:
	$(call pack_component_skill,agent-coordination)

code-auditing:
	$(call pack_component_skill,code-auditing)

code-review:
	$(call pack_component_skill,code-review)

contribution-style:
	$(call pack_component_skill,contribution-style)

engineering-methods:
	$(call pack_component_skill,engineering-methods)

project-management:
	$(call pack_component_skill,project-management)

testing:
	$(call pack_component_skill,testing)

work-verification:
	$(call pack_component_skill,work-verification)

methodology-stewardship:
	$(call pack_component_skill,methodology-stewardship)

scientific-methods:
	$(call pack_component_skill,scientific-methods)

laboratory-recordkeeping:
	$(call pack_component_skill,laboratory-recordkeeping)

document-extraction:
	$(call pack_component_skill,document-extraction)

concept-cards:
	$(call pack_component_skill,concept-cards)

software-design:
	$(call pack_component_skill,software-design)

# ---------------------------------------------------------------------------
# Aggregates
# ---------------------------------------------------------------------------

## skills: build every installable skill zip except collaboration-framework
skills: agent-coordination code-auditing code-review contribution-style engineering-methods project-management \
	testing work-verification scientific-methods methodology-stewardship laboratory-recordkeeping document-extraction concept-cards software-design \
	rust fennel go cpp js erlang cobalt design tailwindcss deno biome

collab-framework agent-coordination code-auditing code-review contribution-style engineering-methods \
project-management testing work-verification scientific-methods methodology-stewardship laboratory-recordkeeping document-extraction concept-cards software-design \
rust fennel go cpp js erlang \
cobalt design tailwindcss deno biome: check-skill-version-source

## all: build every installable skill zip including the collaboration-framework zip
all: skills collab-framework

## check-skills: validate the description length of every SKILL.md
check-skills:
	@$(CHECK_SKILL) $(ALL_SKILL_FILES)
	@echo ">> all skill descriptions within limit"

## check-skill-version-source: discover and validate every source skill
check-skill-version-source:
	@./scripts/check-skill-versions

## test-skill-versions: exercise the source and package contract with mutation fixtures
test-skill-versions:
	@$(SKILL_PYTHON) -B -m unittest discover -s scripts/tests -p 'test_skill_versions.py'

## check-skill-versions: validate source and freshly built package copies
check-skill-versions: check-skill-version-source all
	@./scripts/check-skill-versions --packages $(INSTALL_ZIPS)

audit-skills:
	@$(SKILL_TOOLS) audit $(ALL_SKILL_FILES) $(SKILL_AUDIT_ARGS)

audit-live-skills:
	@$(SKILL_TOOLS) live $(SKILL_AUDIT_ARGS)

prepare-skill-rewrites:
	@$(SKILL_TOOLS) prepare $(ALL_SKILL_FILES) --output-dir "$(SKILL_REWRITE_DIR)" $(SKILL_AUDIT_ARGS)

test-skill-tools:
	@$(SKILL_PYTHON) -m unittest discover -s tests -p 'test_skill_descriptions.py' -v

## check-package-paths: build all zips and validate versions and package-context Markdown paths
check-package-paths: check-skill-versions
	@./scripts/check-package-paths --exceptions "$(PACKAGE_PATH_EXCEPTIONS)" $(INSTALL_ZIPS)

## print-skill-zips: list the skill zip paths managed by this Makefile
print-skill-zips:
	@printf '%s\n' $(INSTALL_ZIPS)

test-skill-install:
	@$(SKILL_PYTHON) -m unittest discover -s tests -p 'test_skill_install.py' -v

## install: choose a destination before building or replacing installed skills
install:
	@install_dir=$$(bash scripts/resolve-skill-install-dir "$(INSTALL_DIR)" "$(origin INSTALL_DIR)") && \
		$(MAKE) INSTALL_DIR="$$install_dir" _install-skills

# Keep build, directory creation, removal and extraction ordered even with -j.
# INSTALL_DIR is a shell value, not a Make target: profile paths can contain spaces.
_install-skills: all
	@set -eu; \
	for zip in $(INSTALL_ZIPS); do \
		if [ ! -f "$$zip" ]; then \
			echo "ERROR: missing zip: $$zip" >&2; exit 1; \
		fi; \
		unzip -tqq "$$zip"; \
	done; \
	mkdir -p "$(INSTALL_DIR)"; \
	echo ">> installing skill zips into $(INSTALL_DIR)"; \
	for skill in $(INSTALL_SKILLS); do \
		rm -rf "$(INSTALL_DIR)/$$skill"; \
	done; \
	for zip in $(INSTALL_ZIPS); do \
		unzip -o -q "$$zip" -d "$(INSTALL_DIR)"; \
	done; \
	echo ">> installed skills into $(INSTALL_DIR)"

## uninstall: remove installed skills from $(INSTALL_DIR)
uninstall:
	@echo ">> uninstalling skills from $(INSTALL_DIR)"
	@for skill in $(INSTALL_SKILLS); do \
		rm -rf "$(INSTALL_DIR)/$$skill"; \
	done
	@echo ">> uninstalled skills from $(INSTALL_DIR)"

## clean: remove the staging dir and generated zips
clean:
	@rm -rf "$(BUILD)" "$(ZIP_OUTPUT_DIR)"
	@rmdir target 2>/dev/null || true
	@echo ">> cleaned build/ and generated zips in $(ZIP_OUTPUT_DIR)"

ccdp:
	@cd protocols/ccdp && make

ccdp-package-clean:
	@rm -rf "$(CCDP_STAGE)"

ccdp-package: ccdp-package-clean
	@echo ">> checking CCDP assembled spec freshness"
	@tmp=$$(mktemp /private/tmp/ccdp-package-freshness.XXXXXX); \
	$(MAKE) -C protocols/ccdp ccdp-rfc OUTPUT="$$tmp"; \
	if ! cmp -s "protocols/ccdp/composite-cognition-dispatch-protocol.md" "$$tmp"; then \
		echo "ERROR: protocols/ccdp/composite-cognition-dispatch-protocol.md is stale" >&2; \
		echo "Run 'make -C protocols/ccdp ccdp-rfc' and commit the generated refresh." >&2; \
		rm -f "$$tmp"; \
		exit 1; \
	fi; \
	rm -f "$$tmp"
	@echo ">> staging $(CCDP_NAME) package"
	@mkdir -p "$(CCDP_STAGE)"
	@cp protocols/ccdp/composite-cognition-dispatch-protocol.md "$(CCDP_STAGE)/"
	@cp -R protocols/ccdp/src "$(CCDP_STAGE)/src"
	@cp -R protocols/ccdp/json "$(CCDP_STAGE)/json"
	@cp -R protocols/ccdp/visual-guide "$(CCDP_STAGE)/visual-guide"
	@cp -R protocols/ccdp/templates "$(CCDP_STAGE)/templates"
	@mkdir -p "$(CCDP_STAGE)/tools/ccdp-assembler"
	@cp protocols/ccdp/tools/ccdp-assembler/Cargo.toml "$(CCDP_STAGE)/tools/ccdp-assembler/"
	@cp protocols/ccdp/tools/ccdp-assembler/Cargo.lock "$(CCDP_STAGE)/tools/ccdp-assembler/"
	@cp -R protocols/ccdp/tools/ccdp-assembler/src "$(CCDP_STAGE)/tools/ccdp-assembler/src"
	@cp protocols/ccdp/Makefile "$(CCDP_STAGE)/Makefile"
	@cp protocols/ccdp/README.md "$(CCDP_STAGE)/README.md"
	@find "$(CCDP_STAGE)" -name '.DS_Store' -delete
	@echo ">> writing $(CCDP_ZIP)"
	@mkdir -p "$(ZIP_OUTPUT_DIR)"
	@rm -f "$(CCDP_ZIP)"
	@cd "$(BUILD)" && zip -r -q -X "../$(CCDP_ZIP)" "$(CCDP_NAME)"
	@echo ">> contents:"
	@unzip -l "$(CCDP_ZIP)"
	@rm -rf "$(CCDP_STAGE)"
	@rmdir "$(BUILD)" 2>/dev/null || true
	@echo ">> done: $(CCDP_ZIP)"

check-ccdp-package: ccdp-package
	@./scripts/check-ccdp-package "$(CCDP_ZIP)"
