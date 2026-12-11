-- Use the 5.4.8 client's Achievement_Level artwork in both shop views.
-- Pangate adaptation: itemIds remapped 110020-110023 -> 110024-110027 (see level tokens file).
UPDATE `battle_pay_product` p
JOIN `battle_pay_entry` e ON e.`productId` = p.`id`
JOIN `battle_pay_product_items` i ON i.`productId` = p.`id`
JOIN (
    SELECT 387 AS `productId`, 110024 AS `itemId`, 236567 AS `icon` -- Level 60
    UNION ALL SELECT 388, 110025, 236568 -- Level 70
    UNION ALL SELECT 389, 110026, 236569 -- Level 80
    UNION ALL SELECT 390, 110027, 409544 -- Level 85
) t ON t.`productId` = p.`id` AND t.`itemId` = i.`itemId`
SET p.`icon` = t.`icon`, e.`icon` = t.`icon`;
