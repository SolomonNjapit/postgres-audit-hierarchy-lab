-- ============================================
-- Self-Referencing Category Hierarchy
-- ============================================

CREATE TABLE IF NOT EXISTS categories (
    category_id   SERIAL PRIMARY KEY,
    name          TEXT NOT NULL,
    parent_id     INTEGER REFERENCES categories(category_id) ON DELETE CASCADE
);

-- Sample data:
-- Electronics
-- ├── Computers
-- │    └── Laptops
-- └── Phones

INSERT INTO categories (name, parent_id) VALUES ('Electronics', NULL);

INSERT INTO categories (name, parent_id)
VALUES ('Computers', (SELECT category_id FROM categories WHERE name = 'Electronics'));

INSERT INTO categories (name, parent_id)
VALUES ('Phones', (SELECT category_id FROM categories WHERE name = 'Electronics'));

INSERT INTO categories (name, parent_id)
VALUES ('Laptops', (SELECT category_id FROM categories WHERE name = 'Computers'));
