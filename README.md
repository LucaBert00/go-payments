# go-payments

A Go backend for wallet management and payment transfers, built around
double-entry accounting, transactional consistency, and idempotent request
processing.

## Overview

The project explores the core engineering requirements of a payment ledger,
with a focus on accounting integrity, concurrent transfers, and reliable
request handling.

PostgreSQL serves as the source of truth for ledger data, while Redis
supports idempotency through response caching.

## Architecture

| Component | Responsibility |
|-----------|----------------|
| Go | Wallet and payment processing |
| PostgreSQL | Ledger persistence and transactional integrity |
| Redis | Idempotency response caching |
| sqlc | Type-safe database access |
| Docker Compose | Local infrastructure |

## Core Features

### Double-Entry Accounting

The ledger is built around three core entities.

- `accounts` — wallet and ledger accounts
- `transactions` — financial operations
- `entries` — debit and credit records

A deferred PostgreSQL constraint trigger verifies that debits and credits
balance per currency before a transaction commits.

### Idempotent Transfers

Transfer requests support idempotency to handle duplicate submissions and
network retries. Redis caches responses for repeated requests.

### Concurrency Control

Account locks are acquired in a deterministic order to reduce deadlock risk.
Serialization failures are handled through transaction retries.

### Integration Testing

The integration suite runs against a dedicated PostgreSQL database and
covers duplicate requests, serialization retries, and concurrent transfers.

## Technology Stack

| Technology | Purpose |
|------------|---------|
| Go 1.27 | Application runtime |
| PostgreSQL 17 | Relational database |
| Redis | Response caching |
| sqlc | SQL code generation |
| Docker Compose | Development environment |
| Make | Development commands |

## Getting Started

### Prerequisites

- Go 1.27 or later
- Docker and Docker Compose
- Make
- `migrate` and `sqlc` for migration and code generation workflows

### Start Infrastructure

```bash
docker compose up -d
```

### Run Tests

```bash
make test
```

The test workflow prepares the dedicated test database and applies migrations.

### Run the Wallet Service

```bash
make migrate-up
make run-wallet
```

## Development Commands

| Command | Description |
|---------|-------------|
| `make generate` | Regenerate Go database code with sqlc |
| `make test-db` | Prepare and migrate the test database |
| `make migrate-up` | Apply migrations to the local wallet database |
| `make test` | Run the test suite |
| `make run-wallet` | Start the wallet service |

## Engineering Focus

- Accounting invariants enforced at the database level
- Transactional consistency under concurrent workloads
- Retry-safe payment request processing
- Integration tests against a real PostgreSQL instance
