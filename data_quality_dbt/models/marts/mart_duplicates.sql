-- mart_duplicates.sql
-- Détecte les produits avec des noms similaires (doublons potentiels)

WITH base AS (
    SELECT * FROM {{ ref("int_products_scored") }}
    WHERE product_name IS NOT NULL
),

avec_count AS (
    SELECT
        LOWER(TRIM(product_name)) AS product_name_norm,
        COUNT(*) AS nb_occurrences,
        COUNT(DISTINCT brand) AS nb_brands_distinctes,
        COUNT(DISTINCT main_category) AS nb_categories_distinctes,
        COUNT(DISTINCT nutriscore_grade) AS nb_nutriscore_distincts,
        STRING_AGG(DISTINCT brand, ', ' ORDER BY brand) AS brands_liste,
        STRING_AGG(DISTINCT main_country, ', ' ORDER BY main_country) AS pays_liste,
        ROUND(AVG(quality_score), 1) AS score_qualite_moyen,
        COUNT(CASE WHEN profil_nutritionnel_complet THEN 1 END) AS nb_avec_profil_complet
    FROM base
    GROUP BY LOWER(TRIM(product_name))
    HAVING COUNT(*) > 1
)

SELECT
    product_name_norm,
    nb_occurrences,
    nb_brands_distinctes,
    nb_categories_distinctes,
    nb_nutriscore_distincts,
    brands_liste,
    pays_liste,
    score_qualite_moyen,
    nb_avec_profil_complet,

    CASE
        WHEN nb_occurrences > 10 THEN 'Critique'
        WHEN nb_occurrences > 3  THEN 'Élevé'
        ELSE 'Faible'
    END AS niveau_risque_doublon,

    -- Probabilité que ce soit un vrai doublon vs même nom différent pays
    CASE
        WHEN nb_brands_distinctes = 1 AND nb_occurrences > 3 THEN 'Probable doublon'
        WHEN nb_brands_distinctes > 1 THEN 'Même nom, marques différentes'
        ELSE 'À vérifier'
    END AS diagnostic_doublon

FROM avec_count
ORDER BY nb_occurrences DESC