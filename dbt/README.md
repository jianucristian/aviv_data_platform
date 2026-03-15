# Data Platform — dbt Project

## Overview

This dbt project transforms raw real estate data (property listings and sales leads)
into trusted, business-ready datasets. It implements a staging → intermediate → marts
architecture following dbt best practices.

### Layer Architecture

| Layer | dbt Concept | Schema | Purpose |
| --- | --- | --- | --- |
| **RAW** | `source` (sources.yml) | `raw` | References raw tables loaded via COPY INTO / Snowpipe |
| **STAGING** | `stg_*` models | `stage` | Clean, cast, normalize |
| **INTERMEDIATE** | `int_*` models | `stage` | Deduplication, filtering (building blocks) |
| **MARTS** | `fct_*` models | `manufactured` | Business-ready metrics and analytics |

### DAG (model dependency graph)

``` plain
sources (raw.leads, raw.listings)
  ├── stg_leads
  └── stg_listings
        ├── int_listings_deduplicated  (table — dedup snapshot)
        │     └── int_active_listings  (7-day filter)
        │           ├── fct_leads_per_listing        ← key metric (+ stg_leads)
        │           │     ├── fct_high_conversion_regions
        │           │     └── fct_underperforming_listings
        │           └── fct_marketing_spend_optimization (+ stg_leads)
        ├── fct_high_volatility_listings   (reads stg_listings directly)
        └── fct_listing_price_history      (reads stg_listings directly)
```

### Key Business Metric: `fct_leads_per_listing`

Calculates **Leads per Active Listing** by property type and region — the primary
metric for evaluating market demand vs supply at SeLoger.

### Business Value Models

| Model | Insight |
| --- | --- |
| `fct_high_conversion_regions` | Where demand outstrips supply — prioritize agent onboarding and marketing |
| `fct_underperforming_listings` | Regions/types with low lead engagement — trigger pricing or content review |
| `fct_marketing_spend_optimization` | Paid vs organic lead mix — reallocate budget to high-organic regions |
| `fct_high_volatility_listings` | Listings with erratic pricing — flag for agent review or fraud detection |
| `fct_listing_price_history` | SCD Type 2 style price tracking — enables time-series analysis |

## dbt Tests

| # | Test | Column | Risk Addressed |
| --- | ------ | -------- | ---------------- |
| 1 | `unique` | `stg_leads.contact_id` | Duplicate leads inflate conversion metrics (leads_per_active_listing) and skew marketing ROI. Flags double-loads or missing dedup in ingestion. |
| 2 | `relationships` | `int_active_listings.listing_id → stg_leads.listing_id` | Orphaned data between listings and leads would break downstream joins and cause silent data loss in fct_leads_per_listing. |
| 3 | `accepted_values` | `stg_leads.contact_source ∈ [organic, paid, partner]` | The marketing_spend_optimization mart pivots on this column. An unexpected value would be silently excluded from paid/organic counts, leading to incorrect budget allocation. |

Additional `not_null` tests on all critical columns and `unique` on `int_listings_deduplicated.listing_id`.

## Design Decisions & Trade-offs

### Materialization Strategy (Performance vs Cost)

| Model | Materialization | Why |
| --- | --- | --- |
| `stg_*` | view | Lightweight, always current, low storage cost. Acceptable because raw tables are small. |
| `int_listings_deduplicated` | **table** | Multiple downstream models depend on it. The ROW_NUMBER() dedup is expensive to recompute — materializing as a table avoids redundant scans. |
| `int_active_listings` | view | Simple filter on a materialized table — negligible cost. |
| `fct_*` | view | Final consumption layer. Views keep them always fresh. For high-query-volume production, switch to `table` or `incremental`. |

### Real-World Considerations

**Schema drift** — New fields (e.g., `furnished_flag`) can be added to raw tables and
staging models without breaking downstream. dbt models select explicit columns, so
unknown fields are safely ignored. To propagate a new field: add it to `stg_listings`,
then to any marts that need it. dbt's `--warn-unused-columns` and CI tests catch drift.

**Slowly changing attributes** — Property prices and regions change over time. The staging
layer preserves full history (one row per update). `int_listings_deduplicated` snapshots
the latest state (SCD Type 1), while `fct_listing_price_history` implements SCD Type 2
with `valid_from`/`valid_to` windows and percent-change tracking.

**Late-arriving leads** — Leads may arrive hours or days after the listing update. Because
`fct_leads_per_listing` joins `stg_leads` (all leads) against `int_active_listings`
(7-day updated window), a late lead is still matched as long as its listing exists.
For extreme late arrivals, the staging layer retains all history, so a full-refresh
`dbt run` recomputes metrics correctly. In production, an incremental model with a
look-back window (e.g., `WHERE contact_timestamp >= dateadd(day, -3, current_date())`)
would handle this efficiently at scale.

**Data contracts** — Upstream systems should enforce at minimum:
- `listing_id` and `contact_id` must be non-null and numeric
- `contact_source` must be one of the allowed enum values
- `contact_timestamp` and `updated_at` must be valid ISO 8601 timestamps
- No duplicate `contact_id` within a single delivery batch
The `accepted_values` and `not_null` dbt tests serve as a safety net if contracts fail.

**Performance at scale** — With millions of listings, switch `int_listings_deduplicated`
to an incremental model with a merge strategy keyed on `listing_id`. Mart models that
are queried frequently (e.g., `fct_leads_per_listing`) should be materialized as tables
with scheduled `dbt run` in orchestration (Airflow, dbt Cloud, Snowflake tasks).
