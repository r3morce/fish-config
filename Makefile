FISH := $(shell which fish 2>/dev/null)

.PHONY: setup deploy install-fish install-plugins set-shell clean help

help:
	@echo "Fish shell setup"
	@echo ""
	@echo "  make setup    Install fish + plugins, deploy config, set default shell"
	@echo "  make deploy   Deploy config only (stow)"
	@echo "  make clean    Remove deployed config (unstow)"
	@echo ""

setup: install-fish deploy install-plugins set-shell
	@echo "Done. Restart your terminal."

install-fish:
ifndef FISH
	@echo "Installing fish..."
	@command -v pacman >/dev/null && sudo pacman -S --noconfirm fish || brew install fish
endif

deploy:
	@rm -rf ~/.config/fish
	@stow -v -t ~ .

install-plugins:
	@fish -c "type -q fisher" 2>/dev/null || fish -c "curl -sL https://raw.githubusercontent.com/jorgebucaran/fisher/main/functions/fisher.fish | source && fisher install jorgebucaran/fisher"
	@fish -c "fisher list | grep -q tide" 2>/dev/null || fish -c "fisher install IlanCosman/tide@v6"

set-shell:
	@if [ "$$SHELL" != "$$(which fish)" ]; then chsh -s "$$(which fish)"; fi

clean:
	@stow -v -t ~ -D .
	@echo "Config unlinked."
