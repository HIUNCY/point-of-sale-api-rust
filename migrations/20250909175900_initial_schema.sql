-- PostgreSQL Schema untuk Sistem POS Warung Sembako
-- Created based on API Documentation

-- Create enum types
CREATE TYPE payment_method_enum AS ENUM ('cash', 'transfer', 'debt');
CREATE TYPE transaction_status_enum AS ENUM ('completed', 'pending', 'cancelled');
CREATE TYPE debt_status_enum AS ENUM ('active', 'partial', 'paid', 'overdue');
CREATE TYPE stock_movement_type_enum AS ENUM ('in', 'out', 'adjustment');
CREATE TYPE stock_status_enum AS ENUM ('adequate', 'low', 'out_of_stock');

-- ===========================
-- TABEL MASTER DATA
-- ===========================

-- Tabel Produk
CREATE TABLE products (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    category VARCHAR(100) NOT NULL,
    price INTEGER NOT NULL CHECK (price >= 0), -- Harga dalam rupiah
    unit VARCHAR(50) NOT NULL, -- kg, botol, pcs, dll
    stock DECIMAL(10,2) NOT NULL DEFAULT 0 CHECK (stock >= 0),
    min_stock DECIMAL(10,2) NOT NULL DEFAULT 0 CHECK (min_stock >= 0),
    purchase_price INTEGER DEFAULT 0 CHECK (purchase_price >= 0),
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP NOT NULL
);

