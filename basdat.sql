-- Active: 1779671935356@@127.0.0.1@3307@classicmodels@classicmodels@mysqlsampledatabase@classicmodels
#----------------------------------------------------PRAKTIKUM 6--------------------------------------------------
select customers.*, payments.amount from customers
inner join payments on customers.customerNumber = payments.customerNumber
where amount > 20000;

select customers.customerName, city, payments.checkNumber from customers
join payments on customers.`customerNumber` = payments.`customerNumber`
where amount between 20000 and 50000;

select concat(firstName, ' ', lastName) as employeeName, customers.customerName from employees
inner join customers on employees.`employeeNumber` = customers.`salesRepEmployeeNumber`;

select products.productName, products.buyPrice, orderdetails.orderNumber from orders
join orderdetails on orders.`orderNumber` = orderdetails.`orderNumber`
join products on orderdetails.`productCode` = products.`productCode`;

select concat(firstName, ' ', lastName) as employeeName, customers.`customerName` from employees
left join customers on employees.`employeeNumber` = customers.`salesRepEmployeeNumber`
where customerName is null;

select customers.customerName, products.`productName` from customers
join orders on customers.`customerNumber` = orders.`customerNumber`
join orderdetails on orders.`orderNumber` = orderdetails.`orderNumber`
join products on orderdetails.`productCode` = products.`productCode`;

select customers.`customerName`, orders.* from orders
join customers on orders.`customerNumber` = customers.`customerNumber`;

select customers.customerName, employees.* from employees
left join customers on customers.`salesRepEmployeeNumber` = employees.`employeeNumber`;

select products.*, orders.* from products
join orderdetails on products.`productCode` = orderdetails.`productCode`
join orders on orderdetails.`orderNumber` = orders.`orderNumber`;

SELECT orders.*, orderdetails.* from orders
INNER join orderdetails on orders.`orderNumber` = orderdetails.`orderNumber`;

select customers.*
from (select MAX(amount) from payments);

#----------------------------------------------------PRAKTIKUM 7--------------------------------------------------
#Data lengkap Customer yang paling berkontribusi dalam payment  
select *
from customers
where `customerNumber` in (
    select `customerNumber`
    from payments
    where amount = (select MAX(amount) from payments)
);

#Tampilkan customer.city, dan nilai maksimal pembelian 
select city, MAX(payments.amount) as maksimal_pembelian
from customers
join payments on payments.`customerNumber` = customers.`customerNumber`
GROUP BY city;

#Tampilkan jumlah customer yang ditangani setiap employee
select concat(firstName, ' ', lastName) as employeeName, (
    select count(*) 
    from customers 
    where customers.`salesRepEmployeeNumber` = employees.`employeeNumber`) as jumlah_customer
from employees; 

#Tampilkan seluruh nama customer yang memiliki jumlah pembelian terkecil 
SELECT `customerName`, concat(`contactFirstName`, ' ', `contactLastName`) as fullContactName
FROM customers
where `customerNumber` in (
    select `customerNumber`
    from payments
    where amount = (select min(amount) from payments)
);

#Tampilkan seluruh nama employee yang menangani customer dengan credit limit tertinggi 
select concat(firstName, ' ', lastName) as employeeName
from employees
where `employeeNumber` in (
    SELECT `salesRepEmployeeNumber`
    from customers
    where `creditLimit` = (select max(`creditLimit`) from customers)
);

#Tampilkan seluruh nama employee yang menangani customer dalam kota yang sama
select CONCAT(firstName, ' ', lastName) as EmployeeName
from employees
where `employeeNumber` in (
    select `salesRepEmployeeNumber`
    from customers
    where city in (
        select city
        from offices
        where offices.`officeCode` = employees.`officeCode`
    )
);

#Tampilkan nama dan kota customer yang mengalami keterlambatan pengiriman barang
SELECT `customerName`, city
from customers
where EXISTS (
    select `customerNumber`
    from orders
    where customers.`customerNumber` = orders.`customerNumber` AND (DATEDIFF(`requiredDate`, `shippedDate`)) < 0
);

#----------------------------------------------------PRAKTIKUM 8--------------------------------------------------
#Buat Views untuk data data berikut
#Data lengkap Customer yang paling berkontribusi dalam payment 
create view customer_berkontribusi as
select * from customers where `customerNumber` in (
    select `customerNumber`
    from payments
    where amount = (select max(amount) from payments)
);

select * from customer_berkontribusi;

#Tampilkan customer.city, dan nilai maksimal pembelian 
create view nilai_per_kota as
select city, MAX(payments.amount) as maksimal_pembelian
from customers
join payments on payments.`customerNumber` = customers.`customerNumber`
GROUP BY city;

select * from nilai_per_kota;

#Tampilkan jumlah customer yang ditangani setiap employee
create view pembeli_per_pegawai as
select CONCAT(firstName, ' ', lastName) as nama_pegawai, (
    select COUNT(*)
    from customers
    where customers.`salesRepEmployeeNumber` = employees.`employeeNumber`
) as jumlah_customer
from employees;

select * from pembeli_per_pegawai;

#Tampilkan seluruh nama customer yang memiliki jumlah pembelian terkecil
create view customer_pembelian_terkecil as
select `customerName`, CONCAT(`contactFirstName`, ' ', `contactLastName`) as fullContactName
from customers
where `customerNumber` IN (
    select `customerNumber`
    FROM payments
    where amount = (select MIN(amount) from payments)
);

