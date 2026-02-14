# StockWise

StockWise is a Phoenix + LiveView inventory planning application for small product-based businesses.

The initial use case is a home-based yarn business with two physical locations:
- STORAGE_UNIT (long-term reserve)
- ATTIC (pick-face / fast order fulfillment)

This project is intentionally built in Elixir + Phoenix LiveView to:
- Practice proper domain modeling
- Learn clean system design
- Implement real-world inventory logic
- Keep business logic in contexts, not LiveViews
- Use Postgres with proper constraints and transactions

---

## Core Domain Model

### Locations
- STORAGE_UNIT (reserve)
- ATTIC (pick-face)

### Bins
Physical storage positions.

Storage unit bins follow:
R#-L#-P# (Rack-Level-Position)
Example: R2-L3-P4

Attic bins represent colour columns.
Each attic bin has:
- capacity_qty (usually 60, some 40)

Each bin belongs to exactly one location.

---

### SKUs
A SKU represents a yarn colour.

Fields:
- sku_code (string, unique)
- display_name (optional)
- supplier (optional, mostly for storage)

---

### Inventory
Inventory tracks quantity of a SKU in a specific bin.

Rules:
- Unique constraint on (bin_id, sku_id)
- qty must be >= 0
- All transfers must be transactional
- Negative inventory is not allowed

---

### Targets

The ATTIC location has stocking targets per SKU.

Rules:
- There is a default target (ex: 40)
- A SKU may override the default
- Target represents desired pick-face quantity
- Capacity is a hard physical limit
- Target must never exceed bin capacity

---

### Transfers (Moves)

A transfer moves inventory between bins.

Fields:
- from_bin_id
- to_bin_id
- sku_id
- qty
- moved_at

Rules:
- Must be wrapped in a DB transaction
- Must verify sufficient qty in source bin
- Must not exceed capacity in destination bin
- Must update inventory levels atomically

---

## MVP Features

### 1. Dashboard
- Count of SKUs under attic target
- Count of SKUs needing reorder
- Total SKUs
- Quick link to Replenishment

---

### 2. Replenish Attic

For each SKU:

- Attic Qty
- Target Qty
- Storage Available
- Suggested Transfer

Suggested Transfer:
min(target - attic_qty, storage_available)

Move button:
- Deduct from storage bins
- Add to assigned attic bin
- Log transfer

---

### 3. Reorder Report

For each SKU:
- Total Qty (attic + storage)
- Reorder threshold (simple static value for MVP)
- Flag if below threshold

---

## Architecture Principles

- Use Phoenix contexts (Inventory context)
- Keep LiveView thin
- Business logic lives in context modules
- Use Ecto constraints where possible
- Use database transactions for transfers
- Avoid putting business logic in controllers or LiveView

---

## Initial Technical Stack

- Phoenix (latest stable)
- LiveView
- Postgres
- Ecto
- No external JS framework
- No API-only mode (server-rendered)

---

## Phase 2 (Not MVP)

- Sales import from Wix CSV
- Days-of-cover forecasting
- Supplier lead times
- QR bin scanning
- Multi-tenant support

---

## Current Scope

This is initially a single-tenant internal tool.

Multi-tenant architecture is NOT required yet.

Focus on:
- Clean domain modeling
- Correct inventory math
- Stability
- Simplicity
