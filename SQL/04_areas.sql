USE SCHEMA TELECOM_UAE.CLEAN;

CREATE OR REPLACE TABLE UAE_AREAS (
  area_name VARCHAR,
  emirate   VARCHAR,
  latitude  FLOAT,
  longitude FLOAT
);

INSERT INTO UAE_AREAS VALUES
  ('Downtown Dubai',        'Dubai',          25.1972, 55.2744),
  ('Dubai Marina',          'Dubai',          25.0805, 55.1403),
  ('Deira',                 'Dubai',          25.2711, 55.3075),
  ('Expo City / Jebel Ali', 'Dubai',          24.9630, 55.1470),
  ('Abu Dhabi City',        'Abu Dhabi',      24.4539, 54.3773),
  ('Al Ain',                'Abu Dhabi',      24.2075, 55.7447),
  ('Sharjah',               'Sharjah',        25.3463, 55.4209),
  ('Ajman',                 'Ajman',          25.4052, 55.5136),
  ('Umm Al Quwain',         'Umm Al Quwain',  25.5647, 55.5552),
  ('Ras Al Khaimah',        'Ras Al Khaimah', 25.7895, 55.9432),
  ('Fujairah',              'Fujairah',       25.1288, 56.3265);

CREATE OR REPLACE TABLE CELL_TOWERS_WITH_AREA AS
SELECT
  t.*,
  CASE WHEN HAVERSINE(t.latitude, t.longitude, a.latitude, a.longitude) <= 20
       THEN a.area_name ELSE 'Other / remote' END AS area_name,
  CASE WHEN HAVERSINE(t.latitude, t.longitude, a.latitude, a.longitude) <= 20
       THEN a.emirate ELSE 'Other / remote' END AS emirate,
  ROUND(HAVERSINE(t.latitude, t.longitude, a.latitude, a.longitude), 1) AS km_from_area_centre
FROM CELL_TOWERS t
CROSS JOIN UAE_AREAS a
QUALIFY ROW_NUMBER() OVER (
  PARTITION BY t.cell_key
  ORDER BY HAVERSINE(t.latitude, t.longitude, a.latitude, a.longitude)
) = 1;

SELECT
  (SELECT COUNT(*) FROM CELL_TOWERS)           AS clean_rows,
  (SELECT COUNT(*) FROM CELL_TOWERS_WITH_AREA) AS with_area_rows;

SELECT area_name, COUNT(*) AS towers
FROM CELL_TOWERS_WITH_AREA
GROUP BY area_name
ORDER BY towers DESC;