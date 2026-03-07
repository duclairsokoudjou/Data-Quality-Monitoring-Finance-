-- TEST : Nutri-Score hors plage 
-- Règle métier : nutriscore_grade DOIT être NULL ou dans {a,b,c,d,e} 
SELECT 
    product_id,
    product_name, 
    nutriscore_grade, 
    'nutriscore_invalid_value' AS anomalie_type 
FROM {{ ref("stg_products") }} 
WHERE nutriscore_grade IS NOT NULL AND nutriscore_grade NOT IN ('a', 'b', 'c', 'd', 'e')