select * from customer_pembelian_terkecil;

SHOW FULL TABLES WHERE Table_type = 'VIEW';
DROP VIEW nilai_per_kota;
#Buat Stored Procedures untuk:
#Menambah stok produk dengan parameter productcode dan jumlah stok 
DELIMITER //
create Procedure
penambahan_stok_produk(IN prod_id varchar(15), 
IN stok_baru SMALLINT(6))
BEGIN
    IF EXISTS (SELECT * FROM products where `productCode` = prod_id) THEN
        update products
        set `quantityInStock` = `quantityInStock` + stok_baru
        where `productCode` = prod_id;
    END IF;
END //
DELIMITER ;

CALL penambahan_stok_produk('S10_1678', 1);

select * from products;

#Menambah Customer baru dengan parameter yang sesuai 
DELIMITER //
CREATE PROCEDURE
tambah_customer(IN custnum INT(11), IN custname VARCHAR(50), IN contactLN VARCHAR(50), IN contactFN VARCHAR(50),
IN phone varchar(50), IN adrline1 varchar(50), IN adrline2 VARCHAR(50), IN city varchar(50), IN stat varchar(50), IN postcode VARCHAR(15), country varchar(50),
IN salesRepEmpNum int(11), IN credlim DECIMAL(10,2))
BEGIN
    INSERT into customers VALUES (custnum, custname, contactLN, contactFN, phone, adrline1, adrline2, city, stat, postcode, country,
    salesRepEmpNum, credlim);
END //
DELIMITER ;
CALL tambah_customer(497, 'Aldi Burgers', 'Taher', 'Aldi', '(+62) 8123456', 'Solo st., 67', NULL, 'Jakarta', NULL, '1234', 'IND', 1401, 100000.00);

SELECT * from customers;

#Menambah payment baru dengan parameter yang sesuai
DELIMITER //
CREATE PROCEDURE
payment_baru(IN p_custId int(11), p_checkNum varchar(50), p_payDate date, p_amount decimal(10,2))
begin
    insert into payments (customerNumber, checkNumber, paymentDate, amount) values (
        p_custId, p_checkNum, p_payDate, p_amount
        );
END //
DELIMITER ;

CALL payment_baru(496, 'AK90050', '2005-01-13', 52166.00);

delete FROM payments where `checkNumber` = 'AK90050';

select * from payments;

SHOW PROCEDURE STATUS;

#Buat Trigger untuk:
#Mengurangi stok produk tertentu setiap ada order masuk (sesuai kuantitas produk)
select * from products;
select * from orders;
select * from orderdetails;
delete from orders where `orderNumber` = 10426;
delete from orderdetails where `orderNumber` = 10426;

show TRIGGERs from classicmodels;
DROP TRIGGER update_stok;
DROP TRIGGER record_stok_habis;
DROP TRIGGER update_baranghabis;

DELIMITER //
create Trigger update_stok
AFTER INSERT on orderdetails
for EACH ROW
begin
    DECLARE u_stock SMALLINT(6);

    SELECT `quantityInStock` INTO u_stock
    from products
    where `productCode` = NEW.`productCode`;

    IF (u_stock <= 0) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Produk Habis!';
    END If;

    IF (u_stock > 0) THEN
        IF (NEW.`quantityOrdered` > u_stock) THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Stock kurang!';
        ELSE 
            UPDATE products
            set `quantityInStock` = `quantityInStock` - NEW.`quantityOrdered`
            WHERE `productCode` = NEW.`productCode`;
        END IF;
    END IF;
END //
DELIMITER ;
INSERT into orders VALUES (
    10426, '2005-02-13', '2005-02-18', NULL, 'In Process', NULL, 124
);
INSERT into orderdetails values (
    10426, 'S24_2000', 15, 63.98, 6
);

update products
set `quantityInStock` = `quantityInStock` + 15
where `productCode` = 'S24_2000';

#Membuat record baru dalam tabel baru (BarangHabis (productCode, dateHabis) setiap ada barang yang stoknya habis
Create Table BarangHabis (
    productCode VARCHAR(15),
    dateHabis date
);

DELIMITER //
create trigger record_stok_habis
after update on products
for EACH row
BEGIN
    DECLARE o_date date;

    IF (NEW.quantityInStock = 0) THEN
        SELECT orders.`orderDate` INTO o_date
        FROM orders
        JOIN orderdetails on orders.`orderNumber` = orderdetails.`orderNumber`
        where `productCode` = NEW.`productCode`
        ORDER BY orders.`orderNumber` DESC
        LIMIT 1;

        INSERT INTO BarangHabis (`productCode`, `dateHabis`)
        VALUES (NEW.`productCode`, o_date);
    END IF;
END //
DELIMITER ;
delete from baranghabis where `productCode` = 'S24_2000';
SELECT * from baranghabis;
 
#Menghapus record dalam tabel BarangHabis ketika ada stok baru dalam sebuah produk tertentu
DELIMITER //
create TRIGGER update_baranghabis
after update on products
for each ROW
BEGIN
    IF (OLD.quantityInStock = 0 AND NEW.quantityInStock > 0) THEN
        delete from baranghabis
        where `productCode` = NEW.`productCode`;
    END IF;
END //
DELIMITER ;

select * from products WHERE `productCode` = 'S24_2000';

select * from baranghabis;

update products
set `quantityInStock` = `quantityInStock` + 5
where `productCode` = 'S24_2000';
