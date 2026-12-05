CREATE TABLE stats_table (
    id INT AUTO_INCREMENT PRIMARY KEY,
    total_sum FLOAT,                   
    avg_val FLOAT,              
    max_val FLOAT,               
    min_val FLOAT,               
    stat_date DATE);

DELIMITER //

CREATE PROCEDURE receipt_stats()
BEGIN
     DECLARE price_sum float;
     DECLARE avg_price float;
     DECLARE max_price float;
     DECLARE min_price float;
     
SELECT
SUM (receipts_lines.selling_price),
AVG (receipts_lines.selling_price),
MAX (receipts_lines.selling_price),
MIN (receipts_lines.selling_price)
INTO price_sum, avg_price, max_price, min_price
FROM receipts_lines
JOIN sales_receipts ON receipts_lines.receipt_number = sales_receipts.receipt_number
WHERE DATE(sales_receipts.date_time) = CURRENT_DATE();

INSERT INTO stats_table (total_sum, avg_val, max_val, min_val, stat_date)
VALUES (price_sum, avg_price, max_price, min_price, CURRENT_DATE());
END //

DELIMITER ;

--\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\

CREATE TABLE purchase_stats_table (
    id INT AUTO_INCREMENT PRIMARY KEY,
    total_purchase_sum FLOAT,
    avg_purchase_price FLOAT,
    max_purchase_price FLOAT,
    min_purchase_price FLOAT,
    stat_date DATE);


DELIMITER //

CREATE PROCEDURE purchase_stats()
BEGIN
    DECLARE purchase_sum FLOAT;
    DECLARE purchase_avg FLOAT;
    DECLARE purchase_max FLOAT;
    DECLARE purchase_min FLOAT;

SELECT 
  SUM(receiving_lines.purchase_price * receiving_lines.quantity_accepted),
  AVG(receiving_lines.purchase_price),
  MAX(receiving_lines.purchase_price),
  MIN(receiving_lines.purchase_price)
INTO  purchase_sum, purchase_avg, purchase_max, purchase_min
FROM receiving_lines
INNER JOIN receiving_shipments ON receiving_lines.waybill_number = receiving_shipments.waybill_number
WHERE receiving_shipments.delivery_date = CURRENT_DATE();
        
INSERT INTO purchase_stats_table (total_purchase_sum, avg_purchase_price, max_purchase_price, min_purchase_price, stat_date)
    VALUES (purchase_sum, purchase_avg, purchase_max, purchase_min, CURRENT_DATE());
END //

DELIMITER ;


--\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\



DELIMITER //

CREATE FUNCTION count_products_by_brand(target_brand VARCHAR(255))
RETURNS INT
DETERMINISTIC
BEGIN
    DECLARE brand_counter INT;
    
    SELECT COUNT(clothing_design.sku)
    INTO brand_counter
    FROM clothing_design
    WHERE clothing_design.brand = target_brand;
    
    RETURN brand_counter;
END //

DELIMITER ;

(SELECT count_products_by_brand('Zara') AS zara_count;)



--\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\




DELIMITER //

CREATE FUNCTION count_receipts_by_payment(target_payment VARCHAR(255))
RETURNS INT
DETERMINISTIC
BEGIN
    DECLARE payment_counter INT;
    
    SELECT COUNT(sales_receipts.receipt_number)
    INTO payment_counter
    FROM sales_receipts
    WHERE sales_receipts.payment_type = target_payment
      AND DATE(sales_receipts.date_time) = CURRENT_DATE();
      
    RETURN payment_counter;
END //

DELIMITER ;

(SELECT count_receipts_by_payment('Карта') AS payment_count;)
