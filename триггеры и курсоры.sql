ALTER TABLE clothing_design ADD COLUMN stock_quantity INT DEFAULT 0;  --добавил новую колонку для хранения текущего остатка товара на складе
--Триггер который обновляет кол-во товара на скалде когда вносятся изменения строки приемки после накладной кароче
DELIMITER //

CREATE TRIGGER after_receiving_insert  --создали назвали 
AFTER INSERT ON receiving_lines --полчается срабатывает каждый раз после добавления записи
FOR EACH ROW --для каждой строки отдельно 
BEGIN
    UPDATE clothing_design  --изменяем данные в основной таблице
    SET clothing_design.stock_quantity = clothing_design.stock_quantity + NEW.quantity_accepted  --прибавляем к старому остатку 
    WHERE clothing_design.sku = NEW.sku; --обновляем остаток строго у того товара, чей артикул совпадает с артикулом из накладной
END //

DELIMITER ;


--Тригрер который после покупки уменьшает кол-во товара на складе 
DELIMITER //

CREATE TRIGGER after_receipt_insert
AFTER INSERT ON receipts_lines --срабатывает после покупки
FOR EACH ROW
BEGIN
    UPDATE clothing_design
    SET clothing_design.stock_quantity = clothing_design.stock_quantity - NEW.sales_quantity
    WHERE clothing_design.sku = NEW.sku;
END //

DELIMITER ;


--\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\

-- Таблица для копирования каталога одежды
CREATE TABLE clothing_design_archive (
    sku VARCHAR(255),
    brand VARCHAR(255),
    model_name VARCHAR(255)
);

-- Таблица для копирования справочника поставщиков
CREATE TABLE suppliers_archive (
    code_suppliers BIGINT,
    supplier_name VARCHAR(255),
    inn VARCHAR(255)
);

--\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\
DELIMITER //
--Посмтрочное копирование каталога одежды
CREATE PROCEDURE backup_clothing_catalog()
BEGIN
   
    DECLARE done INT DEFAULT 0;  
    DECLARE current_sku VARCHAR(255);    --временные переменные для поочередного хранения данных одной строки
    DECLARE current_brand VARCHAR(255);
    DECLARE current_model VARCHAR(255);
    
    
    DECLARE clothing_cursor CURSOR FOR              --объявил курсор назвал и привязал к запросу беря информацию из каталога 
        SELECT sku, brand, model_name FROM clothing_design;
        
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = 1; --если строки кончились то меняем done на 1 нужно для закр.итераций
    
    OPEN clothing_cursor;  

    read_loop: LOOP   --называем и запускаем цикл

        FETCH clothing_cursor INTO current_sku, current_brand, current_model; --берутся данные текущей сторки и складываются во врем.перем

        IF done = 1 THEN
            LEAVE read_loop;  --если done=1 тогда выходим из цикал, если нет
        END IF;

        INSERT INTO clothing_design_archive (sku, brand, model_name)  --то эту строку копируем в нашу таблицу и цикл повторяется дальше пока не закончатся строки 
        VALUES (current_sku, current_brand, current_model);
        
    END LOOP;

    CLOSE clothing_cursor;
END //

DELIMITER ;





DELIMITER //

CREATE PROCEDURE backup_suppliers_catalog()
BEGIN
    DECLARE done INT DEFAULT 0;
    DECLARE current_code BIGINT;
    DECLARE current_name VARCHAR(255);
    DECLARE current_inn VARCHAR(255);

    DECLARE suppliers_cursor CURSOR FOR 
        SELECT code_suppliers, supplier_name, inn FROM suppliers;
        
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = 1;
    
    OPEN suppliers_cursor;
    
    suppliers_loop: LOOP
        FETCH suppliers_cursor INTO current_code, current_name, current_inn;
        
        IF done = 1 THEN
            LEAVE suppliers_loop;
        END IF;

        INSERT INTO suppliers_archive (code_suppliers, supplier_name, inn)
        VALUES (current_code, current_name, current_inn);
        
    END LOOP;
    
    CLOSE suppliers_cursor;
END //

DELIMITER ;











