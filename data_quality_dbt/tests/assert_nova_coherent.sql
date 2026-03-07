-- TEST : NOVA 4 (ultra-transformé) ne devrait pas avoir Nutriscore A
-- Incohérence métier — un produit ultra-transformé ne peut pas être excellent
SELECT
    product_id,
    product_name,
    nova_group,
    nutriscore_grade,
    'nova4_avec_nutriscore_a' AS anomalie_type
FROM {{ ref("stg_products") }}
WHERE nova_group = 4
  AND nutriscore_grade = 'a'