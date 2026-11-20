---
name: go-backend
description: Implement and review Go backend changes using Gin, GORM, MySQL, Redis, gRPC, JWT, and Docker while preserving API, transaction, cache, and error contracts.
---

# Go backend workflow

Use this workflow when the repository contains Go services or the task touches Gin handlers, GORM models, MySQL, Redis, gRPC, JWT, or service configuration.

## Procedure

1. Locate the HTTP or gRPC entry point, route registration, handler, service, repository, model, migration, and test layers.
2. Trace request validation, authorization, transaction boundaries, persistence, cache reads and writes, and response serialization.
3. Check whether the change affects API compatibility, pagination, idempotency, cache invalidation, transaction atomicity, or error mapping.
4. Keep handlers thin; place business rules in services and persistence details in repositories.
5. Use context propagation and explicit timeouts for database, Redis, and downstream calls.
6. Avoid caching partial or unauthorized data. Define cache keys, TTL, invalidation, and failure behavior explicitly.
7. Add handler/service/repository tests at the narrowest useful layer and an integration test when the boundary changes.
8. Run `go test ./...`, formatting, vetting, and project-specific checks when available.

## Review checklist

- request schema and validation;
- authentication and authorization;
- SQL injection and unsafe query construction;
- transaction rollback paths;
- N+1 queries and missing indexes;
- Redis serialization, TTL, and invalidation;
- stable error codes and HTTP/gRPC status mapping;
- race conditions and goroutine cleanup;
- configuration and secret handling.
