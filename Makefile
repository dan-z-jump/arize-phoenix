.PHONY: build up down restart logs ps sh venv install serve clean

# Container engine (docker or podman)
ENGINE ?= docker
COMPOSE = $(ENGINE) compose

build:
	$(COMPOSE) build --pull --no-cache

up:
	$(COMPOSE) up -d --build

down:
	$(COMPOSE) down

restart:
	$(COMPOSE) down && $(COMPOSE) up -d --build

logs:
	$(COMPOSE) logs -f --tail=200

ps:
	$(COMPOSE) ps

sh:
	$(COMPOSE) exec phoenix bash || $(COMPOSE) run --rm phoenix bash

# --- Local (non-Docker) helpers ---
venv:
	python3 -m venv .venv
	. .venv/bin/activate && pip install --upgrade pip

install: venv
	. .venv/bin/activate && pip install arize-phoenix

serve:
	. .venv/bin/activate && phoenix serve --host 0.0.0.0

clean:
	rm -rf .venv workspace __pycache__
