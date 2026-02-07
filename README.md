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
| `AZURE_OPENAI_DEPLOYMENT_NAME` | Yes | Model deployment name |
| `GENAI_ENFORCEMENT_ENABLED` | No | Master kill switch (default: true) |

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
