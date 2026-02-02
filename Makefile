.PHONY: all build run stop test sync-upstream logs

all: build

build: ## Build docker images
	@echo "Building with Docker Compose..."
	docker compose build

run: ## Run all services in detached mode
	@echo "Starting services..."
	docker compose up -d

stop: ## Stop all services
	@echo "Stopping services..."
	docker compose down

restart: stop run ## Restart all services

logs: ## Follow logs
	docker compose logs -f

test: ## Run tests for backend and frontend
	@echo "Running backend tests..."
	cd backend && make test-go
	@echo "Running frontend tests..."
	cd frontend && yarn test

sync-upstream: ## Fetch updates from official Grafana repository
	@./scripts/sync_upstream.sh

help: ## Display this help screen
	@grep -h -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-30s\033[0m %s\n", $$1, $$2}'
