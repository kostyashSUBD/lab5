--Подсчет статистик за текущий день (сколько магазин заработал)
CREATE TABLE stats_table (   --ТАблица в которую будут заполнятся посчитанные данные по цене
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
     DECLARE avg_price float;   --локальные (временные) переменные
     DECLARE max_price float;
     DECLARE min_price float;
     
SELECT
SUM(receipts_lines.selling_price),
AVG(receipts_lines.selling_price),    --подсчет из основных таблиц описательной статистики
MAX(receipts_lines.selling_price),
MIN(receipts_lines.selling_price)
INTO price_sum, avg_price, max_price, min_price  --записываем полученные расчеты в временные переменные
FROM receipts_lines
JOIN sales_receipts ON receipts_lines.receipt_number = sales_receipts.receipt_number   --связал две таблицы для того чтобы можно было фильтровать по дате
WHERE DATE(sales_receipts.date_time) = CURRENT_DATE();  --отфильтровал по текущей дате т.е сегодняшней.

INSERT INTO stats_table (total_sum, avg_val, max_val, min_val, stat_date) --тут запись в нашу таблицу новую созданную инфы с временных переменых и +текущая дата выводится 
VALUES (price_sum, avg_price, max_price, min_price, CURRENT_DATE());
END //

DELIMITER ;

--\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\
--Подсчет сколько магазин потратил брал цены за товары из накладной тоже подсчет за текущий день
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

--функция по подсчету кол-ва моделей одежды конкретного бренда

DELIMITER //

CREATE FUNCTION count_products_by_brand(target_brand VARCHAR(255))  --функция принимает название бренда в переменную target_brand
RETURNS INT
DETERMINISTIC
BEGIN
    DECLARE brand_counter INT; --временная переменная
    
    SELECT COUNT(clothing_design.sku)         --после отбора по бренду считает кол-во и записывает в переменную brand_counter
    INTO brand_counter
    FROM clothing_design                         
    WHERE clothing_design.brand = target_brand;   --тут берет только те артикулы которые имеют этот же бренд
    
    RETURN brand_counter;
END //

DELIMITER ;

(SELECT count_products_by_brand('Zara') AS zara_count;)



--\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\


--Функция для подсчета чеков по типу оплаты за сегодня

DELIMITER //

CREATE FUNCTION count_receipts_by_payment(target_payment VARCHAR(255))
RETURNS INT--на выходе должно быть целое число
DETERMINISTIC  
BEGIN
    DECLARE payment_counter INT;
    
    SELECT COUNT(sales_receipts.receipt_number)
    INTO payment_counter
    FROM sales_receipts                                   --по синтаксису и логике все то же саоме почти толкько отбор в WHERE еще по текущей дате идет
    WHERE sales_receipts.payment_type = target_payment
      AND DATE(sales_receipts.date_time) = CURRENT_DATE();
      
    RETURN payment_counter;
END //

DELIMITER ;

(SELECT count_receipts_by_payment('Карта') AS payment_count;)
