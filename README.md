# GenAI Platform Compose

Docker Compose orchestration for the GenAI platform. This repository provides configurations to run the full platform locally for development and testing.

> **⚠️ IMPORTANT**: This repository is infrastructure glue only. It must NEVER define platform behavior — Docker Compose orchestrates containers, not architecture.

## Quick Start

```bash
# 1. Clone this repo and sibling service repos
cd genai-project
ls
# genai-agent-orchestrator/
# genai-memory-service/
# genai-rag-service/
# genai-llmops-platform/
# genai-frontend/
# genai-ml-service/
# genai-anomaly-service/
# genai-mcp-core/           <-- shared MCP protocol library
# genai-platform-compose/   <-- you are here

# 2. Configure environment
cd genai-platform-compose
cp .env.example .env
# Edit .env with your Azure OpenAI credentials

# 3. Start the platform
make up

# 4. Open the frontend
open http://localhost:3000
```

## Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                     Frontend (3000)                          │
│                           │                                  │
│                           │ ONLY                             │
│                           ▼                                  │
│  ┌─────────────────────────────────────────────────────┐    │
│  │              Orchestrator (8000)                     │    │
│  │                    │    │    │                       │    │
│  │         ┌──────────┴────┴────┴──────────┐            │    │
│  │         ▼          ▼         ▼          │            │    │
│  │     Memory     RAG       LLMOps         │            │    │
│  │     (8001)   (8002)     (8100)          │            │    │
│  └─────────────────────────────────────────────────────┘    │
│                                   ▲                          │
│                          ┌────────┴────────┐                │
│                          │                 │                │
│                    ML (8200)        Anomaly (8300)          │
│                    [optional]        [optional]              │
└─────────────────────────────────────────────────────────────┘
```

## Services

| Service | Port | Profile | Description |
|---------|------|---------|-------------|
| `frontend` | 3000 | always | React/Vite UI |
| `orchestrator` | 8000 | always | Cognitive core |
| `memory` | 8001 | always | Conversational memory |
| `rag` | 8002 | always | Document retrieval |
| `llmops` | 8100 | always | Observability |
| `ml` | 8200 | `ml` | Prediction service |
| `anomaly` | 8300 | `anomaly` | Anomaly detection |

## ML Service Operations (Profile: ml)

The ML service is an optional component that provides cost, quality, and risk predictions based on LLMOps data.

### 1. Start ML Service
```bash
docker compose --profile ml up -d
```

### 2. Train Models (Offline)
Training is triggered via API and reads historical data from LLMOps.
```bash
# Train all models (Cost, Quality, Risk)
curl -X POST http://localhost:8200/train/all -d '{}'

# Train specific model
curl -X POST http://localhost:8200/train/cost -d '{}'
```

### 3. Get Predictions
Predictions are served in real-time using the latest trained model.
```bash
# Predict Cost
curl -X POST http://localhost:8200/predict/cost \
  -H "Content-Type: application/json" \
  -d '{"agent_name":"general","model":"gpt-4o-mini"}'

# Predict Risk (e.g., for 'free' tier users)
curl -X POST http://localhost:8200/predict/risk \
  -H "Content-Type: application/json" \
  -d '{"agent_name":"general","tier":"free"}'
```

## LLMOps (8100)

The LLMOps platform captures traces, metrics, and logs from the orchestrator.
- **Traces**: `http://localhost:8100/query/traces`
- **Health**: `http://localhost:8100/health`

## Commands

```bash
# Core operations
make up          # Start core services
make down        # Stop all services
make logs        # Follow logs
make ps          # Show running services
make health      # Check health endpoints

# Optional services
make up-ml       # Start with ML service
make up-anomaly  # Start with Anomaly service
make up-all      # Start all services

# Build & clean
make build       # Build all images
make clean       # Stop and remove volumes
```

## Configuration

Copy `.env.example` to `.env` and configure:

| Variable | Required | Description |
|----------|----------|-------------|
| `AZURE_OPENAI_API_KEY` | Yes | Azure OpenAI API key |
| `AZURE_OPENAI_ENDPOINT` | Yes | Azure OpenAI endpoint URL |
| `AZURE_OPENAI_DEPLOYMENT` | Yes | Model deployment name (e.g., gpt-4o-mini) |
| `GENAI_ENFORCEMENT_ENABLED` | No | Master kill switch (default: true) |
| `LLMOPS_ENABLED` | No | Enable LLMOps integration (default: true) |
| `LLMOPS_TIMEOUT_MS` | No | LLMOps timeout in ms (default: 500) |

## Architectural Rules

### Responsibilities (Allowed)

- ✅ Define docker-compose files for local execution
- ✅ Start and stop platform services together
- ✅ Provide sensible defaults for local development
- ✅ Expose ports for local access
- ✅ Define service-to-service networking via Docker DNS
- ✅ Support optional services via profiles

### Non-Responsibilities (Forbidden)

- ❌ NO application logic
- ❌ NO business rules
- ❌ NO routing logic
- ❌ NO retries or fallbacks
- ❌ NO data transformation
- ❌ NO execution flow changes
- ❌ NO observability logic
- ❌ NO ML or anomaly scheduling

## Internal Dependencies

> [!CAUTION]
> **Internal platform repositories are NEVER installed via PyPI.**
> They are installed via local filesystem paths with explicit Docker contexts.
> **If pip attempts to fetch an internal repo by name, STOP.**

### Internal Repositories

| Repository | Type | MCP Dependency |
|------------|------|----------------|
| `genai-mcp-core` | Shared library | N/A (is the MCP library) |
| `genai-agent-orchestrator` | Service | No (has own local mcp/) |
| `genai-rag-service` | Service | **Yes** (uses genai-mcp-core) |
| `genai-memory-service` | Service | No |
| `genai-llmops-platform` | Service | No |
| `genai-ml-service` | Service | No |
| `genai-anomaly-service` | Service | No |

### Docker Build Pattern for Internal Dependencies

```dockerfile
# 1. Docker context must be platform root (..) to access sibling repos
# docker-compose.yml:
#   build:
#     context: ..
#     dockerfile: genai-platform-compose/dockerfiles/Dockerfile.rag

# 2. Copy internal dependency from sibling directory
COPY genai-mcp-core /deps/genai-mcp-core

# 3. Install from local path (NOT from PyPI)
RUN pip install --no-cache-dir /deps/genai-mcp-core
```

### Rules

- ❌ **NEVER** add internal repos to `dependencies` in pyproject.toml
- ❌ **NEVER** `pip install genai-mcp-core` (or any genai-* package)
- ✅ **ALWAYS** install internal repos via local path in Docker
- ✅ **ALWAYS** use platform root as Docker build context when internal deps needed
- ✅ For local dev: `pip install -e ../genai-mcp-core`

## Directory Structure

```
genai-platform-compose/
├── docker-compose.yml      # Main compose file
├── dockerfiles/
│   ├── Dockerfile.orchestrator
│   ├── Dockerfile.memory
│   ├── Dockerfile.rag
│   ├── Dockerfile.llmops
│   ├── Dockerfile.frontend
│   ├── Dockerfile.ml
│   └── Dockerfile.anomaly
├── .env.example            # Environment template
├── Makefile                # Convenience commands
└── README.md               # This file
```

## License

MIT
