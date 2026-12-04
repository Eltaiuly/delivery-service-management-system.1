DROP TABLE IF EXISTS delivery_issues;
DROP TABLE IF EXISTS customer_feedback;
DROP TABLE IF EXISTS courier_shifts;
DROP TABLE IF EXISTS payments;
DROP TABLE IF EXISTS delivery_status_history;
DROP TABLE IF EXISTS deliveries;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS delivery_prices;
DROP TABLE IF EXISTS couriers;
DROP TABLE IF EXISTS vehicles;
DROP TABLE IF EXISTS customer_addresses;
DROP TABLE IF EXISTS delivery_zones;
DROP TABLE IF EXISTS customers;

CREATE TABLE customers (
  customer_id SERIAL PRIMARY KEY,
  full_name VARCHAR(100),
  phone VARCHAR(20),
  email VARCHAR(100)
);

CREATE TABLE delivery_zones (
  zone_id SERIAL PRIMARY KEY,
  zone_name VARCHAR(50),
  center_lat NUMERIC(9,6),
  center_lng NUMERIC(9,6),
  radius_km NUMERIC(5,2)
);

CREATE TABLE customer_addresses (
  address_id SERIAL PRIMARY KEY,
  customer_id INT REFERENCES customers(customer_id),
  zone_id INT REFERENCES delivery_zones(zone_id),
  address_line VARCHAR(200),
  latitude NUMERIC(9,6),
  longitude NUMERIC(9,6)
);

CREATE TABLE vehicles (
  vehicle_id SERIAL PRIMARY KEY,
  plate_number VARCHAR(15),
  vehicle_type VARCHAR(20),
  capacity_kg NUMERIC(6,2)
);

CREATE TABLE couriers (
  courier_id SERIAL PRIMARY KEY,
  full_name VARCHAR(100),
  phone VARCHAR(20),
  vehicle_id INT REFERENCES vehicles(vehicle_id),
  zone_id INT REFERENCES delivery_zones(zone_id),
  status VARCHAR(20),
  rating NUMERIC(3,2)
);

CREATE TABLE courier_shifts (
  shift_id SERIAL PRIMARY KEY,
  courier_id INT REFERENCES couriers(courier_id),
  shift_start TIMESTAMP,
  shift_end TIMESTAMP
);

CREATE TABLE delivery_prices (
  price_id SERIAL PRIMARY KEY,
  zone_id INT REFERENCES delivery_zones(zone_id),
  delivery_type VARCHAR(20),
  base_price NUMERIC(10,2),
  price_per_kg NUMERIC(10,2)
);

CREATE TABLE orders (
  order_id SERIAL PRIMARY KEY,
  customer_id INT REFERENCES customers(customer_id),
  address_id INT REFERENCES customer_addresses(address_id),
  delivery_type VARCHAR(20),
  weight_kg NUMERIC(6,2),
  total_price NUMERIC(10,2),
  status VARCHAR(20),
  created_at TIMESTAMP
);

CREATE TABLE deliveries (
  delivery_id SERIAL PRIMARY KEY,
  order_id INT REFERENCES orders(order_id),
  courier_id INT REFERENCES couriers(courier_id),
  assigned_at TIMESTAMP,
  picked_up_at TIMESTAMP,
  delivered_at TIMESTAMP,
  expected_at TIMESTAMP,
  status VARCHAR(20)
);

CREATE TABLE delivery_status_history (
  history_id SERIAL PRIMARY KEY,
  delivery_id INT REFERENCES deliveries(delivery_id),
  status VARCHAR(20),
  changed_at TIMESTAMP,
  note VARCHAR(200)
);

CREATE TABLE payments (
  payment_id SERIAL PRIMARY KEY,
  order_id INT REFERENCES orders(order_id),
  amount NUMERIC(10,2),
  method VARCHAR(20),
  status VARCHAR(20),
  paid_at TIMESTAMP
);

CREATE TABLE customer_feedback (
  feedback_id SERIAL PRIMARY KEY,
  delivery_id INT REFERENCES deliveries(delivery_id),
  customer_id INT REFERENCES customers(customer_id),
  rating INT CHECK (rating BETWEEN 1 AND 5),
  comment VARCHAR(300)
);

CREATE TABLE delivery_issues (
  issue_id SERIAL PRIMARY KEY,
  delivery_id INT REFERENCES deliveries(delivery_id),
  issue_type VARCHAR(30),
  description VARCHAR(300),
  status VARCHAR(20)
);

