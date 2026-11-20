---
name: container-stack
description: Implement and review Docker, Docker Compose, Nginx, volumes, networking, and service deployment changes with reproducible local verification.
---

# Container and deployment workflow

Use this workflow when a task changes Dockerfiles, Compose services, Nginx routing, volumes, environment variables, ports, or deployment scripts.

## Procedure

1. Map services, images, build contexts, networks, volumes, health checks, ports, and dependency ordering.
2. Separate build-time arguments from runtime environment variables and keep secrets out of images and committed files.
3. Check volume ownership, persistence, mount paths, and whether a migration or seed step is idempotent.
4. Check Nginx upstream names, internal ports, headers, timeouts, static assets, and WebSocket or gRPC requirements.
5. Prefer health checks and explicit readiness over sleep-based startup ordering.
6. Validate the changed configuration with the project’s Docker and Nginx commands.
7. Start the smallest relevant Compose subset, inspect logs, exercise the endpoint, and tear it down cleanly.
8. Report host requirements, migration impact, persistent-data implications, and rollback steps.

## Safety rules

- Never put credentials in Dockerfiles or Compose committed defaults.
- Do not delete volumes during ordinary verification.
- Do not change production tags or public ports without an explicit request.
- Keep development and production configuration differences visible.
