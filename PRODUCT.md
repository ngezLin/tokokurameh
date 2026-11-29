# Product

<!-- impeccable:product-schema 1 -->

## Platform

web

## Users

Store staff and administrators manage inventory and transactions. Customers browse building materials and contact the store.

## Product Purpose

Tokoku Rameh provides the staff web POS, mobile POS, and API for UD. Klampis Depo, a building-materials store. The public Klampis Depo landing page is maintained separately.

## Operating Context

Staff use authenticated, role-restricted web and mobile POS tools for inventory and transactions. Customers use the public landing page maintained in the separate Klampis Depo repository.

## Capabilities and Constraints

- Existing backend API endpoints, authentication, and role permissions must remain compatible.
- Preserve inventory operations and transaction receipts.
- Existing web POS routes include `/login`, `/unauthorized`, `/dashboard`, `/items`, `/logs`, `/audit`, `/history`, and `/subscription`. Deprecated `/cash-sessions`, `/po-bills`, and `/attendance` routes redirect to `/dashboard`.

## Brand Commitments

- The web and mobile POS are for staff and use the Tokoku Rameh identity.
- Retain the established red brand color and green success/status cues.
- Keep communication practical, honest, and direct.

## Evidence on Hand

- Web POS implementation is in `app/web`.
- The public Klampis Depo landing page is in https://github.com/ngezLin/klampisdepo.
- API implementation is in `app/api` and mobile implementation is in `app/mobile`.

## Product Principles

- Preserve existing staff and customer workflows during framework migration.
- Respect API and role-based access boundaries.
- Present store and inventory information clearly for day-to-day operations.