INSERT INTO customers (full_name, phone, email) VALUES
('Айдос Нурланов', '+77011111111', 'aidos@mail.kz'),
('Мадина Ахметова', '+77022222222', 'madina@mail.kz'),
('Ержан Султанов', '+77033333333', 'erzhan@mail.kz'),
('Динара Каримова', '+77044444444', 'dinara@mail.kz');

INSERT INTO delivery_zones (zone_name, center_lat, center_lng, radius_km) VALUES
('Центр', 43.238949, 76.889709, 4),
('Север', 43.300000, 76.930000, 5),
('Юго-Запад', 43.210000, 76.830000, 5);

INSERT INTO customer_addresses (customer_id, zone_id, address_line, latitude, longitude) VALUES
(1, 1, 'ул. Абая 10', 43.240000, 76.890000),
(2, 2, 'мкр. Тастак 5', 43.295000, 76.925000),
(3, 3, 'ул. Розыбакиева 120', 43.212000, 76.835000),
(4, 1, 'пр. Достык 50', 43.235000, 76.955000);

INSERT INTO vehicles (plate_number, vehicle_type, capacity_kg) VALUES
('123ABC02', 'car', 300),
('456DEF02', 'scooter', 30),
('789GHI02', 'bike', 15),
('321JKL02', 'van', 1000);

INSERT INTO couriers (full_name, phone, vehicle_id, zone_id, status, rating) VALUES
('Ермек Бекеев', '+77051000001', 1, 1, 'available', 4.80),
('Арман Сейтов', '+77051000002', 2, 1, 'available', 4.50),
('Талгат Омаров', '+77051000003', 3, 2, 'available', 4.90),
('Бауыржан Ким', '+77051000004', 4, 3, 'available', 4.20);

INSERT INTO courier_shifts (courier_id, shift_start, shift_end) VALUES
(1, '2026-12-04 08:00', '2026-12-04 18:00'),
(2, '2026-12-04 08:00', '2026-12-04 18:00'),
(3, '2026-12-04 08:00', '2026-12-04 18:00'),
(4, '2026-12-04 08:00', '2026-12-04 18:00');

INSERT INTO delivery_prices (zone_id, delivery_type, base_price, price_per_kg) VALUES
(1, 'standard', 800, 50),
(1, 'express', 1500, 80),
(2, 'standard', 1000, 60),
(2, 'express', 1800, 100),
(3, 'standard', 1200, 70),
(3, 'express', 2000, 120);

INSERT INTO orders (customer_id, address_id, delivery_type, weight_kg, total_price, status, created_at) VALUES
(1, 1, 'standard', 2, 900, 'delivered', '2026-11-29 09:50'),
(2, 2, 'express', 3, 2100, 'delivered', '2026-11-30 10:50'),
(3, 3, 'standard', 5, 1550, 'delivered', '2026-12-01 08:50'),
(4, 4, 'express', 1, 1580, 'delivered', '2026-12-02 14:50'),
(1, 1, 'standard', 4, 1000, 'delivered', '2026-12-03 09:50');

INSERT INTO deliveries (order_id, courier_id, assigned_at, picked_up_at, delivered_at, expected_at, status) VALUES
(1, 1, '2026-11-29 10:00', '2026-11-29 10:20', '2026-11-29 12:00', '2026-11-29 13:00', 'delivered'),
(2, 3, '2026-11-30 11:00', '2026-11-30 11:10', '2026-11-30 12:30', '2026-11-30 12:00', 'delivered'),
(3, 4, '2026-12-01 09:00', '2026-12-01 09:30', '2026-12-01 13:00', '2026-12-01 12:00', 'delivered'),
(4, 2, '2026-12-02 15:00', '2026-12-02 15:05', '2026-12-02 15:50', '2026-12-02 16:00', 'delivered'),
(5, 1, '2026-12-03 10:00', '2026-12-03 10:15', '2026-12-03 12:00', '2026-12-03 13:00', 'delivered');

INSERT INTO delivery_status_history (delivery_id, status, changed_at, note) VALUES
(1, 'delivered', '2026-11-29 12:00', 'ok'),
(2, 'delivered', '2026-11-30 12:30', 'delay'),
(3, 'delivered', '2026-12-01 13:00', 'delay'),
(4, 'delivered', '2026-12-02 15:50', 'ok'),
(5, 'delivered', '2026-12-03 12:00', 'ok');

