-- Consulta completa do dataset
-- url dataset: https://www.kaggle.com/datasets/adityamishraml/nasaexoplanets/data

SELECT *
FROM dbo.data_exoplanets;

-- Quantidade de exoplanetas descobertos por categorias

SELECT 
    planet_type,
    COUNT(DISTINCT name) AS quantidade_planetas
FROM dbo.data_exoplanets
GROUP BY planet_type
ORDER BY quantidade_planetas DESC;

-- Proporção de exoplanetas descobertos por categorias

WITH base AS (
    SELECT 
        COUNT(DISTINCT name) AS quantidade_planetas_total
    FROM dbo.data_exoplanets
)

SELECT 
    planet_type,
    COUNT(DISTINCT name) AS quantidade_planetas,
    quantidade_planetas_total,
    ROUND((CAST(COUNT(DISTINCT name) AS FLOAT) / quantidade_planetas_total),2) * 100 AS proporc
FROM dbo.data_exoplanets
CROSS JOIN base
GROUP BY planet_type, quantidade_planetas_total
ORDER BY quantidade_planetas DESC;

-- Quantidade de exoplanetas descobertos por ano

SELECT 
    discovery_year,
    COUNT(DISTINCT name) AS quantidade_planetas
FROM dbo.data_exoplanets
GROUP BY discovery_year
ORDER BY quantidade_planetas DESC;

-- Proporção de exoplanetas descobertos por anos

WITH base AS (
    SELECT 
        COUNT(DISTINCT name) AS quantidade_planetas_total
    FROM dbo.data_exoplanets
)

SELECT 
    discovery_year,
    COUNT(DISTINCT name) AS quantidade_planetas,
    quantidade_planetas_total,
    ROUND((CAST(COUNT(DISTINCT name) AS FLOAT) / quantidade_planetas_total),2) * 100 AS proporc
FROM dbo.data_exoplanets
CROSS JOIN base
GROUP BY discovery_year, quantidade_planetas_total
ORDER BY quantidade_planetas DESC;


-- Quantidade de exoplanetas descobertos por método de detecção

SELECT 
    detection_method,
    COUNT(DISTINCT name) AS quantidade_planetas
FROM dbo.data_exoplanets
GROUP BY detection_method
ORDER BY quantidade_planetas DESC;

-- Proporção de exoplanetas descobertos por método de detecção

WITH base AS (
    SELECT 
        COUNT(DISTINCT name) AS quantidade_planetas_total
    FROM dbo.data_exoplanets
)

SELECT 
    detection_method,
    COUNT(DISTINCT name) AS quantidade_planetas,
    quantidade_planetas_total,
    ROUND((CAST(COUNT(DISTINCT name) AS FLOAT) / quantidade_planetas_total),2) * 100 AS proporc
FROM dbo.data_exoplanets
CROSS JOIN base
GROUP BY detection_method, quantidade_planetas_total
ORDER BY quantidade_planetas DESC;

-- Localizando o exoplaneta mais distante da Terra

WITH base AS (
    SELECT DISTINCT
        MAX(CAST(distance AS FLOAT)) AS distance_max
    FROM dbo.data_exoplanets
    WHERE CAST(distance AS FLOAT) > 0
)
SELECT *
FROM base
INNER JOIN dbo.data_exoplanets de 
    ON CAST(de.distance AS FLOAT) = base.distance_max;


-- Localizando os 5 exoplanetas mais distantes da Terra

WITH ranked_planets AS (
    SELECT
        de.*,
        ROW_NUMBER() OVER (ORDER BY CAST(distance AS FLOAT) DESC) AS rn
    FROM dbo.data_exoplanets de
    WHERE CAST(distance AS FLOAT) > 0
)
SELECT *
FROM ranked_planets
WHERE rn <= 5;

-- Localizando o exoplaneta mais próximo da Terra
WITH base AS (
    SELECT DISTINCT
        MIN(CAST(distance AS FLOAT)) AS distance_min
    FROM dbo.data_exoplanets
    WHERE CAST(distance AS FLOAT) > 0
)
SELECT *
FROM base
INNER JOIN dbo.data_exoplanets de 
    ON CAST(de.distance AS FLOAT) = base.distance_min;

-- Localizando os 5 exoplanetas mais próximos da Terra

WITH ranked_planets AS (
    SELECT
        de.*,
        ROW_NUMBER() OVER (ORDER BY CAST(distance AS FLOAT) ASC) AS rn
    FROM dbo.data_exoplanets de
    WHERE CAST(distance AS FLOAT) > 0
)
SELECT *
FROM ranked_planets
WHERE rn <= 5;

-- Localizando os 5 exoplanetas com período orbital mais discrepante (mais curtos e mais longos) em anos e dias

WITH ranked_planets_max AS (
    SELECT
        de.name,
        de.distance,
        de.planet_type,
        de.discovery_year,
        CAST(de.orbital_period AS FLOAT) AS orbital_period,
        ROW_NUMBER() OVER (ORDER BY CAST(de.orbital_period AS FLOAT) ASC) AS rn
    FROM dbo.data_exoplanets de
    WHERE CAST(de.orbital_period AS FLOAT) > 0
),

ranked_planets_max_filtered AS (
    SELECT
        name,
        distance,
        planet_type,
        discovery_year,
        orbital_period,
        ROUND((orbital_period * 365), 2) AS days_orbit,
        'mais curtas' AS top_5_class_orbit
    FROM ranked_planets_max
    WHERE rn <= 5
),

ranked_planets_min AS (
    SELECT
        de.name,
        de.distance,
        de.planet_type,
        de.discovery_year,
        CAST(de.orbital_period AS FLOAT) AS orbital_period,
        RANK() OVER (ORDER BY CAST(de.orbital_period AS FLOAT) DESC) AS rn
    FROM dbo.data_exoplanets de
    WHERE CAST(de.orbital_period AS FLOAT) > 0
),

ranked_planets_min_filtered AS (
    SELECT
        name,
        distance,
        planet_type,
        discovery_year,
        orbital_period,
        ROUND((orbital_period * 365), 2) AS days_orbit,
        'mais longas' AS top_5_class_orbit
    FROM ranked_planets_min
    WHERE rn <= 5
)

SELECT *
FROM ranked_planets_min_filtered

UNION ALL

SELECT *
FROM ranked_planets_max_filtered;