USE shop_db;

-- 1. order_details та поле customer_id
SELECT *, (SELECT o.customer_id FROM orders o WHERE o.id = od.order_id) AS customer_id FROM order_details od;

-- 2. shipper_id=3
SELECT * FROM order_details od
WHERE od.order_id IN (SELECT id FROM orders WHERE shipper_id = 3);

-- 3.1 strange embedded request
SELECT *
FROM (SELECT order_id, quantity FROM order_details WHERE quantity > 10) AS qnt_more_than_10
;

-- 3.2 strange embedded request. avg quantity
SELECT order_id, AVG(quantity) AS avg_qnt
FROM (SELECT order_id, quantity FROM order_details WHERE quantity > 10) AS qnt_more_than_10
GROUP BY order_id;

-- 4. avg quantity (with)
WITH orders_more_than_10 AS (
	SELECT order_id, quantity FROM order_details WHERE quantity > 10
)
SELECT order_id, AVG(quantity) AS avg_qnt
FROM orders_more_than_10
GROUP BY order_id;

-- 5. div function
DROP FUNCTION IF EXISTS Divide;

DELIMITER //
CREATE FUNCTION Divide(var1 FLOAT, var2 FLOAT)
RETURNS FLOAT
DETERMINISTIC
NO SQL
BEGIN
	DECLARE result FLOAT;
    SET result = var1 / var2;
    RETURN result;
END //
DELIMITER ;

SELECT * , Divide(quantity, (SELECT MAX(quantity)  FROM order_details)) * 100 AS perc_from_max_qnt 
FROM order_details
ORDER BY quantity DESC;


