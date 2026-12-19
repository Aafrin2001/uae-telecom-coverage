USE SCHEMA TELECOM_UAE.CLEAN;

CREATE OR REPLACE VIEW DATA_QUALITY_CHECKS AS
SELECT 'No duplicate towers' AS check_name,
       IFF(COUNT(*) = COUNT(DISTINCT cell_key), 'PASS', 'FAIL') AS result
FROM CELL_TOWERS_WITH_AREA
UNION ALL
SELECT 'No missing coordinates',
       IFF(COUNT_IF(latitude IS NULL OR longitude IS NULL) = 0, 'PASS', 'FAIL')
FROM CELL_TOWERS_WITH_AREA
UNION ALL
SELECT 'All coordinates inside the UAE box',
       IFF(COUNT_IF(latitude NOT BETWEEN 22.5 AND 26.5
                 OR longitude NOT BETWEEN 51.0 AND 56.5) = 0, 'PASS', 'FAIL')
FROM CELL_TOWERS_WITH_AREA
UNION ALL
SELECT 'Area join kept every tower',
       IFF((SELECT COUNT(*) FROM CELL_TOWERS) =
           (SELECT COUNT(*) FROM CELL_TOWERS_WITH_AREA), 'PASS', 'FAIL')
UNION ALL
SELECT 'Every tower has a known technology',
       IFF(COUNT_IF(technology = 'Other') = 0, 'PASS', 'FAIL')
FROM CELL_TOWERS_WITH_AREA;

SELECT * FROM DATA_QUALITY_CHECKS;