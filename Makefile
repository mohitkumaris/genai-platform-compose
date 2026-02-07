.PHONY: help up up-ml up-anomaly up-all down build logs ps clean health

# Default target
help:
	@echo "GenAI Platform - Docker Compose Commands"
	@echo ""
	@echo "Usage: make [target]"
	@echo ""
	@echo "Core Operations:"
	@echo "  up          Start core services (frontend, orchestrator, memory, rag, llmops)"
	@echo "  down        Stop all services"
	@echo "  logs        Follow logs from all services"
	@echo "  ps          Show running services"
	@echo "  health      Check health of all services"
	@echo ""
	@echo "Optional Services:"
	@echo "  up-ml       Start with ML service"
	@echo "  up-anomaly  Start with Anomaly service"
	@echo "  up-all      Start all services (core + ml + anomaly)"
	@echo ""
	@echo "Build & Clean:"
	@echo "  build       Build all Docker images"
	@echo "  clean       Stop services and remove volumes"
	@echo ""

# =============================================================================
# Core Operations
# =============================================================================

# Start core services
up:
	docker compose up -d
	@echo ""
	@echo "✓ Core services started"
	@echo "  Frontend:     http://localhost:3000"
	@echo "  Orchestrator: http://localhost:8000"
	@echo "  Memory:       http://localhost:8001"
	@echo "  RAG:          http://localhost:8002"
	@echo "  LLMOps:       http://localhost:8100"

# Stop all services
down:
	docker compose --profile all down
	@echo "✓ All services stopped"

# Follow logs
logs:
	docker compose --profile all logs -f

# Show running services
ps:
	docker compose --profile all ps

# Health check
health:
	@echo "Checking service health..."
	@echo ""
	@echo "Frontend:     $$(curl -s -o /dev/null -w '%{http_code}' http://localhost:3000 2>/dev/null || echo 'DOWN')"
	@echo "Orchestrator: $$(curl -s -o /dev/null -w '%{http_code}' http://localhost:8000/health 2>/dev/null || echo 'DOWN')"
	@echo "Memory:       $$(curl -s -o /dev/null -w '%{http_code}' http://localhost:8001/health 2>/dev/null || echo 'DOWN')"
	@echo "RAG:          $$(curl -s -o /dev/null -w '%{http_code}' http://localhost:8002/health 2>/dev/null || echo 'DOWN')"
	@echo "LLMOps:       $$(curl -s -o /dev/null -w '%{http_code}' http://localhost:8100/health 2>/dev/null || echo 'DOWN')"
	@echo "ML:           $$(curl -s -o /dev/null -w '%{http_code}' http://localhost:8200/health 2>/dev/null || echo 'DOWN')"
	@echo "Anomaly:      $$(curl -s -o /dev/null -w '%{http_code}' http://localhost:8300/health 2>/dev/null || echo 'DOWN')"

# =============================================================================
# Optional Services
# =============================================================================

# Start with ML service
up-ml:
	docker compose --profile ml up -d
	@echo ""
	@echo "✓ Core + ML services started"
	@echo "  ML Service: http://localhost:8200"

# Start with Anomaly service
up-anomaly:
	docker compose --profile anomaly up -d
	@echo ""
	@echo "✓ Core + Anomaly services started"
	@echo "  Anomaly Service: http://localhost:8300"

# Start all services
up-all:
	docker compose --profile all up -d
	@echo ""
	@echo "✓ All services started (core + ml + anomaly)"

# =============================================================================
# Build & Clean
# =============================================================================

# Build all images
build:
	docker compose --profile all build
	@echo "✓ All images built"

# Clean everything
clean:
	docker compose --profile all down -v --remove-orphans
	@echo "✓ All services stopped and volumes removed"
