.PHONY: help setup start stop build test smoke lint validate terraform-init terraform-fmt terraform-validate clean

COMPOSE := docker compose

help:
	@echo "Targets disponíveis:"
	@echo "  setup    Valida Docker Compose e o arquivo .env"
	@echo "  start    Constrói e inicia o ambiente local"
	@echo "  stop     Para o ambiente preservando volumes"
	@echo "  build    Constrói as imagens locais"
	@echo "  test     Executa validações Python e Go nos containers"
	@echo "  smoke    Executa os smoke tests locais"
	@echo "  lint     Executa compileall e go vet"
	@echo "  validate Valida Compose e whitespace do diff"
	@echo "  terraform-init     Baixa providers sem configurar backend remoto"
	@echo "  terraform-fmt      Verifica a formatação Terraform"
	@echo "  terraform-validate Valida bootstrap, development e production"
	@echo "  clean    Para o ambiente sem remover volumes ou imagens"

setup:
	@test -f .env || (echo "Copie .env.example para .env." && exit 1)
	@$(COMPOSE) config --quiet

start:
	@sh scripts/start-local.sh

stop:
	@sh scripts/stop-local.sh

build:
	@$(COMPOSE) build

test:
	@docker build --target validation \
		-t solidarytech/donation-service:validation \
		-f applications/donation-service/Dockerfile \
		applications/donation-service
	@$(COMPOSE) build ngo-service volunteer-service
	@docker run --rm --env PYTHONPYCACHEPREFIX=/tmp/pycache --entrypoint python \
		solidarytech/ngo-service:local -m compileall -q /app
	@docker run --rm --env PYTHONPYCACHEPREFIX=/tmp/pycache --entrypoint python \
		solidarytech/volunteer-service:local -m compileall -q /app

smoke:
	@sh scripts/smoke-local.sh

lint:
	@docker build --target validation \
		-t solidarytech/donation-service:validation \
		-f applications/donation-service/Dockerfile \
		applications/donation-service
	@docker run --rm --env PYTHONPYCACHEPREFIX=/tmp/pycache --entrypoint python \
		solidarytech/ngo-service:local -m compileall -q /app
	@docker run --rm --env PYTHONPYCACHEPREFIX=/tmp/pycache --entrypoint python \
		solidarytech/volunteer-service:local -m compileall -q /app

validate:
	@$(COMPOSE) config --quiet
	@git diff --check

terraform-init:
	@terraform -chdir=infrastructure/terraform/bootstrap init -backend=false
	@terraform -chdir=infrastructure/terraform/environments/development init -backend=false
	@terraform -chdir=infrastructure/terraform/environments/production init -backend=false

terraform-fmt:
	@terraform fmt -recursive -check infrastructure/terraform

terraform-validate: terraform-fmt
	@terraform -chdir=infrastructure/terraform/bootstrap validate
	@terraform -chdir=infrastructure/terraform/environments/development validate
	@terraform -chdir=infrastructure/terraform/environments/production validate

clean:
	@$(COMPOSE) down
	@echo "Volumes e imagens preservados."