-- Tabel Pelanggan
CREATE TABLE customers (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    phone VARCHAR(20),
    address TEXT,
    total_debt INTEGER DEFAULT 0 CHECK (total_debt >= 0),
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Tabel Supplier
CREATE TABLE suppliers (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    contact_person VARCHAR(255),
    phone VARCHAR(20),
    address TEXT,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- ===========================
-- TABEL TRANSAKSI
-- ===========================

-- Tabel Transaksi Penjualan
CREATE TABLE transactions (
    id SERIAL PRIMARY KEY,
    transaction_number VARCHAR(50) UNIQUE NOT NULL,
    customer_id INTEGER REFERENCES customers(id) ON DELETE SET NULL,
    subtotal INTEGER NOT NULL CHECK (subtotal >= 0),
    total INTEGER NOT NULL CHECK (total >= 0),
    payment_method payment_method_enum NOT NULL DEFAULT 'cash',
    amount_paid INTEGER DEFAULT 0 CHECK (amount_paid >= 0),
    change_amount INTEGER DEFAULT 0 CHECK (change_amount >= 0),
    is_debt BOOLEAN DEFAULT FALSE,
    status transaction_status_enum DEFAULT 'completed',
    notes TEXT,
    cashier_name VARCHAR(255),
    transaction_date TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Tabel Item Transaksi
CREATE TABLE transaction_items (
    id SERIAL PRIMARY KEY,
    transaction_id INTEGER NOT NULL REFERENCES transactions(id) ON DELETE CASCADE,
    product_id INTEGER NOT NULL REFERENCES products(id) ON DELETE RESTRICT,
    product_name VARCHAR(255) NOT NULL, -- Snapshot nama produk saat transaksi
    quantity DECIMAL(10,2) NOT NULL CHECK (quantity > 0),
    unit_price INTEGER NOT NULL CHECK (unit_price >= 0),
    total_price INTEGER NOT NULL CHECK (total_price >= 0),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- ===========================
-- TABEL HUTANG PIUTANG
-- ===========================

-- Tabel Hutang
CREATE TABLE debts (
    id SERIAL PRIMARY KEY,
    customer_id INTEGER NOT NULL REFERENCES customers(id) ON DELETE CASCADE,
    transaction_id INTEGER REFERENCES transactions(id) ON DELETE SET NULL,
    original_amount INTEGER NOT NULL CHECK (original_amount > 0),
    remaining_amount INTEGER NOT NULL CHECK (remaining_amount >= 0),
    status debt_status_enum DEFAULT 'active',
    due_date DATE,
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Tabel Pembayaran Hutang
CREATE TABLE debt_payments (
    id SERIAL PRIMARY KEY,
    debt_id INTEGER NOT NULL REFERENCES debts(id) ON DELETE CASCADE,
    amount INTEGER NOT NULL CHECK (amount > 0),
    payment_method payment_method_enum DEFAULT 'cash',
    payment_date TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- ===========================
-- TABEL STOK & SUPPLIER
-- ===========================

-- Tabel Pembelian dari Supplier
CREATE TABLE purchases (
    id SERIAL PRIMARY KEY,
    supplier_id INTEGER REFERENCES suppliers(id) ON DELETE SET NULL,
    supplier_name VARCHAR(255) NOT NULL, -- Snapshot nama supplier
    purchase_number VARCHAR(50) UNIQUE,
    purchase_date DATE NOT NULL,
    total_cost INTEGER NOT NULL CHECK (total_cost >= 0),
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Tabel Item Pembelian
CREATE TABLE purchase_items (
    id SERIAL PRIMARY KEY,
    purchase_id INTEGER NOT NULL REFERENCES purchases(id) ON DELETE CASCADE,
    product_id INTEGER NOT NULL REFERENCES products(id) ON DELETE RESTRICT,
    product_name VARCHAR(255) NOT NULL,
    quantity DECIMAL(10,2) NOT NULL CHECK (quantity > 0),
    purchase_price INTEGER NOT NULL CHECK (purchase_price >= 0),
    selling_price INTEGER NOT NULL CHECK (selling_price >= 0),
    total_cost INTEGER NOT NULL CHECK (total_cost >= 0),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Tabel Pergerakan Stok
CREATE TABLE stock_movements (
    id SERIAL PRIMARY KEY,
    product_id INTEGER NOT NULL REFERENCES products(id) ON DELETE CASCADE,
    transaction_id INTEGER REFERENCES transactions(id) ON DELETE SET NULL,
    purchase_id INTEGER REFERENCES purchases(id) ON DELETE SET NULL,
    movement_type stock_movement_type_enum NOT NULL,
    quantity DECIMAL(10,2) NOT NULL, -- Positif untuk masuk, negatif untuk keluar
    stock_before DECIMAL(10,2) NOT NULL,
    stock_after DECIMAL(10,2) NOT NULL,
    notes TEXT,
    movement_date TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- ===========================
-- TABEL SISTEM
-- ===========================

-- Tabel Konfigurasi Toko
CREATE TABLE store_settings (
    id SERIAL PRIMARY KEY,
    store_name VARCHAR(255) DEFAULT 'Warung Sembako',
    store_address TEXT,
    store_phone VARCHAR(20),
    receipt_header TEXT,
    receipt_footer TEXT,
    currency_symbol VARCHAR(10) DEFAULT 'Rp',
    timezone VARCHAR(50) DEFAULT 'Asia/Jakarta',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- ===========================
-- INDEXES untuk Optimasi
-- ===========================

-- Indexes untuk pencarian produk
CREATE INDEX idx_products_name ON products USING gin(to_tsvector('indonesian', name));
CREATE INDEX idx_products_category ON products(category);
CREATE INDEX idx_products_active ON products(is_active) WHERE is_active = TRUE;
CREATE INDEX idx_products_low_stock ON products(stock, min_stock) WHERE stock <= min_stock;

-- Indexes untuk pelanggan
CREATE INDEX idx_customers_name ON customers USING gin(to_tsvector('indonesian', name));
CREATE INDEX idx_customers_phone ON customers(phone);
CREATE INDEX idx_customers_debt ON customers(total_debt) WHERE total_debt > 0;

-- Indexes untuk transaksi
CREATE INDEX idx_transactions_number ON transactions(transaction_number);
CREATE INDEX idx_transactions_customer ON transactions(customer_id);
CREATE INDEX idx_transactions_date ON transactions(transaction_date);
CREATE INDEX idx_transactions_payment_method ON transactions(payment_method);

-- Indexes untuk item transaksi
CREATE INDEX idx_transaction_items_transaction ON transaction_items(transaction_id);
CREATE INDEX idx_transaction_items_product ON transaction_items(product_id);

-- Indexes untuk hutang
CREATE INDEX idx_debts_customer ON debts(customer_id);
CREATE INDEX idx_debts_status ON debts(status);
CREATE INDEX idx_debts_due_date ON debts(due_date) WHERE status IN ('active', 'partial');

-- Indexes untuk pembayaran hutang
CREATE INDEX idx_debt_payments_debt ON debt_payments(debt_id);
CREATE INDEX idx_debt_payments_date ON debt_payments(payment_date);

-- Indexes untuk pembelian
CREATE INDEX idx_purchases_supplier ON purchases(supplier_id);
CREATE INDEX idx_purchases_date ON purchases(purchase_date);
CREATE INDEX idx_purchases_number ON purchases(purchase_number);

-- Indexes untuk pergerakan stok
CREATE INDEX idx_stock_movements_product ON stock_movements(product_id);
CREATE INDEX idx_stock_movements_type ON stock_movements(movement_type);
CREATE INDEX idx_stock_movements_date ON stock_movements(movement_date);

-- ===========================
-- FUNCTIONS & TRIGGERS
-- ===========================

-- Function untuk update timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Trigger untuk auto update timestamp
CREATE TRIGGER update_products_updated_at BEFORE UPDATE ON products
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_customers_updated_at BEFORE UPDATE ON customers
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_suppliers_updated_at BEFORE UPDATE ON suppliers
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_transactions_updated_at BEFORE UPDATE ON transactions
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_debts_updated_at BEFORE UPDATE ON debts
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_purchases_updated_at BEFORE UPDATE ON purchases
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_store_settings_updated_at BEFORE UPDATE ON store_settings
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Function untuk generate nomor transaksi
CREATE OR REPLACE FUNCTION generate_transaction_number()
RETURNS TRIGGER AS $$
BEGIN
    NEW.transaction_number = 'TRX-' ||
        TO_CHAR(NEW.transaction_date, 'YYMMDD') || '-' ||
        LPAD(NEXTVAL('transaction_number_seq')::TEXT, 3, '0');
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Sequence untuk nomor transaksi
CREATE SEQUENCE transaction_number_seq START 1;

-- Trigger untuk auto generate nomor transaksi
CREATE TRIGGER generate_transaction_number_trigger
    BEFORE INSERT ON transactions
    FOR EACH ROW
    WHEN (NEW.transaction_number IS NULL)
    EXECUTE FUNCTION generate_transaction_number();

-- Function untuk update stok produk
CREATE OR REPLACE FUNCTION update_product_stock()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        -- Update stok produk
        UPDATE products
        SET stock = stock + NEW.quantity,
            updated_at = CURRENT_TIMESTAMP
        WHERE id = NEW.product_id;

        -- Catat pergerakan stok
        INSERT INTO stock_movements (
            product_id,
            movement_type,
            quantity,
            stock_before,
            stock_after,
            notes
        ) VALUES (
            NEW.product_id,
            CASE WHEN NEW.quantity > 0 THEN 'in'::stock_movement_type_enum
                 ELSE 'out'::stock_movement_type_enum END,
            NEW.quantity,
            (SELECT stock - NEW.quantity FROM products WHERE id = NEW.product_id),
            (SELECT stock FROM products WHERE id = NEW.product_id),
            'Auto update from stock change'
        );

        RETURN NEW;
    END IF;
    RETURN NULL;
END;
$$ language 'plpgsql';

-- Function untuk update total hutang customer
CREATE OR REPLACE FUNCTION update_customer_total_debt()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' OR TG_OP = 'UPDATE' THEN
        UPDATE customers
        SET total_debt = (
            SELECT COALESCE(SUM(remaining_amount), 0)
            FROM debts
            WHERE customer_id = NEW.customer_id
            AND status IN ('active', 'partial')
        ),
        updated_at = CURRENT_TIMESTAMP
        WHERE id = NEW.customer_id;

        RETURN NEW;
    ELSIF TG_OP = 'DELETE' THEN
        UPDATE customers
        SET total_debt = (
            SELECT COALESCE(SUM(remaining_amount), 0)
            FROM debts
            WHERE customer_id = OLD.customer_id
            AND status IN ('active', 'partial')
        ),
        updated_at = CURRENT_TIMESTAMP
        WHERE id = OLD.customer_id;

        RETURN OLD;
    END IF;
    RETURN NULL;
END;
$$ language 'plpgsql';

-- Trigger untuk update total hutang customer
CREATE TRIGGER update_customer_debt_trigger
    AFTER INSERT OR UPDATE OR DELETE ON debts
    FOR EACH ROW EXECUTE FUNCTION update_customer_total_debt();

-- Function untuk update sisa hutang setelah pembayaran
CREATE OR REPLACE FUNCTION process_debt_payment()
RETURNS TRIGGER AS $$
DECLARE
    current_remaining INTEGER;
BEGIN
    -- Update sisa hutang
    UPDATE debts
    SET remaining_amount = remaining_amount - NEW.amount,
        status = CASE
            WHEN remaining_amount - NEW.amount = 0 THEN 'paid'::debt_status_enum
            WHEN remaining_amount - NEW.amount < original_amount THEN 'partial'::debt_status_enum
            ELSE status
        END,
        updated_at = CURRENT_TIMESTAMP
    WHERE id = NEW.debt_id;

    RETURN NEW;
END;
$$ language 'plpgsql';

-- Trigger untuk proses pembayaran hutang
CREATE TRIGGER process_debt_payment_trigger
    AFTER INSERT ON debt_payments
    FOR EACH ROW EXECUTE FUNCTION process_debt_payment();

-- ===========================
-- DATA SEED
-- ===========================

-- Insert konfigurasi toko default
INSERT INTO store_settings (store_name, store_address, store_phone, receipt_header, receipt_footer)
VALUES (
    'WARUNG SEMBAKO BAHAGIA',
    'Jl. Mawar No. 123, Jakarta',
    '021-1234567',
    'Selamat Datang di Warung Sembako Bahagia',
    'Terima Kasih atas Kunjungan Anda'
);

-- Insert kategori produk umum
INSERT INTO products (name, category, price, unit, stock, min_stock, purchase_price) VALUES
('Beras Premium', 'beras', 15000, 'kg', 100, 10, 13500),
('Minyak Goreng 1L', 'minyak', 18000, 'botol', 50, 5, 16000),
('Gula Pasir', 'gula', 14000, 'kg', 75, 10, 12500),
('Sabun Mandi', 'sabun', 8000, 'pcs', 30, 5, 6500),
('Rokok Gudang Garam', 'rokok', 25000, 'bungkus', 20, 3, 22000),
('Aqua 600ml', 'minuman', 3000, 'botol', 100, 20, 2500),
('Indomie Ayam Bawang', 'mie', 3500, 'pcs', 200, 50, 3000);

-- Insert pelanggan contoh
INSERT INTO customers (name, phone, address) VALUES
('Bu Siti', '081234567890', 'Jl. Mawar No. 5'),
('Pak Budi', '081987654321', 'Jl. Melati No. 10'),
('Ibu Rina', '082345678901', 'Jl. Anggrek No. 7');

-- Insert supplier contoh
INSERT INTO suppliers (name, contact_person, phone, address) VALUES
('CV Sembako Jaya', 'Pak Ahmad', '021-9876543', 'Jl. Raya Bogor No. 45'),
('PT Bahan Pokok', 'Bu Wati', '021-5551234', 'Jl. Sudirman No. 88');

-- ===========================
-- VIEWS untuk Kemudahan Query
-- ===========================

-- View untuk produk dengan status stok
CREATE VIEW v_products_with_stock_status AS
SELECT
    p.*,
    CASE
        WHEN p.stock = 0 THEN 'out_of_stock'::stock_status_enum
        WHEN p.stock <= p.min_stock THEN 'low'::stock_status_enum
        ELSE 'adequate'::stock_status_enum
    END as stock_status,
    (p.stock * p.price) as stock_value
FROM products p
WHERE p.is_active = TRUE;

-- View untuk transaksi dengan detail
CREATE VIEW v_transaction_details AS
SELECT
    t.*,
    c.name as customer_name,
    c.phone as customer_phone,
    COUNT(ti.id) as total_items,
    STRING_AGG(CONCAT(ti.product_name, ' (', ti.quantity, ' ', p.unit, ')'), ', ') as items_summary
FROM transactions t
LEFT JOIN customers c ON t.customer_id = c.id
LEFT JOIN transaction_items ti ON t.id = ti.transaction_id
LEFT JOIN products p ON ti.product_id = p.id
GROUP BY t.id, c.name, c.phone;

-- View untuk hutang dengan detail customer
CREATE VIEW v_debts_with_customer AS
SELECT
    d.*,
    c.name as customer_name,
    c.phone as customer_phone,
    c.address as customer_address,
    CASE
        WHEN d.due_date IS NOT NULL AND d.due_date < CURRENT_DATE AND d.status IN ('active', 'partial')
        THEN TRUE ELSE FALSE
    END as is_overdue,
    (
        SELECT COALESCE(SUM(dp.amount), 0)
        FROM debt_payments dp
        WHERE dp.debt_id = d.id
    ) as total_paid
FROM debts d
JOIN customers c ON d.customer_id = c.id;

-- View untuk ringkasan penjualan harian
CREATE VIEW v_daily_sales_summary AS
SELECT
    DATE(t.transaction_date) as sale_date,
    COUNT(t.id) as total_transactions,
    SUM(t.total) as total_revenue,
    SUM(CASE WHEN t.payment_method = 'cash' THEN t.total ELSE 0 END) as cash_sales,
    SUM(CASE WHEN t.payment_method = 'transfer' THEN t.total ELSE 0 END) as transfer_sales,
    SUM(CASE WHEN t.payment_method = 'debt' THEN t.total ELSE 0 END) as debt_sales,
    COUNT(CASE WHEN t.is_debt = TRUE THEN 1 END) as debt_transactions
FROM transactions t
WHERE t.status = 'completed'
GROUP BY DATE(t.transaction_date)
ORDER BY sale_date DESC;
