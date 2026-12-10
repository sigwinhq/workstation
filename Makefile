.SILENT:
SIGWIN_INFRA_ROOT := vendor/sigwin/infra/resources
include vendor/sigwin/infra/resources/Common/default.mk

vendor/sigwin/infra/resources/Common/default.mk:
	docker run --rm --user '$(shell id -u):$(shell id -g)' --volume '$(shell pwd):/app' --workdir /app composer:2 require sigwin/infra
	rm -f composer.*

start: ## Start workstation services
	git pull
	docker network inspect public >/dev/null 2>&1 || docker network create public
	set --; \
	if [ "$(OS_FAMILY)" = Linux ] && [ ! -f "$$HOME/.cloudflared/config.yaml" ] && [ ! -f "$$HOME/.cloudflared/config.yml" ]; then \
		set -- --scale cloudflared=0; \
	fi; \
	docker compose $(if $(OS_FAMILY),--profile $(OS_FAMILY)) up --detach --remove-orphans "$$@"
