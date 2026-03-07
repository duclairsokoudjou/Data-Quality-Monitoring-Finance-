-- mart_anomalies.sql
-- Catalogue complet de toutes les anomalies détectées par produit

WITH scored AS (
    SELECT * FROM {{ ref("int_products_scored") }}
),

-- Anomalie 1 : énergie invalide
energy_ko AS (
    SELECT product_id, product_name, brand, main_category, main_country,
           'energy_invalide' AS anomalie_type,
           'error'  severite,
           CAST(energy_kcal AS TEXT) AS valeur_problematique,
           'energy_kcal > 900 ou < 0 — valeur physiquement impossible' AS description
    FROM scored
    WHERE flag_energy_invalid = TRUE
),

-- Anomalie 2 : macros impossibles
macros_ko AS (
    SELECT product_id, product_name, brand, main_category, main_country,
           'macros_sum_impossible' AS anomalie_type,
           'error' AS severite,
           CAST(ROUND((fat_g + carbs_g + proteins_g)::NUMERIC, 1) AS TEXT) AS valeur_problematique,
           'Somme fat + carbs + proteins > 105g/100g — impossible' AS description
    FROM scored
    WHERE flag_macros_impossible = TRUE
),

-- Anomalie 3 : nutriscore invalide
nutriscore_ko AS (
    SELECT product_id, product_name, brand, main_category, main_country,
           'nutriscore_invalide' AS anomalie_type,
           'warn' AS severite,
           nutriscore_grade AS valeur_problematique,
           'Valeur hors a/b/c/d/e — saisie incorrecte' AS description
    FROM scored
    WHERE flag_nutriscore_invalid = TRUE
),

-- Anomalie 4 : énergie aberrante (> 900 kcal)
energie_aberrante_ko AS (
    SELECT product_id, product_name, brand, main_category, main_country,
           'energie_aberrante' AS anomalie_type,
           'error' AS severite,
           CAST(energy_kcal AS TEXT) AS valeur_problematique,
           'Énergie > 900 kcal/100g — valeur aberrante' AS description
    FROM scored
    WHERE flag_energie_aberrante = TRUE
),

-- Anomalie 5 : lipides aberrants
fat_aberrant_ko AS (
    SELECT product_id, product_name, brand, main_category, main_country,
           'fat_aberrant' AS anomalie_type,
           'error' AS severite,
           CAST(fat_g AS TEXT) AS valeur_problematique,
           'Lipides > 100g/100g — valeur impossible' AS description
    FROM scored
    WHERE flag_fat_aberrant = TRUE
),

-- Anomalie 6 : sel aberrant
sel_aberrant_ko AS (
    SELECT product_id, product_name, brand, main_category, main_country,
           'sel_aberrant' AS anomalie_type,
           'error' AS severite,
           CAST(salt_g AS TEXT) AS valeur_problematique,
           'Sel > 100g/100g — valeur impossible' AS description
    FROM scored
    WHERE flag_sel_aberrant = TRUE
),

-- Anomalie 7 : protéines aberrantes
proteines_aberrant_ko AS (
    SELECT product_id, product_name, brand, main_category, main_country,
           'proteines_aberrantes' AS anomalie_type,
           'error' AS severite,
           CAST(proteins_g AS TEXT) AS valeur_problematique,
           'Protéines > 100g/100g — valeur impossible' AS description
    FROM scored
    WHERE flag_proteines_aberrant = TRUE
),

-- Anomalie 8 : incohérence NOVA 4 + Nutriscore A
nova_incoherent_ko AS (
    SELECT product_id, product_name, brand, main_category, main_country,
           'nova4_nutriscore_a' AS anomalie_type,
           'warn' AS severite,
           CONCAT('NOVA=', nova_group, ' / Nutriscore=', nutriscore_grade) AS valeur_problematique,
           'Produit ultra-transformé (NOVA 4) avec Nutriscore A — incohérence métier' AS description
    FROM scored
    WHERE nova_group = 4
      AND nutriscore_grade = 'a'
)

SELECT * FROM energy_ko
UNION ALL SELECT * FROM macros_ko
UNION ALL SELECT * FROM nutriscore_ko
UNION ALL SELECT * FROM energie_aberrante_ko
UNION ALL SELECT * FROM fat_aberrant_ko
UNION ALL SELECT * FROM sel_aberrant_ko
UNION ALL SELECT * FROM proteines_aberrant_ko
UNION ALL SELECT * FROM nova_incoherent_ko
ORDER BY severite DESC, anomalie_type