INSERT INTO payments (order_id, amount, method, status, paid_at) VALUES
(1, 900, 'card', 'paid', '2026-11-29 12:00'),
(2, 2100, 'online', 'paid', '2026-11-30 12:30'),
(3, 1550, 'cash', 'paid', '2026-12-01 13:00'),
(4, 1580, 'card', 'paid', '2026-12-02 15:50'),
(5, 1000, 'cash', 'paid', '2026-12-03 12:00');

INSERT INTO customer_feedback (delivery_id, customer_id, rating, comment) VALUES
(1, 1, 5, 'Быстро и вежливо'),
(2, 2, 3, 'Опоздал'),
(3, 3, 2, 'Долго ждали'),
(4, 4, 5, 'Отлично'),
(5, 1, 4, 'Хорошо');

INSERT INTO delivery_issues (delivery_id, issue_type, description, status) VALUES
(2, 'delay', 'Пробки на дороге', 'resolved'),
(3, 'delay', 'Курьер задержался', 'open');

SELECT a.address_id, z.zone_name, p.delivery_type, p.base_price + p.price_per_kg * 2.5 AS price
FROM customer_addresses a
JOIN delivery_zones z ON z.zone_id = a.zone_id
JOIN delivery_prices p ON p.zone_id = z.zone_id
WHERE a.address_id = 2;

INSERT INTO orders (customer_id, address_id, delivery_type, weight_kg, total_price, status, created_at)
SELECT 2, 2, 'standard', 2.5, p.base_price + p.price_per_kg * 2.5, 'new', '2026-12-04 10:00'
FROM customer_addresses a
JOIN delivery_prices p ON p.zone_id = a.zone_id
WHERE a.address_id = 2 AND p.delivery_type = 'standard';

SELECT * FROM couriers WHERE zone_id = 2 AND status = 'available';

INSERT INTO deliveries (order_id, courier_id, assigned_at, expected_at, status)
VALUES (6, 3, '2026-12-04 10:05', '2026-12-04 13:00', 'assigned');

UPDATE couriers SET status = 'busy' WHERE courier_id = 3;
UPDATE orders SET status = 'assigned' WHERE order_id = 6;
INSERT INTO delivery_status_history (delivery_id, status, changed_at, note)
VALUES (6, 'assigned', '2026-12-04 10:05', 'courier assigned');

UPDATE deliveries SET status = 'picked_up', picked_up_at = '2026-12-04 10:20' WHERE delivery_id = 6;
UPDATE orders SET status = 'in_delivery' WHERE order_id = 6;
INSERT INTO delivery_status_history (delivery_id, status, changed_at, note)
VALUES (6, 'picked_up', '2026-12-04 10:20', 'picked up');

UPDATE deliveries SET status = 'delivered', delivered_at = '2026-12-04 11:30' WHERE delivery_id = 6;
UPDATE orders SET status = 'delivered' WHERE order_id = 6;
UPDATE couriers SET status = 'available' WHERE courier_id = 3;
INSERT INTO delivery_status_history (delivery_id, status, changed_at, note)
VALUES (6, 'delivered', '2026-12-04 11:30', 'delivered');

INSERT INTO customer_feedback (delivery_id, customer_id, rating, comment)
VALUES (6, 2, 5, 'Отлично');

UPDATE couriers
SET rating = (
  SELECT AVG(f.rating)
  FROM customer_feedback f
  JOIN deliveries d ON d.delivery_id = f.delivery_id
  WHERE d.courier_id = couriers.courier_id
)
WHERE courier_id IN (SELECT courier_id FROM deliveries);

SELECT AVG(delivered_at - assigned_at) AS avg_delivery_time
FROM deliveries
WHERE status = 'delivered';

SELECT c.full_name, COUNT(d.delivery_id) AS total_deliveries, c.rating
FROM couriers c
JOIN deliveries d ON d.courier_id = c.courier_id
GROUP BY c.full_name, c.rating
ORDER BY total_deliveries DESC;

SELECT COUNT(*) AS total,
       SUM(CASE WHEN delivered_at > expected_at THEN 1 ELSE 0 END) AS delayed,
       SUM(CASE WHEN delivered_at > expected_at THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS delayed_percent
FROM deliveries
WHERE status = 'delivered';

SELECT z.zone_name, COUNT(o.order_id) AS orders_count, SUM(o.total_price) AS revenue
FROM delivery_zones z
JOIN customer_addresses a ON a.zone_id = z.zone_id
JOIN orders o ON o.address_id = a.address_id
GROUP BY z.zone_name
ORDER BY orders_count DESC;
