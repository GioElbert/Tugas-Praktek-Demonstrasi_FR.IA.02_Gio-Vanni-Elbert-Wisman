-- =========================================================
-- RESET + SCHEMA + DUMMY DATA
-- Database: library_app
-- =========================================================

-- 1) Drop database agar benar-benar bersih
DROP DATABASE IF EXISTS library_app;

-- 2) Create database
CREATE DATABASE library_app;
USE library_app;

-- 3) Create tables (urut: parent dulu, child terakhir)

CREATE TABLE members (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(120) NOT NULL,
  email VARCHAR(160) UNIQUE,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE books (
  id INT AUTO_INCREMENT PRIMARY KEY,
  title VARCHAR(200) NOT NULL,
  author VARCHAR(120),
  isbn VARCHAR(32) UNIQUE,
  stock INT NOT NULL DEFAULT 1,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE loans (
  id INT AUTO_INCREMENT PRIMARY KEY,
  member_id INT NOT NULL,
  loan_date DATE NOT NULL,
  due_date DATE NOT NULL,
  status ENUM('BORROWED','RETURNED') NOT NULL DEFAULT 'BORROWED',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_loans_member
    FOREIGN KEY (member_id) REFERENCES members(id)
    ON UPDATE CASCADE
    ON DELETE RESTRICT
);

CREATE TABLE loan_items (
  id INT AUTO_INCREMENT PRIMARY KEY,
  loan_id INT NOT NULL,
  book_id INT NOT NULL,
  qty INT NOT NULL DEFAULT 1,
  CONSTRAINT fk_items_loan
    FOREIGN KEY (loan_id) REFERENCES loans(id)
    ON UPDATE CASCADE
    ON DELETE CASCADE,
  CONSTRAINT fk_items_book
    FOREIGN KEY (book_id) REFERENCES books(id)
    ON UPDATE CASCADE
    ON DELETE RESTRICT
);

-- 4) Indexes untuk performa
CREATE INDEX idx_books_title ON books(title);
CREATE INDEX idx_loans_member ON loans(member_id);
CREATE INDEX idx_items_loan ON loan_items(loan_id);
CREATE INDEX idx_items_book ON loan_items(book_id);

-- =========================================================
-- 5) DUMMY DATA
-- =========================================================

-- Members
INSERT INTO members (name, email) VALUES
('Andi Saputra', 'andi@mail.com'),
('Budi Santoso', 'budi@mail.com'),
('Claudia Tan', 'claudia@mail.com'),
('Dewi Lestari', 'dewi@mail.com');

-- Books
INSERT INTO books (title, author, isbn, stock) VALUES
('Algoritma dan Struktur Data', 'A. Nugroho', 'ISBN-001', 3),
('Basis Data MySQL', 'R. Santoso', 'ISBN-002', 2),
('Pemrograman JavaScript Dasar', 'D. Pratama', 'ISBN-003', 5),
('Node.js untuk Pemula', 'S. Wijaya', 'ISBN-004', 4),
('Sistem Informasi Perpustakaan', 'M. Putri', 'ISBN-005', 1),
('Clean Code (Ringkasan)', 'R. Martin', 'ISBN-006', 2);

-- Contoh 1 transaksi peminjaman (memberId=1)
-- loan_date: 2026-01-10, due_date: 2026-01-17 (7 hari)
INSERT INTO loans (member_id, loan_date, due_date, status)
VALUES (1, '2026-01-10', '2026-01-17', 'BORROWED');

-- Item yang dipinjam untuk loanId=1
INSERT INTO loan_items (loan_id, book_id, qty) VALUES
(1, 1, 1),
(1, 2, 1);

-- Kurangi stok sesuai loan_items di atas (manual untuk dummy)
UPDATE books SET stock = stock - 1 WHERE id IN (1, 2);

-- =========================================================
-- 6) Quick check (opsional)
-- =========================================================
-- SELECT * FROM members;
-- SELECT id, title, stock FROM books;
-- SELECT * FROM loans;
-- SELECT * FROM loan_items;
