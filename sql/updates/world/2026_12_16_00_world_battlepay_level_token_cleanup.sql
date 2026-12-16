-- Remove the upstream level boost tokens (items 110024-110027, products 387-390).
-- Keep the original level 90 token (item 110015, product 375) used by the shop.
-- Also restores the original level 90 price: 100 points with 5% discount = 95 BC.
-- Idempotent so it is safe on both fresh and already-updated databases.

DELETE FROM `battle_pay_entry`
WHERE `id` IN (387, 388, 389, 390) OR `productId` IN (387, 388, 389, 390);

DELETE FROM `locales_battle_pay_entry`
WHERE `id` IN (387, 388, 389, 390);

DELETE FROM `locales_battle_pay_product`
WHERE `id` IN (387, 388, 389, 390);

DELETE FROM `battle_pay_product_items`
WHERE `productId` IN (387, 388, 389, 390) OR `id` IN (387, 388, 389, 390);

DELETE FROM `battle_pay_product`
WHERE `id` IN (387, 388, 389, 390);

DELETE FROM `item_script_names`
WHERE `Id` IN (110024, 110025, 110026, 110027);

DELETE FROM `item_template_locale`
WHERE `ID` IN (110024, 110025, 110026, 110027);

DELETE FROM `item_template`
WHERE `entry` IN (110024, 110025, 110026, 110027);

UPDATE `battle_pay_product`
SET `price` = 100, `discount` = 5
WHERE `id` = 375;
