-- stg_products.sql
-- Standardisation des données Open Food Facts
-- Nettoyage minimal — on garde les anomalies pour les DÉTECTER ensuite

WITH source AS (
    SELECT * FROM {{ source("raw", "raw_products") }}
),

standardized AS (
    SELECT
        -- Identifiant
        TRIM(CAST(code AS TEXT)) AS product_id,

        -- Textes nettoyés 
        NULLIF(TRIM(product_name), '') AS product_name,
        NULLIF(TRIM(brands), '') AS brand,
        NULLIF(TRIM(categories), '') AS categories,
        NULLIF(TRIM(countries), '') AS countries,

        -- Première catégorie extraite (avant la première virgule)
        SPLIT_PART(NULLIF(TRIM(categories), ''), ',', 1) AS main_category,

        -- Premier pays extrait
        SPLIT_PART(NULLIF(TRIM(countries), ''), ',', 1)  AS main_country,

        -- Valeurs nutritionnelles
        energy_100g AS energy_kcal,
        fat_100g AS fat_g,
        carbohydrates_100g AS carbs_g,
        proteins_100g AS proteins_g,
        salt_100g AS salt_g,

        -- Scores
        LOWER(TRIM(nutriscore_grade)) AS nutriscore_grade,
         nova_group::INTEGER AS nova_group,

        -- Colonnes calculées

        -- Catégorie Nutriscore lisible
        CASE LOWER(TRIM(nutriscore_grade))
            WHEN 'a' THEN 'A — Excellent'
            WHEN 'b' THEN 'B — Bon'
            WHEN 'c' THEN 'C — Moyen'
            WHEN 'd' THEN 'D — Mauvais'
            WHEN 'e' THEN 'E — Très mauvais'
            ELSE 'Non renseigné'
        END AS nutriscore_label,

        -- Catégorie NOVA lisible
        CASE nova_group::INTEGER
            WHEN 1 THEN '1 — Non transformé'
            WHEN 2 THEN '2 — Ingrédient culinaire'
            WHEN 3 THEN '3 — Transformé'
            WHEN 4 THEN '4 — Ultra-transformé'
            ELSE 'Non renseigné'
        END AS nova_label,

        -- Flag produit ultra-transformé
        CASE
            WHEN nova_group::INTEGER = 4 THEN TRUE
            ELSE FALSE
        END AS is_ultra_processed,

        -- Flag bon nutriscore (A ou B)
        CASE
            WHEN LOWER(TRIM(nutriscore_grade)) IN ('a', 'b') THEN TRUE
            ELSE FALSE
        END AS is_healthy,

        -- Catégorie teneur en sel
        CASE
            WHEN salt_100g > 1.5 THEN 'Très salé (>1.5g)'
            WHEN salt_100g > 0.6 THEN 'Salé (0.6-1.5g)'
            WHEN salt_100g >= 0 THEN 'Peu salé (<0.6g)'
            ELSE 'Non renseigné'
        END AS categorie_sel,

        -- Catégorie calories
        CASE
            WHEN energy_100g > 400 THEN 'Très calorique (>400kcal)'
            WHEN energy_100g > 200 THEN 'Calorique (200-400kcal)'
            WHEN energy_100g >= 0 THEN 'Peu calorique (<200kcal)'
            ELSE 'Non renseigné'
        END AS categorie_calories,

        -- Flags anomalies nutritionnelles (pour le Data Quality)
        CASE WHEN energy_100g > 900 THEN TRUE ELSE FALSE END AS flag_energie_aberrante,
        CASE WHEN fat_100g > 100 THEN TRUE ELSE FALSE END AS flag_fat_aberrant,
        CASE WHEN salt_100g > 100 THEN TRUE ELSE FALSE END AS flag_sel_aberrant,
        CASE WHEN proteins_100g > 100 THEN TRUE ELSE FALSE END AS flag_proteines_aberrant,

        -- Complétude du profil nutritionnel
        CASE
            WHEN energy_100g IS NOT NULL
            AND fat_100g IS NOT NULL
            AND carbohydrates_100g IS NOT NULL
            AND proteins_100g IS NOT NULL
            AND salt_100g IS NOT NULL
            THEN TRUE
            ELSE FALSE
        END AS profil_nutritionnel_complet,

        -- Année de création
        EXTRACT(YEAR FROM CAST(created_datetime AS TIMESTAMP))::INT AS annee_creation,

        -- Dates
        CAST(created_datetime AS TIMESTAMP) AS created_at,
        CAST(last_modified_datetime AS TIMESTAMP) AS updated_at,
        ingested_at,
        source_file

    FROM source
    WHERE code IS NOT NULL AND TRIM(CAST(code AS TEXT)) != ''
),


deduplicated AS (
    SELECT DISTINCT ON (product_id) *
    FROM standardized
    ORDER BY product_id, ingested_at DESC
)

SELECT * FROM deduplicated

--SELECT * FROM standardized