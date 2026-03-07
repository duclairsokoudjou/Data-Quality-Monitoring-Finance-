-- TEST : L'énergie ne peut pas être négative 
-- Règle métier : energy_kcal doit être entre 0 et 900 kcal/100g 
-- Retourne les lignes ANORMALES (test échoue si count > 0) 

SELECT 
    product_id, 
    product_name, 
    energy_kcal, 
    'energy_negative_or_impossible' AS anomalie_type 
FROM {{ ref("stg_products") }} 
WHERE energy_kcal IS NOT NULL AND (energy_kcal < 0 OR energy_kcal > 900) 