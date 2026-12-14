# https://stackoverflow.com/a/30176470
.DEFAULT_GOAL := default

# Mark targets that don't create files as .PHONY so Make will always run them
.PHONY: \
	default \
	addall \
	rebuild-once \
	\
	trigger-rebuild \
	\
	flake-update-nixos-unstable \
	flake-update-nixvim \
	\
	rebuild-nixos/generic \
	rebuild-nixos/impure \
	rebuild-nixos/a3 \
	rebuild-nixos/a3-user \
	\
	verbose \
	debug \
	rebuild \
	rebuild-watch \
	rebuild-loop \
	\
	build \
	test-build

NIX_EXTRA_FLAGS := --extra-experimental-features flakes --extra-experimental-features nix-command

# Use full nix path so targets work even when nix is not in PATH (e.g. after reboot/migration)
NIX_BIN := /nix/var/nix/profiles/default/bin/nix
NIX := $(shell command -v nix 2>/dev/null || echo $(NIX_BIN))
NIXOS_REBUILD := $(shell command -v nixos-rebuild 2>/dev/null || echo $(NIX_BIN) run $(NIX_EXTRA_FLAGS) nixpkgs\#nixos-rebuild --)
REBUILD := $(shell command -v rebuild 2>/dev/null || echo $(NIX_BIN) run $(NIX_EXTRA_FLAGS) .\#rebuild --)

# Common flags for rebuild commands
# VERBOSE=1: --verbose, DEBUG=1: -vvvvv --print-build-logs
COMMON_REBUILD_FLAGS := -L --flake .
ifdef VERBOSE
COMMON_REBUILD_FLAGS += --verbose
endif
ifdef DEBUG
COMMON_REBUILD_FLAGS += -vvvvv --print-build-logs
endif

default: rebuild-nixos/generic

verbose:
	@$(MAKE) VERBOSE=1

debug:
	@$(MAKE) DEBUG=1

addall:
	git add -A

# One-time rebuild and exit terminal
rebuild-once:
	@$(MAKE) rebuild-nixos/generic && exit

# FIXME:
# ```console
# filesystem error: in create_hard_link: File exists
# ["/nix/store/.links/04sbnlzwypkihxv6ah7yzb5673c7zdwrj93rxiz2f3xn5wkq56vl"]
# ["/nix/store/.tmp-link-6248-1531891506"] error: some substitutes for the
#   outputs of derivation
#   '/nix/store/dckqp5p9gxswfh3k9hpywhw1n311nw20-vscode-extension-ms-vscode-makefile-tools-0.6.0.drv'
#   failed (usually happens due to networking issues); try '--fallback' to build
#   derivation from source copying path
#   '/nix/store/p3l68bkq6181njhrkspk3gpkkipxdy4i-python3.12-mypy-extensions-1.0.0'
#   from 'https://cache.nixos.org'...
# ```
trigger-rebuild:
	while true; do touch .trigger-rebuild && sleep 1; done

flake-update-nixos-unstable:
	inputs="nixpkgs-nixos-unstable home-manager-nixos-unstable nixvim-nixos-unstable plasma-manager-nixos-unstable sops-nix-nixos-unstable nur-nixos-unstable"; \
	for input in $$inputs; do \
		$(NIX) flake update ${NIX_EXTRA_FLAGS} --commit-lock-file $$input; \
	done

flake-update-nixvim:
	inputs="nixvim-nixos-unstable"; \
	for input in $$inputs; do \
		$(NIX) flake update ${NIX_EXTRA_FLAGS} --commit-lock-file $$input; \
	done

# Build and test targets for current machine
# Run with --impure + NIXPKGS_ALLOW_UNFREE=1 to match the auto-rebuild loop
# (rebuild's main.py in the tools repo sets these), so manual builds reproduce loop env.
HOSTNAME := $(shell hostname)
build: addall
	NIXPKGS_ALLOW_UNFREE=1 $(NIX) build --impure .#nixosConfigurations.${HOSTNAME}.config.system.build.toplevel ${NIX_EXTRA_FLAGS}

test-build:
	NIXPKGS_ALLOW_UNFREE=1 $(NIX) build --impure .#nixosConfigurations.${HOSTNAME}.config.system.build.toplevel --dry-run ${NIX_EXTRA_FLAGS}

# NixOS rebuild targets
rebuild-nixos/generic: addall
	sudo -H -E $(NIXOS_REBUILD) switch $(COMMON_REBUILD_FLAGS)

rebuild-nixos/impure: addall
	sudo -H -E $(NIXOS_REBUILD) switch --impure $(COMMON_REBUILD_FLAGS)

rebuild-nixos/a3:
	sudo $(NIXOS_REBUILD) switch $(COMMON_REBUILD_FLAGS) --build-host a3

rebuild-nixos/a3-user:
	$(NIXOS_REBUILD) switch $(COMMON_REBUILD_FLAGS) --build-host a3 --sudo

# Simple rebuild via CLI tool (quiet output, notifications)
rebuild:
	@$(REBUILD) $(CURDIR)

# Watch for file changes, plus periodic loop rebuild with sudo refresh
rebuild-watch:
	@$(REBUILD) watch $(CURDIR)

# Loop rebuild with sudo refresh (timer only, no file watching)
rebuild-loop:
	@$(REBUILD) watch --no-watch $(CURDIR)
