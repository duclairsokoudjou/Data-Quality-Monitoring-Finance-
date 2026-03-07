-- int_products_scored.sql
-- Calcul d'un score de qualité par ligne produit (0 à 100)

WITH stg AS (
    SELECT * FROM {{ ref("stg_products") }}
),

scored AS (
    SELECT
        *,

        -- Score qualité : 10 points par champ rempli (10 champs = 100 pts max)
        (
            CASE WHEN product_name IS NOT NULL THEN 10 ELSE 0 END +
            CASE WHEN brand IS NOT NULL THEN 10 ELSE 0 END +
            CASE WHEN categories IS NOT NULL THEN 10 ELSE 0 END +
            CASE WHEN energy_kcal IS NOT NULL THEN 10 ELSE 0 END +
            CASE WHEN fat_g IS NOT NULL THEN 10 ELSE 0 END +
            CASE WHEN carbs_g IS NOT NULL THEN 10 ELSE 0 END +
            CASE WHEN proteins_g IS NOT NULL THEN 10 ELSE 0 END +
            CASE WHEN salt_g IS NOT NULL THEN 10 ELSE 0 END +
            CASE WHEN nutriscore_grade IS NOT NULL THEN 10 ELSE 0 END +
            CASE WHEN nova_group IS NOT NULL THEN 10 ELSE 0 END
        ) AS quality_score,

        -- Catégorie de qualité basée sur quality_score
        CASE
            WHEN (
                CASE WHEN product_name IS NOT NULL THEN 10 ELSE 0 END +
                CASE WHEN brand IS NOT NULL THEN 10 ELSE 0 END +
                CASE WHEN categories IS NOT NULL THEN 10 ELSE 0 END +
                CASE WHEN energy_kcal IS NOT NULL THEN 10 ELSE 0 END +
                CASE WHEN fat_g IS NOT NULL THEN 10 ELSE 0 END +
                CASE WHEN carbs_g IS NOT NULL THEN 10 ELSE 0 END +
                CASE WHEN proteins_g IS NOT NULL THEN 10 ELSE 0 END +
                CASE WHEN salt_g IS NOT NULL THEN 10 ELSE 0 END +
                CASE WHEN nutriscore_grade IS NOT NULL THEN 10 ELSE 0 END +
                CASE WHEN nova_group IS NOT NULL THEN 10 ELSE 0 END
            ) >= 80 THEN 'Haute'
            WHEN (
                CASE WHEN product_name IS NOT NULL THEN 10 ELSE 0 END +
                CASE WHEN brand IS NOT NULL THEN 10 ELSE 0 END +
                CASE WHEN categories IS NOT NULL THEN 10 ELSE 0 END +
                CASE WHEN energy_kcal IS NOT NULL THEN 10 ELSE 0 END +
                CASE WHEN fat_g IS NOT NULL THEN 10 ELSE 0 END +
                CASE WHEN carbs_g IS NOT NULL THEN 10 ELSE 0 END +
                CASE WHEN proteins_g IS NOT NULL THEN 10 ELSE 0 END +
                CASE WHEN salt_g IS NOT NULL THEN 10 ELSE 0 END +
                CASE WHEN nutriscore_grade IS NOT NULL THEN 10 ELSE 0 END +
                CASE WHEN nova_group IS NOT NULL THEN 10 ELSE 0 END
            ) >= 50 THEN 'Moyenne'
            ELSE 'Faible'
        END AS quality_category,

        -- ── Flags anomalies (en plus de ceux déjà dans stg_products)
        CASE WHEN energy_kcal IS NOT NULL
              AND (energy_kcal < 0 OR energy_kcal > 900)
             THEN TRUE ELSE FALSE END AS flag_energy_invalid,

        CASE WHEN fat_g IS NOT NULL
              AND carbs_g IS NOT NULL
              AND proteins_g IS NOT NULL
              AND (fat_g + carbs_g + proteins_g) > 105
             THEN TRUE ELSE FALSE END AS flag_macros_impossible,

        CASE WHEN nutriscore_grade IS NOT NULL
              AND nutriscore_grade NOT IN ('a','b','c','d','e')
             THEN TRUE ELSE FALSE END AS flag_nutriscore_invalid,

        -- Nombre total d'anomalies par produit
        (
            CASE WHEN energy_kcal IS NOT NULL
                  AND (energy_kcal < 0 OR energy_kcal > 900)
                 THEN 1 ELSE 0 END +
            CASE WHEN fat_g IS NOT NULL
                  AND carbs_g IS NOT NULL
                  AND proteins_g IS NOT NULL
                  AND (fat_g + carbs_g + proteins_g) > 105
                 THEN 1 ELSE 0 END +
            CASE WHEN nutriscore_grade IS NOT NULL
                  AND nutriscore_grade NOT IN ('a','b','c','d','e')
                 THEN 1 ELSE 0 END +
            CASE WHEN nova_group = 4
                  AND nutriscore_grade = 'a'
                 THEN 1 ELSE 0 END +
            CASE WHEN flag_energie_aberrante THEN 1 ELSE 0 END +
            CASE WHEN flag_fat_aberrant THEN 1 ELSE 0 END +
            CASE WHEN flag_sel_aberrant THEN 1 ELSE 0 END +
            CASE WHEN flag_proteines_aberrant THEN 1 ELSE 0 END
        ) AS nb_anomalies,

        -- Statut global du produit
        CASE
            WHEN (
                CASE WHEN energy_kcal IS NOT NULL
                      AND (energy_kcal < 0 OR energy_kcal > 900)
                     THEN 1 ELSE 0 END +
                CASE WHEN fat_g IS NOT NULL
                      AND carbs_g IS NOT NULL
                      AND proteins_g IS NOT NULL
                      AND (fat_g + carbs_g + proteins_g) > 105
                     THEN 1 ELSE 0 END +
                CASE WHEN flag_energie_aberrante THEN 1 ELSE 0 END +
                CASE WHEN flag_fat_aberrant THEN 1 ELSE 0 END +
                CASE WHEN flag_sel_aberrant THEN 1 ELSE 0 END +
                CASE WHEN flag_proteines_aberrant THEN 1 ELSE 0 END
            ) > 0 THEN 'Anomalie détectée'
            WHEN profil_nutritionnel_complet = TRUE THEN 'Complet et valide'
            ELSE 'Incomplet mais valide'
        END AS statut_produit

    FROM stg
)

SELECT * FROM scored
