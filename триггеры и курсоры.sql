ALTER TABLE clothing_design ADD COLUMN stock_quantity INT DEFAULT 0;

DELIMITER //

CREATE TRIGGER after_receiving_insert
AFTER INSERT ON receiving_lines
FOR EACH ROW
BEGIN
    UPDATE clothing_design
    SET clothing_design.stock_quantity = clothing_design.stock_quantity + NEW.quantity_accepted
    WHERE clothing_design.sku = NEW.sku;
END //

DELIMITER ;



DELIMITER //

CREATE TRIGGER after_receipt_insert
AFTER INSERT ON receipts_lines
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

CREATE PROCEDURE backup_clothing_catalog()
BEGIN
   
    DECLARE done INT DEFAULT 0;
    DECLARE current_sku VARCHAR(255);
    DECLARE current_brand VARCHAR(255);
    DECLARE current_model VARCHAR(255);
    
    
    DECLARE clothing_cursor CURSOR FOR 
        SELECT sku, brand, model_name FROM clothing_design;
        
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = 1;
    
    OPEN clothing_cursor;

    read_loop: LOOP

        FETCH clothing_cursor INTO current_sku, current_brand, current_model;

        IF done = 1 THEN
            LEAVE read_loop;
        END IF;

        INSERT INTO clothing_design_archive (sku, brand, model_name)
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











