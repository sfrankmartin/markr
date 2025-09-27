# Markr - Test Results Management API

***Please note:** this application is a coding exercise and is not designed for public consumption* 😊

A Ruby on Rails API application for ingesting and aggregating multiple choice question (MCQ) test results, with endpoints to import test result data from XML files and retrieve statistical aggregates of test performance.

## Features

- **XML Import**: Import MCQ test results from XML files with custom `text/xml+markr` content type
- **Data Aggregation**: Calculate statistical measures (mean, min, max, percentiles) for test results
- **Duplicate Handling**: Smart handling of duplicate submissions, keeping the highest scores

## Tech Stack

- **Ruby**: 3.x
- **Rails**: 8.0.3 (API-only)
- **Database**: PostgreSQL 17
- **Testing**: RSpec

## Getting Started

### Prerequisites

- Docker and Docker Compose
- Ruby 3.x (if running locally)
- PostgreSQL (if running locally)

### Quick Start with Docker

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd markr
   ```

2. **Start the application**
   ```bash
   docker-compose up --build
   ```

   This will:
   - Start PostgreSQL database on port 5432
   - Build and start the Rails API on port 3001
   - Automatically run database migrations

3. **Verify the application is running**
   ```bash
   curl http://localhost:3001/up
   ```

## API Endpoints

### Import Test Results

Import MCQ test results from XML data.

**Endpoint**: `POST /import`
**Content-Type**: `text/xml+markr`

**XML Format**:
```xml
<mcq-test-results>
  <mcq-test-result scanned-on="2017-12-04T12:12:10+11:00">
    <first-name>Jane</first-name>
    <last-name>Austen</last-name>
    <student-number>521585128</student-number>
    <test-id>1234</test-id>
    <summary-marks available="20" obtained="13" />
  </mcq-test-result>
</mcq-test-results>
```

**Example**:
```bash
# Assuming xml data in ./test_results.xml
curl -X POST http://localhost:3001/import \
  -H "Content-Type: text/xml+markr" \
  -d @test_results.xml
```

**Response**:
```json
{
  "ingested": 1
}
```

### Get Test Aggregates

Retrieve statistical aggregates for a specific test.

**Endpoint**: `GET /results/:test_id/aggregate`

**Example**:
```bash
curl http://localhost:3001/results/1234/aggregate
```

**Response**:
```json
{
  "mean": 65.0,
  "min": 65.0,
  "max": 65.0,
  "p25": 65.0,
  "p50": 65.0,
  "p75": 65.0,
  "count": 1
}
```

## Data Model

### Decisions
- Two models: `TestRecord` for each unique test and `Submission` for an individual test submission by a student
- Use fresh IDs in database, keep XML `<test-id>` as `TestRecord.external_id` and `Submission.test_external_id` respectively

### TestRecord
- Represents a unique test identified by `external_id`
- Tracks the maximum available score across all submissions at `.available_max`
- Has many submissions

### Submission
- Individual student's submission for a test
- Stores student number, obtained score, available score, and scan timestamp
- Automatically handles duplicates by keeping the highest scores

## Key Features

### Smart Duplicate Handling
When the same student submits multiple times for the same test:
- **Obtained score**: Keeps the highest score
- **Available score**: Keeps the highest available score
- **Scanned timestamp**: Keeps the most recent scan time

### Statistical Calculations
The aggregate endpoint calculates:
- **Mean**: Average percentage score
- **Min/Max**: Lowest and highest percentage scores
- **Percentiles**: 25th, 50th (median), and 75th percentiles
- **Count**: Total number of submissions

All percentages are calculated relative to the test's maximum available score and rounded to 2 decimal places, using **discrete** percentiles.

## Testing

Run the test suite:

```bash
# With Docker
docker-compose exec api bundle exec rspec

# Locally
bundle exec rspec
```

## Developer notes

### Aggregate efficiency

The app calculates percentiles and solves duplicate field conflicts in Ruby. This will likely become too slow at scale.

If the decision is made to commit to Postgres in production, there is an opportunity to perform the calculations directly in the DB call with custom SQL for a significantly more performant solution.

### TestRecord.available_max logic

The implementation relies on the (given) assumption that a crumpled submission paper will always lead to either an exact or lower `.available` score.

This app is not resilient to a crumpled submission leading to an incorrectly higher `.available` score: in that case, the current implementation would wrongly raise the available score for all sibling submissions when calculating aggregates.

