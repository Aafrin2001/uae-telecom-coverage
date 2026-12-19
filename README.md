# UAE Telecom Coverage: e& vs du (Snowflake)

An end-to-end data pipeline in Snowflake that loads real UAE cell tower data,
cleans it, and compares e& and du network coverage by technology and area.

## Architecture

OpenCelliD CSV (gzip) → Snowflake internal stage → RAW → CLEAN → MART

| Layer | What it holds |
|---|---|
| RAW | File loaded as-is (all text), with source file and load time for lineage |
| CLEAN | Typed with TRY_ functions, labelled, filtered to the UAE, deduplicated, matched to areas |
| MART | Views answering the business questions |

## What I built

- Loaded **25,622** rows with `COPY INTO` from an internal stage
- Cleaned and validated the data: **2 rows removed** (single-sample records just outside the UAE's southern border); **no duplicate towers** found
- Deduplicated on the tower's natural key with `ROW_NUMBER()` + `QUALIFY`
- Matched every tower to its nearest UAE area with `HAVERSINE` (row count verified: 25,620 in, 25,620 out)
- Built 4 mart views and 5 automated PASS/FAIL data quality checks
- Cost and access control: a Snowflake adaptive warehouse that sizes and suspends itself automatically, plus a dedicated project role
## Findings

1. e& has **23,866** reported towers (93.2%) vs du's **1,746** (6.8%).
2. **About 79% of du's reported towers are 4G**, while e&'s are split between 2G (48.9%) and 4G (43.2%).
3. e& is the only operator with reported **5G** towers in this dataset (96).
4. [Finding from AREA_COMPARISON, e.g. the area where du's share is highest]

![Technology by operator](images/technology_by_operator.png)
![e& vs du by area](images/area_comparison.png)

## Limitations

- **OpenCelliD is crowdsourced.** Counts reflect towers reported by phones, not each
  operator's full network, so du is likely under-represented.
- **Areas are approximate.** Towers are matched to the nearest of 11 area centre points
  within 20 km. 28% fall outside every radius ("Other / remote"), and some north Dubai
  towers are counted as Sharjah because the two centres are close.

## Data quality checks

![Data quality checks](images/data_quality.png)

## Next steps

- Automate daily refreshes with a Snowflake Task and stored procedure
- Use polygon boundaries (Snowflake geospatial functions) instead of centre points
- Load from cloud storage with Snowpipe; deploy via GitHub Actions to DEV and PROD
- Model operators, towers and areas as an ontology (Palantir Foundry)

## How to run

Run the files in `sql/` in order (01 → 06) in a Snowflake worksheet.
Download `424.csv.gz` from OpenCelliD (free account) and upload it to the stage in step 02.

## Data source

Cell tower data from [OpenCelliD](https://opencellid.org), licensed CC BY-SA 4.0.
