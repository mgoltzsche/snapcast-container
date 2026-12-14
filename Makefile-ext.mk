##@ Interactive Testing

.PHONY: run-compose
run-compose: ## Run docker compose project.
	make SKAFFOLD_OPTS='-t dev'
	docker compose up

##@ Production Deployment

.PHONY: install-snapclient-systemd-system-service
install-snapclient-systemd-system-service: ## Install snapclient systemd system service (rootful, ALSA).
	[ -f /etc/snapclient.env ] || sudo install -m 644 deploy/systemd/snapclient.env /etc/snapclient.env
	sudo install -m 644 deploy/systemd/system/snapclient.service /etc/systemd/system/snapclient.service
	sudo systemctl daemon-reload
	sudo systemctl enable --now snapclient.service
	@echo -e '\033[1mINFO: Please adjust /etc/snapclient.env to your environment!\033[0m'

.PHONY: install-snapclient-systemd-user-service
install-snapclient-systemd-user-service: ## Install snapclient systemd user service (rootless podman, PulseAudio only).
	[ -f "$$HOME/.config/snapclient.env" ] || install -Dm 644 deploy/systemd/snapclient.env $$HOME/.config/snapclient.env
	install -Dm 644 deploy/systemd/user/snapclient.service $$HOME/.config/systemd/user/snapclient.service
	systemctl --user daemon-reload
	systemctl --user enable --now snapclient.service
	loginctl enable-linger $$USER
	@echo -e "\033[1mINFO: Please adjust $$HOME/.config/snapclient.env to your environment! At least set SNAPCLIENT_HOST!\033[0m"
	@id -nG | grep -qw audio || echo -e "\033[1mWARN: $$(id -un) is not in the audio group, so PipeWire will only expose a dummy sink without a login session. Fix it with: sudo usermod -aG audio $$(id -un) && sudo systemctl restart user@$$(id -u).service\033[0m"
