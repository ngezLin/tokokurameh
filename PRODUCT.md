# Product

<!-- impeccable:product-schema 1 -->

## Platform

web

## Users

Store staff and administrators manage inventory and transactions. Customers browse building materials and contact the store.

## Product Purpose

Tokoku Rameh supports the public storefront and the staff workflows of UD. Klampis Depo, a building-materials store.

## Operating Context

Staff use authenticated, role-restricted screens for the dashboard, item inventory, stock movement logs, transaction history, and owner subscription management. Customers use the public storefront.

## Capabilities and Constraints

- Existing backend API endpoints, authentication, and role permissions must remain compatible.
- Preserve inventory operations and transaction receipts.
- Existing routes include `/`, `/login`, `/unauthorized`, `/dashboard`, `/items`, `/logs`, `/audit`, `/history`, and `/subscription`. Deprecated `/cash-sessions`, `/po-bills`, and `/attendance` routes redirect to `/dashboard`.

## Brand Commitments

- Use the UD. Klampis Depo / Tokoku Rameh identity and Indonesian content.
- Retain the established red brand color and green success/status cues.
- The store is located at Jl. Klampis Harapan No. G-168, Sukolilo, Surabaya.
- Keep communication practical, honest, and direct.

## Evidence on Hand

- Existing route, page, service, and component implementations are in `app/web/src`.
- Existing API service implementations and their configured endpoints are in `app/web/src/services`.
- Existing brand and visual guidance is in `app/web/DESIGN.md`.

## Product Principles

- Preserve existing staff and customer workflows during framework migration.
- Respect API and role-based access boundaries.
- Present store and inventory information clearly for day-to-day operations.
