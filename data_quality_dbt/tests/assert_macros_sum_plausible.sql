-- TEST : La somme fat + carbs + proteins ne peut pas dépasser 100g 
-- Règle : pour 100g de produit, la somme des macros <= 100g 
SELECT 
    product_id, 
    product_name, 
    fat_g, 
    carbs_g, 
    proteins_g, 
    (fat_g + carbs_g + proteins_g) AS sum_macros_g, 
    'macros_sum_exceeds_100g' AS anomalie_type 
FROM {{ ref("stg_products") }} 
WHERE fat_g IS NOT NULL 
  AND carbs_g IS NOT NULL 
  AND proteins_g IS NOT NULL 
  AND (fat_g + carbs_g + proteins_g) > 105  -- marge 5% pour l'eau