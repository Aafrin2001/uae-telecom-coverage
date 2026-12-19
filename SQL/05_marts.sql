SELECT
  operator,
  COUNT(*) AS towers,
    ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct_of_total
FROM TELECOM_UAE.CLEAN.CELL_TOWERS_WITH_AREA
WHERE operator IN ('e&', 'du')
GROUP BY operator;

CREATE OR REPLACE VIEW OPERATOR_TECHNOLOGY AS
SELECT
  operator,
  technology,
  COUNT(*) AS towers,
  ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (PARTITION BY operator), 1)  AS pct_of_operator
FROM TELECOM_UAE.CLEAN.CELL_TOWERS_WITH_AREA
WHERE operator IN ('e&', 'du')
GROUP BY operator, technology;

SELECT * FROM TELECOM_UAE.MART.OPERATOR_TECHNOLOGY
ORDER BY operator, technology;

CREATE OR REPLACE VIEW TELECOM_UAE.MART.OPERATOR_SUMMARY AS
SELECT
  operator,
  COUNT(*)                                          AS towers,
  ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (), 1)  AS pct_of_total
FROM TELECOM_UAE.CLEAN.CELL_TOWERS_WITH_AREA
WHERE operator IN ('e&', 'du')
GROUP BY operator;

-- Q3. Where is e& ahead of du, and where is it behind?
CREATE OR REPLACE VIEW AREA_COMPARISON AS
SELECT
  area_name,
  emirate,
  COUNT_IF(operator = 'e&')                                        AS eand_towers,
  COUNT_IF(operator = 'du')                                        AS du_towers,
  ROUND(100 * COUNT_IF(operator = 'e&') / NULLIF(COUNT(*), 0), 1)  AS eand_share_pct,
  COUNT_IF(operator = 'e&' AND technology = '4G')                  AS eand_4g_towers,
  COUNT_IF(operator = 'du' AND technology = '4G')                  AS du_4g_towers,
  CASE WHEN COUNT_IF(operator = 'du') > COUNT_IF(operator = 'e&')
       THEN 'du ahead' ELSE 'e& ahead' END                         AS leader
FROM TELECOM_UAE.CLEAN.CELL_TOWERS_WITH_AREA
WHERE operator IN ('e&', 'du')
GROUP BY area_name, emirate;

-- Q4. How fresh is the data?
CREATE OR REPLACE VIEW DATA_FRESHNESS AS
SELECT
  operator,
  COUNT_IF(last_seen_at >= DATEADD(month, -12, CURRENT_DATE()))  AS seen_last_12_months,
  COUNT_IF(last_seen_at <  DATEADD(month, -12, CURRENT_DATE()))  AS older,
  MAX(last_seen_at)                                               AS most_recent_report
FROM TELECOM_UAE.CLEAN.CELL_TOWERS_WITH_AREA
WHERE operator IN ('e&', 'du')
GROUP BY operator;


SHOW VIEWS IN SCHEMA TELECOM_UAE.MART;
SELECT * FROM TELECOM_UAE.MART.OPERATOR_SUMMARY;
SELECT * FROM TELECOM_UAE.MART.OPERATOR_TECHNOLOGY ORDER BY operator, technology;
SELECT * FROM TELECOM_UAE.MART.AREA_COMPARISON ORDER BY eand_share_pct;
SELECT * FROM TELECOM_UAE.MART.DATA_FRESHNESS;