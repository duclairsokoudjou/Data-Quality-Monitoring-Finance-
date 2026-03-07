-- TEST : Aucun nutriment ne peut être négatif 
-- Règle : fat, carbs, proteins, salt >= 0 
SELECT 
    product_id, 
    product_name, 
    fat_g, 
    carbs_g, 
    proteins_g, 
    salt_g, 
    'negative_nutrient_value' AS anomalie_type 
FROM {{ ref("stg_products") }} 
WHERE fat_g < 0 
   OR carbs_g < 0 
   OR proteins_g < 0 
   OR salt_g < 0 