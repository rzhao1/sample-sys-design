# Conviction Space — CIO Dashboard Spec

This bundle contains **ViewModels, sample JSON, API contracts (OpenAPI), Repo interfaces, and DB DDL + indexes** aligned to the CIO Dashboard UI tabs (Overview, Risk Matrix, Allocation, Performance, MLflow, Pod Monitor, Health).

## Structure
- `ui/` — uploaded wireframe HTML
- `api/openapi.yaml` — REST API contract
- `vm/` — TypeScript ViewModel interfaces
- `examples/` — Sample JSON payloads for key endpoints
- `repos/interfaces.ts` — Repository (data access) interfaces (Service ↔ Data boundary)
- `db/schema.sql` — OLTP + OLAP tables and indexes (incl. SCD2/as-of and event logs)

## Notes
- Time is ISO8601 (UTC). Use `asOf` for point-in-time (as-of) reads.
- Pagination is **keyset (cursor)**: API returns `{ items, next }`; pass `cursor` to continue.
- Writes require `Idempotency-Key` for deduplication (幂等).
- Monetary/ratio maths use fixed-point numeric types; avoid float.
