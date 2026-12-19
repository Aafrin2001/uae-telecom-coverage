USE SCHEMA TELECOM_UAE.CLEAN;

CREATE OR REPLACE TABLE CELL_TOWERS AS
WITH typed AS (

  SELECT
    UPPER(TRIM(radio))                        AS radio,
    TRY_TO_NUMBER(mcc)                        AS mcc,
    TRY_TO_NUMBER(net)                        AS mnc,
    TRY_TO_NUMBER(area)                       AS area_code,
    TRY_TO_NUMBER(cell)                       AS cell_id,
    TRY_TO_DOUBLE(lon)                        AS longitude,
    TRY_TO_DOUBLE(lat)                        AS latitude,
    TRY_TO_NUMBER(range_m)                    AS range_m,
    TRY_TO_NUMBER(samples)                    AS samples,
    TRY_TO_NUMBER(changeable)                 AS changeable,
    TO_TIMESTAMP_NTZ(TRY_TO_NUMBER(created))  AS first_seen_at,
    TO_TIMESTAMP_NTZ(TRY_TO_NUMBER(updated))  AS last_seen_at,
    source_file,
    loaded_at
  FROM TELECOM_UAE.RAW.CELL_TOWERS_RAW
),
valid AS (

  SELECT *
  FROM typed
  WHERE mcc = 424
    AND cell_id IS NOT NULL
    AND latitude  BETWEEN 22.5 AND 26.5
    AND longitude BETWEEN 51.0 AND 56.5
)
SELECT
  radio || '-' || mcc || '-' || mnc || '-' || area_code || '-' || cell_id AS cell_key,

  CASE mnc WHEN 2 THEN 'e&' WHEN 3 THEN 'du' ELSE 'Other' END AS operator,
  CASE radio
    WHEN 'GSM'  THEN '2G'
    WHEN 'UMTS' THEN '3G'
    WHEN 'LTE'  THEN '4G'
    WHEN 'NR'   THEN '5G'
    ELSE 'Other'
  END AS technology,
  radio, mcc, mnc, area_code, cell_id,
  latitude, longitude, range_m, samples, changeable,
  first_seen_at, last_seen_at, source_file, loaded_at
FROM valid
QUALIFY ROW_NUMBER() OVER (
  PARTITION BY radio, mcc, mnc, area_code, cell_id
  ORDER BY samples DESC NULLS LAST, last_seen_at DESC NULLS LAST
) = 1;

SELECT
  (SELECT COUNT(*) FROM TELECOM_UAE.RAW.CELL_TOWERS_RAW) AS raw_rows,
  (SELECT COUNT(*) FROM TELECOM_UAE.CLEAN.CELL_TOWERS)   AS clean_rows;

SELECT operator, technology, COUNT(*) AS towers
FROM TELECOM_UAE.CLEAN.CELL_TOWERS
GROUP BY operator, technology
ORDER BY operator, towers DESC;

SELECT r.*
FROM TELECOM_UAE.RAW.CELL_TOWERS_RAW r
WHERE r.radio = 'UMTS' AND r.net = '2'
  AND NOT EXISTS (
    SELECT 1 FROM TELECOM_UAE.CLEAN.CELL_TOWERS c
    WHERE c.radio = 'UMTS' AND c.mnc = 2
      AND c.area_code = TRY_TO_NUMBER(r.area)
      AND c.cell_id   = TRY_TO_NUMBER(r.cell)
  );