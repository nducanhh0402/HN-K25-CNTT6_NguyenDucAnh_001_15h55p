create database huhu;
use huhu;

-- Bảng 1: Shippers 
create table Shippers (
    driver_id int primary key,
    full_name varchar(100) not null,
    phone_number varchar(15) unique not null,
    license_type varchar(10),
    rating decimal(3,1) default 5.0 check (rating >= 0.0 and rating <= 5.0)
);

-- Bảng 2: Vehicle_Details 
create table Vehicle_Details (
    vehicle_id int primary key,
    driver_id int,
    license_plate varchar(20) unique not null,
    vehicle_type enum('Truck', 'Motorbike', 'Container') not null,
    max_payload int check (max_payload > 0),
    foreign key (driver_id) references Shippers(driver_id) on delete cascade
);

-- Bảng 3: Shipments 
create table Shipments (
    shipment_id int primary key,
    product_name varchar(200) not null,
    actual_weight decimal(10,2) check (actual_weight > 0),
    shipment_value decimal(15,2),
    shipment_status enum('In Transit', 'Delivered', 'Returned') not null
);

-- Bảng 4: Delivery_Orders 
create table Delivery_Orders (
    order_id int primary key,
    shipment_id int,
    driver_id int,
    vehicle_id int,
    assigned_time date default current_timestamp,
    shipping_fee decimal(15,2),
    order_status enum('Pending', 'Processing', 'Finished', 'Cancelled') not null,
    foreign key (shipment_id) references Shipments(shipment_id),
    foreign key (driver_id) references Shippers(driver_id),
    foreign key (vehicle_id) references Vehicle_Details(vehicle_id)
);

-- Bảng 5: Delivery_Log 
create table Delivery_Log (
    log_id int primary key auto_increment,
    order_id int,
    current_location varchar(255),
    log_time datetime,
    note TEXT,
    foreign key (order_id) references Delivery_Orders(order_id) on delete cascade
);


-- Dữ liệu
insert into Shippers (driver_id, full_name, phone_number, license_type, rating) value
(1, 'Nguyen Van An', '0901234567', 'C', 4.8),
(2, 'Tran Thi Binh', '0912345678', 'A2', 5.0),
(3, 'Le Hoang Nam', '0983456789', 'FC', 4.2),
(4, 'Pham Minh Duc', '0354567890', 'B2', 4.9),
(5, 'Hoang Quoc Viet', '0775678901', 'C', 4.7);

insert into Vehicle_Details (vehicle_id, driver_id, license_plate, vehicle_type, max_payload) value
(101, 1, '29C-123.45', 'Truck', 3500),
(102, 2, '59A-888.88', 'Motorbike', 500),
(103, 3, '15R-999.99', 'Container', 32000),
(104, 4, '30F-111.22', 'Truck', 1500),
(105, 5, '43C-444.55', 'Truck', 5000);

insert into Shipments (shipment_id, product_name, actual_weight, shipment_value, shipment_status) value
(5001, 'Smart TV Samsung 55 inch', 25.5, 15000000, 'In Transit'),
(5002, 'Laptop Dell XPS', 2.0, 35000000, 'Delivered'),
(5003, 'Máy nén khí công nghiệp', 450.0, 120000000, 'In Transit'),
(5004, 'Thùng trái cây nhập khẩu', 115.0, 2500000, 'Returned'),
(5005, 'Máy giặt LG Inverter', 70.0, 9500000, 'In Transit');

insert into Delivery_Orders (order_id, shipment_id, driver_id, vehicle_id, assigned_time, shipping_fee, order_status) value
(9001, 5001, 1, 101, '2024-05-20 08:00:00', 2000000, 'Processing'),
(9002, 5002, 2, 102, '2024-05-20 09:30:00', 3500000, 'Finished'),
(9003, 5003, 3, 103, '2024-05-20 10:15:00', 2500000, 'Processing'),
(9004, 5004, 5, 104, '2024-05-21 07:00:00', 1500000, 'Finished'),
(9005, 5005, 4, 105, '2024-05-21 08:45:00', 2500000, 'Pending');

insert into Delivery_Log (log_id, order_id, current_location, log_time, note)  value
(1, 9001, 'Kho tổng (Hà Nội)', '2024-05-20 08:15:00', 'Rời kho'),
(2, 9001, 'Trạm thu phí Phủ Lý', '2024-05-20 10:00:00', 'Đang giao'),
(3, 9002, 'Quận 1, TP.HCM', '2024-05-20 10:30:00', 'Đã đến điểm đích'),
(4, 9003, 'Cảng Hải Phòng', '2024-05-21 11:00:00', 'Rời kho'),
(5, 9004, 'Kho hoàn hàng (Đà Nẵng)', '2024-05-21 14:00:00', 'Đã nhập kho trả hàng');

update Delivery_Orders do
join Shipments s on do.shipment_id = s.shipment_id
set do.shipping_fee = do.shipping_fee * 1.10
where do.order_status = 'Finished' and s.actual_weight > 100;

delete from Delivery_Log 
where log_time < '2024-05-21 00:00:00';

-- PHẦN 2: TRUY VẤN DỮ LIỆU CƠ BẢN
-- Câu 1:
select license_plate, vehicle_type, max_payload
from Vehicle_Details
where max_payload > 5000 or vehicle_type = 'Container';

-- Câu 2:
select full_name, phone_number
from Shippers
where rating between 4.5 and 5.0 and phone_number like '090%';

-- Câu 3:
select 
shipment_id,
product_name,
actual_weight,
shipment_value,
shipment_status
from Shipments
order by shipment_value desc
limit 2 offset 2;


-- PHẦN 3: TRUY VẤN DỮ LIỆU NÂNG CAO
-- Câu 1: 
select 
    s.full_name as driver_name, 
    sh.shipment_id, 
    sh.product_name, 
    do.shipping_fee, 
    do.assigned_time
from Delivery_Orders do
join Shippers s on do.driver_id = s.driver_id
join Shipments sh on do.shipment_id = sh.shipment_id;

-- Câu 2: 
select 
    s.full_name, 
    SUM(do.shipping_fee) as total_shipping_fee
from Shippers s
join Delivery_Orders do on s.driver_id = do.driver_id
group by s.driver_id, s.full_name
having total_shipping_fee > 3000000;

-- Câu 3: 
select *
from Shippers
where rating = (select MAX(rating) from Shippers);

-- PHẦN 4: INDEX VÀ VIEW
-- Câu 1: 
create index idx_shipment_status_value on Shipments (shipment_status, shipment_value);

-- Câu 2:
create or replace view vw_driver_performance as
select
    s.full_name, 
    COUNT(do.order_id) as total_orders_received, 
    SUM(do.shipping_fee) as total_revenue
from Shippers s
left join Delivery_Orders do on s.driver_id = do.driver_id and do.order_status <> 'Cancelled'
group by s.driver_id, s.full_name;

-- PHẦN 5: TRIGGER
-- Câu 1: 
DELIMITER $$
create trigger trg_after_delivery_finish
after update on Delivery_Orders
for each row 
begin
    if new.order_status = 'Finished' and old.order_status <> 'Finished' then
end$$
DELIMITER ;

-- Câu 2: 
DELIMITER $$
create trigger trg_update_driver_rating
after update on Delivery_Orders
for each row
begin
