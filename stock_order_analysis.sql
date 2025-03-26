CREATE DATABASE Stock_order_analysis;


USE stock_order_analysis;
SELECT 
    *
FROM
    date_wise_report;
    
SELECT 
    *
FROM
    order_status;
    
ALTER TABLE date_wise_report ADD PRIMARY KEY(sale_id);

-- to calculate the Stock count & work order count based on  order_id

CREATE TABLE stock_order (SELECT order_id, COUNT(order_type) AS stock_order_count FROM
    order_status
WHERE
    order_type = 'stock'
GROUP BY (order_id));


CREATE TABLE work_order (SELECT order_id,COUNT(order_type) AS work_order_count FROM
    order_status
WHERE
    order_type = 'work_order'
GROUP BY (order_id));



CREATE TABLE merge1 (SELECT s.*,w.work_order_count FROM
    stock_order s
        LEFT JOIN
    work_order w ON s.order_id = w.order_id) UNION (SELECT 
    s.*,w.work_order_count
FROM
    stock_order s
        RIGHT JOIN
    work_order w ON s.order_id = w.order_id);
    

 UPDATE merge1 
SET 
    stock_order_count = 0
WHERE
    stock_order_count is NULL;
   

UPDATE merge1 
SET 
    work_order_count = 0
WHERE
    work_order_count is NULL;
    
select * from merge1;

-- TO CALCULATE WORK ORDER PENDING STATUS

ALTER TABLE merge1 ADD work_order_pending_status INT;

CREATE TABLE Pending_status_count (SELECT *,
    (stock_order_count - work_order_count) AS work_order_pending_status FROM
    merge1);

CREATE TABLE pending_status_condition (SELECT *,
    CASE
        WHEN work_order_pending_status = 0 THEN 'work order closed'
        WHEN work_order_pending_status > 0 THEN 'Order Pending'
        ELSE 'No Update'
    END AS work_order_closed_or_not FROM
    pending_status_count);


-- to create a second table while using join
-- Table 1 – order_status        Table 2 - Date_wise _supplier

    
    CREATE TABLE order_supplier_report 
    (SELECT D.*,
    O.trans,
    O.negative,
    o.Order_id,
    o.order_type,
    o.assembly_supplier,
    o.ref,
    o.description FROM
	order_status o
        LEFT JOIN
	date_wise_report D ON d.sale_id = o.sale_id)
    UNION
    (SELECT D.*,
    O.trans,
    O.negative,
    o.Order_id,
    o.order_type,
    o.assembly_supplier,
    o.ref,
    o.description FROM
	order_status o
        RIGHT JOIN
	date_wise_report D ON d.sale_id = o.sale_id);
    

delimiter //
CREATE PROCEDURE STOCK_ORDER_ANALYSIS()
BEGIN
	SELECT * FROM stock_order;
	SELECT 
    *
FROM
    work_order;
SELECT 
    *
FROM
    merge1;
SELECT 
    *
FROM
    pending_status_count;
SELECT 
    *
FROM
    pending_status_condition;
SELECT 
    *
FROM
    order_supplier_report;
    
SELECT 
    sale_date,
    COUNT(qty) AS Date_wise_quantity,
    COUNT(order_id) AS order_id_count
FROM
    order_supplier_report
GROUP BY sale_date;

SELECT 
    Order_id,
    SUBSTRING_INDEX(buyer_name, ',', - 1) AS First_name,
    SUBSTRING_INDEX(buyer_name, ',', 1) AS Last_name
FROM
    order_supplier_report;

END //
delimiter ;

CALL STOCK_ORDER_ANALYSIS;


