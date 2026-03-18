CREATE EXTENSION IF NOT EXISTS "pgcrypto";

CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    email TEXT UNIQUE NOT NULL,
    password_hash TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE products (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    description TEXT,
    price NUMERIC(10,2) NOT NULL,
    attributes JSONB,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE orders (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID,
    status TEXT,
    total_amount NUMERIC(10,2),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE order_items (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    order_id UUID,
    product_id UUID,
    quantity INTEGER,
    price NUMERIC(10,2)
);

INSERT INTO users (name, email, password_hash)
VALUES 
('Alice', 'alice@mail.com', 'pass'),
('Bob', 'bob@mail.com', 'pass');

INSERT INTO products (name, price, attributes)
VALUES 
('Shoes', 100, '{"brand":"Nike"}'),
('Watch', 200, '{"brand":"Titan"}');

INSERT INTO orders (user_id, status, total_amount)
SELECT id, 'paid', 300 FROM users;

INSERT INTO order_items (order_id, product_id, quantity, price)
SELECT o.id, p.id, 2, p.price
FROM orders o, products p
LIMIT 2;

WITH monthly_sales AS (
    SELECT 
        DATE_TRUNC('month', created_at) AS month,
        SUM(total_amount) AS total_sales
    FROM orders
    WHERE status = 'paid'
    GROUP BY month
)
SELECT * FROM monthly_sales
ORDER BY month;

WITH product_sales AS (
    SELECT 
        p.name,
        SUM(oi.quantity) AS total_sold
    FROM order_items oi
    JOIN products p ON oi.product_id = p.id
    GROUP BY p.name
)
SELECT 
    name,
    total_sold,
    RANK() OVER (ORDER BY total_sold DESC) AS rank
FROM product_sales;

WITH customer_spending AS (
    SELECT 
        u.name,
        SUM(o.total_amount) AS total_spent
    FROM users u
    JOIN orders o ON u.id = o.user_id
    WHERE o.status = 'paid'
    GROUP BY u.name
)
SELECT 
    name,
    total_spent,
    RANK() OVER (ORDER BY total_spent DESC) AS rank
FROM customer_spending;

SELECT 
    created_at,
    total_amount,
    SUM(total_amount) OVER (ORDER BY created_at) AS running_total
FROM orders;