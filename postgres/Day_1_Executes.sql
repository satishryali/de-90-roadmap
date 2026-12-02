-- 1. Create the sales table with 6 columns
CREATE TABLE IF NOT EXISTS sales (
    sale_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    category VARCHAR(50) NOT NULL,
    quantity INT NOT NULL CHECK (quantity > 0),
    unit_price NUMERIC(10, 2) NOT NULL CHECK (unit_price >= 0),
    sale_date DATE NOT NULL DEFAULT CURRENT_DATE
);

-- 2. Insert 5 rows of sample data
INSERT INTO sales (product_name, category, quantity, unit_price, sale_date)
VALUES 
    ('Wireless Mouse', 'Electronics', 2, 1299.00, '2026-11-25'),
    ('Mechanical Keyboard', 'Electronics', 1, 4500.50, '2026-11-26'),
    ('Ergonomic Office Chair', 'Furniture', 1, 12500.00, '2026-11-27'),
    ('USB-C Hub', 'Accessories', 3, 1850.00, '2026-11-28'),
    ('Laptop Stand', 'Accessories', 2, 999.99, '2026-11-30');
