--Создание новой таблицы под новый датасет
CREATE TABLE import_clothes_buffer (
    sku VARCHAR(255),
    brand VARCHAR(255),
    model_name VARCHAR(255),
    category VARCHAR(255),
    size VARCHAR(255),
    color VARCHAR(255),
    retail_price DECIMAL(10,2),
    delivery_date VARCHAR(255)
);

--Загрузка датасета в таблицу
LOAD DATA INFILE 'C:/Users/s317ws13/Desktop/import_clothes.csv'
INTO TABLE import_clothes_buffer
FIELDS TERMINATED BY ';' 
LINES TERMINATED BY '\r\n';



--Поиск пропусков

SELECT sku, brand, model_name, category, size, color, retail_price
FROM import_clothes_buffer
WHERE sku IS NULL 
   OR brand IS NULL 
   OR model_name IS NULL 
   OR size IS NULL 
   OR color IS NULL 
   OR retail_price IS NULL;

--Автозаполнение пропусков
SELECT 
    COALESCE(sku, 'Артикул не указан') AS validated_sku,
    COALESCE(brand, 'Бренд не указан') AS validated_brand,
    COALESCE(model_name, 'Модель не указана') AS validated_model,
    COALESCE(category, 'Категория не указана') AS validated_category,
    COALESCE(size, 'Размер не указан') AS validated_size,
    COALESCE(color, 'Цвет не указан') AS validated_color,
    COALESCE(retail_price, 0.00) AS validated_price
FROM import_clothes_buffer;

--Обнаружение дубликатов по артикулу

SELECT sku, COUNT(*)
FROM import_clothes_buffer
GROUP BY sku
HAVING COUNT(*) > 1;


--Обнаружение выбросов

SELECT sku, brand, model_name, retail_price
FROM import_clothes_buffer
WHERE retail_price > 40000;


-- Преобразование типов данных (STR_TO_DATE,REPLACE)

SELECT sku, brand, model_name, 
       STR_TO_DATE(delivery_date, '%d.%m.%Y') AS converted_date,
       REPLACE(retail_price, ',', '.') AS validated_price
FROM import_clothes_buffer;

--Вычисление описательных статистик (среднее значение, стандартное отклонение, мода)

SELECT 
    AVG(retail_price) AS average_price,
    STDDEV(retail_price) AS standard_deviation,
    MIN(retail_price) AS minimum_price,
    MAX(retail_price) AS maximum_price,
FROM import_clothes_buffer;

--Мода

SELECT 
    retail_price AS mode_price, 
    COUNT(retail_price) AS frequency
FROM 
    import_clothes_buffer
GROUP BY 
    retail_price
ORDER BY 
    frequency DESC
LIMIT 1;

--Ранжирование цен товаров по убыванию с помощью оконной функции (DENSE_RANK)

SELECT 
    DENSE_RANK() OVER w AS rank, --3)применнеие функции ранжирования поверх окна (уже по убыв сорт.)
                                 --и проставляет ранги в новую колонку rank
    sku, brand, model_name, retail_price --4)
FROM import_clothes_buffer --1)
WINDOW w AS (ORDER BY retail_price DESC) --2)создал окно w с параметром: сортировка по убыванию цены
ORDER BY rank, sku;               --5) сортировка отчета по ранган, если записей с одним рангом >1 
                                  --сортируется по артиулу

--Ранжированеи цен с разбиением на группы 

SELECT
  ntile(3) OVER w AS tile,
  sku, brand, model_name, retail_price
FROM import_clothes_buffer
WINDOW w AS (ORDER BY retail_price DESC);
ORDER BY retail_price DESC, sku;


--Нахождение разницы по ценам в процентах внутри категорий, использовал partition by 

WITH buffer AS (      --создал временную таблицу buffer которая будет хранить рез запроса - таблицу 
    SELECT sku, brand, model_name, category, retail_price,
           LAG(retail_price, 1) OVER w AS prev --поверх окна применяем лаг и добавляется колонка с прошлой ценой
    FROM import_clothes_buffer
    WINDOW w AS (PARTITION BY category ORDER BY retail_price ASC) --создаем окно где делим на секции по видам одежды 
)                                                                 --внутри каждой секции разделили по возрастанию
SELECT 
    category, sku, brand, model_name, retail_price,
    ROUND(((retail_price - prev) * 100.0 / retail_price), 2) AS price_diff_percent
FROM buffer
ORDER BY category, retail_price ASC;
 

--то есть таблица buffer хранит таблицу в которой товары раскиданы по категориям (секциям) в них же отсортированны --по возрастанию цены и новая колонка с использованием функции лаг хранит цену предыдущего товара
--потом просто берутся эти данные из буфферной таблицы и считает процент 






