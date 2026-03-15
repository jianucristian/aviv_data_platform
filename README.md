# Overview

- **Purpose**: Centralized data hub for real estate analytics and performance tracking
- **Source Data**: Property listings and sales leads (CSV files)
- **Database Layers**:
  - **RAW**: Ingests source data via Snowflake streams and tasks
  - **STAGE**: Transforms and cleans data for consumption
  - **MANUFACTURED**: Business-ready views and dynamic tables for analytics

## Key Components

### Data Sources

- `leads.csv` - Sales contact data (contact_id, listing_id, source, timestamp)
- `listings.csv` - Property listings (listing_id, type, location, price, agent_id)

### Schemas & Layers

- **raw** - Input stages, streams, tables, and load tasks
- **stage** - Processed tables and propagation tasks
- **manufactured** - analytical views + dynamic tables for reporting

### Key Views

- `vw_active_listings` - Properties updated in last 7 days
- `vw_leads_per_listing` - Lead counts by property type/region
- `vw_marketing_spend_optimization` - Marketing ROI analysis
- `vw_high_conversion_regions` - Regional performance tracking

## Directory Structure

```text
data/              - Source CSV files
Schemas/           - DDL for all schemas and objects
streamlit_app.py   - Snowflake Native Streamlit dashboard
docs/              - Screenshot
```

## Dashboard

![Data Platform Dashboard](docs/dashboard.png)

Snowflake Native Streamlit app with interactive visualization of key metrics and analytics views.

## Architecture & Design Decisions

### Data Ingestion Strategy

Two ingestion patterns are supported depending on latency requirements:

- **COPY INTO** (Batch): Scheduled tasks load data at fixed intervals. Used for cost-optimized, non-critical data where slight delays are acceptable.
- **Snowpipe** (Real-time): Leverages cloud event notifications (Azure Event Grid or AWS S3 events) tied to integration services. Data is automatically ingested as soon as files arrive in cloud storage.

For production setups with Azure, configure an Event Grid notification to trigger Snowpipe, enabling near-real-time data availability with minimal overhead.

### Medallion Layer Design

## RAW Layer

- Stores raw data as-is from cloud storage (Azure/AWS)
- Captures full dataset structure without transformation
- Source files are staged here and should be purged after N days to manage storage costs
- Streams track data changes for downstream processing

## STAGE Layer

- Applies data type casting and basic transformations
- Becomes the canonical source of truth for all downstream analytics
- Only typed, validated data persists here
- Complete history is retained to enable time-series and historical analysis

## MANUFACTURED Layer

- Business-ready views and dynamic tables for analytics
- Dynamic tables create snapshots of the latest state (e.g., `dt_listings`) using deduplication
- Optimized for reporting and dashboard consumption
- Pre-aggregated metrics reduce query latency for analytics

### Productionization & Monitoring

- **Observability**: Implement telemetry logging within Snowflake using query history and task run logs to track pipeline health
- **Error Handling**: Configure task alerts for failures and logging for data quality issues
- **Data Quality**:
  - Schema drift: CREATE OR ALTER statements ensure idempotent deployments—schema changes are applied safely without breaking dependent objects
  - View execution order is enforced through file naming (numbered prefixes) to respect dependency chains during script execution
  - Leverage Snowflake native data quality checks (Enterprise Edition) to maintain full functionality within Snowflake. Define expectations on staging and manufactured tables to detect anomalies, null violations, and validation rule breaches automatically
- **Performance**: Track query execution time and storage costs; optimize expensive views
