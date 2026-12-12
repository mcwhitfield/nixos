hosts := turvy rpi-0-0 rpi-0-1 rpi-0-2

this:
	make $$(hostname)
all: $(hosts)

$(hosts): %: .update-git-%
	nixos-rebuild \
		--target-host $@ \
		--flake .#$@ \
		--elevate=sudo \
		--ask-elevate-password \
		switch

.update-git-%: .build-%
	git commit; git push || true

.build-%:
	git add .
	nixos-rebuild build --flake .#$(patsubst .build-%,%,$@) --show-trace
