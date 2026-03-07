-- mart_data_quality.sql
-- KPIs de qualité agrégés — alimente le dashboard Power BI

WITH scored AS (
    SELECT * FROM {{ ref("int_products_scored") }}
),

kpis AS (
    SELECT
        -- Volume
        COUNT(*) AS total_produits,

        -- Complétude par champ 
        ROUND(AVG(CASE WHEN product_name IS NOT NULL THEN 100.0 ELSE 0 END), 1) AS completude_nom_pct,
        ROUND(AVG(CASE WHEN brand IS NOT NULL THEN 100.0 ELSE 0 END), 1) AS completude_brand_pct,
        ROUND(AVG(CASE WHEN categories IS NOT NULL THEN 100.0 ELSE 0 END), 1) AS completude_categories_pct,
        ROUND(AVG(CASE WHEN energy_kcal IS NOT NULL THEN 100.0 ELSE 0 END), 1) AS completude_energy_pct,
        ROUND(AVG(CASE WHEN fat_g IS NOT NULL THEN 100.0 ELSE 0 END), 1) AS completude_fat_pct,
        ROUND(AVG(CASE WHEN carbs_g IS NOT NULL THEN 100.0 ELSE 0 END), 1) AS completude_carbs_pct,
        ROUND(AVG(CASE WHEN proteins_g IS NOT NULL THEN 100.0 ELSE 0 END), 1) AS completude_proteins_pct,
        ROUND(AVG(CASE WHEN salt_g IS NOT NULL THEN 100.0 ELSE 0 END), 1) AS completude_salt_pct,
        ROUND(AVG(CASE WHEN nutriscore_grade IS NOT NULL THEN 100.0 ELSE 0 END), 1) AS completude_nutriscore_pct,
        ROUND(AVG(CASE WHEN nova_group IS NOT NULL THEN 100.0 ELSE 0 END), 1) AS completude_nova_pct,

        -- Taux de profil nutritionnel complet (5 valeurs renseignées)
        ROUND(AVG(CASE WHEN profil_nutritionnel_complet THEN 100.0 ELSE 0 END), 1) AS completude_profil_complet_pct,

        -- Score qualité global 
        ROUND(AVG(quality_score), 1) AS score_qualite_moyen,
        ROUND(MIN(quality_score), 1) AS score_qualite_min,
        ROUND(MAX(quality_score), 1) AS score_qualite_max,

        -- Répartition par catégorie de qualité
        COUNT(CASE WHEN quality_category = 'Haute' THEN 1 END) AS nb_qualite_haute,
        COUNT(CASE WHEN quality_category = 'Moyenne' THEN 1 END) AS nb_qualite_moyenne,
        COUNT(CASE WHEN quality_category = 'Faible' THEN 1 END) AS nb_qualite_faible,
        ROUND(COUNT(CASE WHEN quality_category = 'Haute' THEN 1 END) * 100.0 / COUNT(*), 1) AS pct_qualite_haute,
        ROUND(COUNT(CASE WHEN quality_category = 'Moyenne' THEN 1 END) * 100.0 / COUNT(*), 1) AS pct_qualite_moyenne,
        ROUND(COUNT(CASE WHEN quality_category = 'Faible' THEN 1 END) * 100.0 / COUNT(*), 1) AS pct_qualite_faible,

        -- Statut produit 
        COUNT(CASE WHEN statut_produit = 'Complet et valide' THEN 1 END) AS nb_complet_valide,
        COUNT(CASE WHEN statut_produit = 'Incomplet mais valide' THEN 1 END) AS nb_incomplet_valide,
        COUNT(CASE WHEN statut_produit = 'Anomalie détectée' THEN 1 END) AS nb_anomalie_detectee,
        ROUND(COUNT(CASE WHEN statut_produit = 'Complet et valide' THEN 1 END) * 100.0 / COUNT(*), 1) AS pct_complet_valide,
        ROUND(COUNT(CASE WHEN statut_produit = 'Anomalie détectée' THEN 1 END) * 100.0 / COUNT(*), 1) AS pct_anomalie_detectee,

        -- Anomalies détectées
        COUNT(CASE WHEN flag_energy_invalid THEN 1 END) AS nb_energy_invalide,
        COUNT(CASE WHEN flag_macros_impossible THEN 1 END) AS nb_macros_impossibles,
        COUNT(CASE WHEN flag_nutriscore_invalid THEN 1 END) AS nb_nutriscore_invalide,
        COUNT(CASE WHEN flag_energie_aberrante THEN 1 END) AS nb_energie_aberrante,
        COUNT(CASE WHEN flag_fat_aberrant THEN 1 END) AS nb_fat_aberrant,
        COUNT(CASE WHEN flag_sel_aberrant THEN 1 END) AS nb_sel_aberrant,
        COUNT(CASE WHEN flag_proteines_aberrant THEN 1 END) AS nb_proteines_aberrant,
        COUNT(CASE WHEN nb_anomalies > 0 THEN 1 END) AS nb_produits_avec_anomalie,

        -- Taux d'anomalies
        ROUND(COUNT(CASE WHEN flag_energy_invalid THEN 1 END) * 100.0 / COUNT(*), 2) AS pct_energy_invalide,
        ROUND(COUNT(CASE WHEN flag_macros_impossible THEN 1 END) * 100.0 / COUNT(*), 2) AS pct_macros_impossibles,
        ROUND(COUNT(CASE WHEN flag_nutriscore_invalid THEN 1 END) * 100.0 / COUNT(*), 2) AS pct_nutriscore_invalide,
        ROUND(COUNT(CASE WHEN nb_anomalies > 0 THEN 1 END) * 100.0 / COUNT(*), 2) AS pct_produits_avec_anomalie,

        -- Nutrition
        COUNT(CASE WHEN is_healthy THEN 1 END) AS nb_produits_sains,
        COUNT(CASE WHEN is_ultra_processed THEN 1 END) AS nb_ultra_transformes,
        ROUND(COUNT(CASE WHEN is_healthy THEN 1 END) * 100.0 / COUNT(*), 1) AS pct_produits_sains,
        ROUND(COUNT(CASE WHEN is_ultra_processed THEN 1 END) * 100.0 / COUNT(*), 1) AS pct_ultra_transformes,

        -- Répartition Nutriscore
        COUNT(CASE WHEN nutriscore_grade = 'a' THEN 1 END) AS nb_nutriscore_a,
        COUNT(CASE WHEN nutriscore_grade = 'b' THEN 1 END) AS nb_nutriscore_b,
        COUNT(CASE WHEN nutriscore_grade = 'c' THEN 1 END) AS nb_nutriscore_c,
        COUNT(CASE WHEN nutriscore_grade = 'd' THEN 1 END) AS nb_nutriscore_d,
        COUNT(CASE WHEN nutriscore_grade = 'e' THEN 1 END) AS nb_nutriscore_e,

        -- Répartition NOVA
        COUNT(CASE WHEN nova_group = 1 THEN 1 END) AS nb_nova_1,
        COUNT(CASE WHEN nova_group = 2 THEN 1 END) AS nb_nova_2,
        COUNT(CASE WHEN nova_group = 3 THEN 1 END) AS nb_nova_3,
        COUNT(CASE WHEN nova_group = 4 THEN 1 END) AS nb_nova_4

    FROM scored
)

SELECT * FROM kpis
