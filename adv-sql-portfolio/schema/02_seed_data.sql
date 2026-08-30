-- ============================================================
-- Seed data — small but enough to make every advanced query
-- return meaningful, non-trivial results.
-- ============================================================

-- Categories (self-referencing tree: Electronics > Phones > Smartphones)
INSERT INTO categories (category_id, name, parent_category_id) VALUES
 (1, 'Electronics', NULL),
 (2, 'Phones', 1),
 (3, 'Smartphones', 2),
 (4, 'Accessories', 1),
 (5, 'Home & Kitchen', NULL),
 (6, 'Furniture', 5),
 (7, 'Apparel', NULL),
 (8, 'Men''s Clothing', 7),
 (9, 'Women''s Clothing', 7);
SELECT setval('categories_category_id_seq', 9);

-- Customers with staggered signup dates (needed for cohort analysis)
INSERT INTO customers (customer_id, full_name, email, signup_date) VALUES
 (1,'Aarav Shah','aarav@example.com','2025-01-15'),
 (2,'Diya Mehta','diya@example.com','2025-01-22'),
 (3,'Rohan Iyer','rohan@example.com','2025-02-03'),
 (4,'Isha Kapoor','isha@example.com','2025-02-10'),
 (5,'Vikram Nair','vikram@example.com','2025-03-05'),
 (6,'Sneha Rao','sneha@example.com','2025-03-18'),
 (7,'Karan Malhotra','karan@example.com','2025-04-01'),
 (8,'Priya Desai','priya@example.com','2025-04-20'),
 (9,'Arjun Verma','arjun@example.com','2025-05-08'),
 (10,'Neha Joshi','neha@example.com','2025-05-25');
SELECT setval('customers_customer_id_seq', 10);

-- Products with JSONB attributes
INSERT INTO products (product_id, name, category_id, current_price, attributes) VALUES
 (1,'Pixel 9','3', 79999,'{"color":"black","storage_gb":128}'),
 (2,'iPhone 16','3', 89999,'{"color":"blue","storage_gb":256}'),
 (3,'USB-C Cable','4', 499,'{"length_m":1}'),
 (4,'Wireless Earbuds','4', 3999,'{"color":"white"}'),
 (5,'Office Chair','6', 8999,'{"material":"mesh"}'),
 (6,'Study Desk','6', 12999,'{"material":"wood"}'),
 (7,'Men''s Cotton Shirt','8', 1299,'{"size":"M","color":"white"}'),
 (8,'Women''s Denim Jacket','9', 2599,'{"size":"S","color":"blue"}');
SELECT setval('products_product_id_seq', 8);

-- Price history (one prior price per product to demo SCD)
INSERT INTO product_price_history (product_id, price, effective_from, effective_to) VALUES
 (1, 74999, '2025-01-01', '2025-04-01'),
 (1, 79999, '2025-04-01', NULL),
 (2, 84999, '2025-01-01', '2025-05-01'),
 (2, 89999, '2025-05-01', NULL);

-- Inventory
INSERT INTO inventory (product_id, warehouse_id, quantity_on_hand) VALUES
 (1,1,40),(2,1,25),(3,1,500),(4,1,120),(5,1,15),(6,1,10),(7,1,200),(8,1,80),
 (1,2,10),(2,2,5);

-- Orders spread across months so cohort/retention queries have real shape
INSERT INTO orders (order_id, customer_id, order_date, status) VALUES
 (1,1,'2025-01-20','completed'),
 (2,1,'2025-02-18','completed'),
 (3,1,'2025-04-02','completed'),
 (4,2,'2025-01-25','completed'),
 (5,3,'2025-02-05','completed'),
 (6,3,'2025-03-10','completed'),
 (7,4,'2025-02-12','completed'),
 (8,5,'2025-03-06','completed'),
 (9,5,'2025-03-30','completed'),
 (10,6,'2025-03-20','completed'),
 (11,7,'2025-04-03','completed'),
 (12,8,'2025-04-22','completed'),
 (13,8,'2025-05-15','completed'),
 (14,9,'2025-05-09','completed'),
 (15,10,'2025-05-27','completed');
SELECT setval('orders_order_id_seq', 15);

INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
 (1,1,1,74999),(1,3,2,499),
 (2,4,1,3999),
 (3,1,1,79999),
 (4,2,1,84999),
 (5,7,2,1299),
 (6,5,1,8999),
 (7,8,1,2599),
 (8,6,1,12999),
 (9,3,3,499),
 (10,4,2,3999),
 (11,2,1,89999),
 (12,7,3,1299),
 (13,1,1,79999),
 (14,8,2,2599),
 (15,5,1,8999);

INSERT INTO payments (order_id, amount, method, paid_at) VALUES
 (1,75997,'card','2025-01-20'),
 (2,3999,'upi','2025-02-18'),
 (3,79999,'card','2025-04-02'),
 (4,84999,'card','2025-01-25'),
 (5,2598,'upi','2025-02-05'),
 (6,8999,'card','2025-03-10'),
 (7,2599,'upi','2025-02-12'),
 (8,12999,'card','2025-03-06'),
 (9,1497,'upi','2025-03-30'),
 (10,7998,'card','2025-03-20'),
 (11,89999,'card','2025-04-03'),
 (12,3897,'upi','2025-04-22'),
 (13,79999,'card','2025-05-15'),
 (14,5198,'upi','2025-05-09'),
 (15,8999,'card','2025-05-27');

INSERT INTO returns (order_item_id, quantity_returned, reason) VALUES
 (2, 1, 'wrong size');

INSERT INTO reviews (customer_id, product_id, rating, body) VALUES
 (1,1,5,'Great phone, fast delivery.'),
 (2,2,4,'Good but pricey.'),
 (5,6,5,'Sturdy desk, easy to assemble.');
