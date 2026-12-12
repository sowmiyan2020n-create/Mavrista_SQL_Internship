/* Task 1: Bookstore Catalog Database (SQL Server 2014+) */

IF DB_ID('BookstoreDB') IS NULL CREATE DATABASE BookstoreDB;
GO
USE BookstoreDB;
GO

IF OBJECT_ID('books', 'U') IS NOT NULL DROP TABLE books;
IF OBJECT_ID('authors', 'U') IS NOT NULL DROP TABLE authors;
IF OBJECT_ID('categories', 'U') IS NOT NULL DROP TABLE categories;
GO

/* ---------- Tables ---------- */
CREATE TABLE authors (
    author_id   INT IDENTITY PRIMARY KEY,
    author_name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE categories (
    category_id   INT IDENTITY PRIMARY KEY,
    category_name VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE books (
    book_id     INT IDENTITY PRIMARY KEY,
    title       VARCHAR(200) NOT NULL,
    author_id   INT NOT NULL REFERENCES authors(author_id),
    category_id INT NOT NULL REFERENCES categories(category_id),
    price       DECIMAL(8,2) NOT NULL CHECK (price > 0),
    stock       INT NOT NULL DEFAULT 0 CHECK (stock >= 0),
    UNIQUE (title, author_id)
);
GO

/* ALTER: add a column */
ALTER TABLE books ADD added_on DATE NOT NULL DEFAULT CAST(GETDATE() AS DATE);
GO

/* ---------- Sample data ---------- */
INSERT INTO authors (author_name) VALUES
('George Orwell'),
('Jane Austen'),
('Charles Dickens'),
('R. K. Narayan'),
('J. K. Rowling'),
('J. R. R. Tolkien'),
('C. S. Lewis'),
('Agatha Christie'),
('Arthur Conan Doyle'),
('Stephen Hawking'),
('Carl Sagan'),
('A. P. J. Abdul Kalam'),
('James Clear'),
('Robert C. Martin'),
('Yashavant Kanetkar'),
('Yuval Noah Harari');

INSERT INTO categories (category_name) VALUES
('Fiction'),
('Fantasy'),
('Mystery'),
('Science'),
('Self-Help'),
('Programming'),
('History');

INSERT INTO books (title, author_id, category_id, price, stock) VALUES
('1984', 1, 1, 199.00, 5),
('Animal Farm', 1, 1, 236.00, 12),
('Burmese Days', 1, 1, 273.00, 19),
('Pride and Prejudice', 2, 1, 310.00, 26),
('Emma', 2, 1, 347.00, 33),
('Sense and Sensibility', 2, 1, 384.00, 10),
('Persuasion', 2, 1, 421.00, 17),
('Oliver Twist', 3, 1, 458.00, 24),
('Great Expectations', 3, 1, 495.00, 31),
('David Copperfield', 3, 1, 532.00, 8),
('Hard Times', 3, 1, 569.00, 15),
('Swami and Friends', 4, 1, 606.00, 22),
('The Guide', 4, 1, 643.00, 29),
('Malgudi Days', 4, 1, 680.00, 6),
('The English Teacher', 4, 1, 217.00, 13),
('Harry Potter and the Philosopher''s Stone', 5, 2, 254.00, 20),
('Harry Potter and the Chamber of Secrets', 5, 2, 291.00, 27),
('Harry Potter and the Prisoner of Azkaban', 5, 2, 328.00, 34),
('Harry Potter and the Goblet of Fire', 5, 2, 365.00, 11),
('The Hobbit', 6, 2, 402.00, 18),
('The Fellowship of the Ring', 6, 2, 439.00, 25),
('The Two Towers', 6, 2, 476.00, 32),
('The Return of the King', 6, 2, 513.00, 9),
('The Lion, the Witch and the Wardrobe', 7, 2, 550.00, 16),
('Prince Caspian', 7, 2, 587.00, 23),
('The Silver Chair', 7, 2, 624.00, 30),
('Murder on the Orient Express', 8, 3, 661.00, 7),
('And Then There Were None', 8, 3, 698.00, 14),
('The ABC Murders', 8, 3, 235.00, 21),
('Death on the Nile', 8, 3, 272.00, 28),
('A Study in Scarlet', 9, 3, 309.00, 5),
('The Sign of the Four', 9, 3, 346.00, 12),
('The Hound of the Baskervilles', 9, 3, 383.00, 19),
('A Brief History of Time', 10, 4, 420.00, 26),
('The Universe in a Nutshell', 10, 4, 457.00, 33),
('The Grand Design', 10, 4, 494.00, 10),
('Cosmos', 11, 4, 531.00, 17),
('Pale Blue Dot', 11, 4, 568.00, 24),
('The Demon-Haunted World', 11, 4, 605.00, 31),
('Wings of Fire', 12, 5, 642.00, 8),
('Ignited Minds', 12, 5, 679.00, 15),
('My Journey', 12, 5, 216.00, 22),
('Atomic Habits', 13, 5, 253.00, 29),
('Clean Code', 14, 6, 290.00, 6),
('The Clean Coder', 14, 6, 327.00, 13),
('Clean Architecture', 14, 6, 364.00, 20),
('Let Us C', 15, 6, 401.00, 27),
('Let Us C++', 15, 6, 438.00, 34),
('Understanding Pointers in C', 15, 6, 475.00, 11),
('Sapiens', 16, 7, 512.00, 18),
('Homo Deus', 16, 7, 549.00, 25),
('21 Lessons for the 21st Century', 16, 7, 586.00, 32);
GO

/* ---------- SELECT queries ---------- */
-- All books with author and category
SELECT b.book_id, b.title, a.author_name, c.category_name, b.price, b.stock
FROM books b
JOIN authors a    ON a.author_id = b.author_id
JOIN categories c ON c.category_id = b.category_id;

-- Filtering
SELECT title, price, stock FROM books WHERE price < 300 AND stock > 10;

-- Sorting
SELECT TOP 10 title, price FROM books ORDER BY price DESC;

-- LIKE search
SELECT title FROM books WHERE title LIKE '%Harry Potter%';
SELECT author_name FROM authors WHERE author_name LIKE 'J%';

/* ---------- UPDATE and DELETE ---------- */
SELECT title, price FROM books WHERE title = 'Atomic Habits';
UPDATE books SET price = 450.00 WHERE title = 'Atomic Habits';
SELECT title, price FROM books WHERE title = 'Atomic Habits';

DELETE FROM books WHERE title = 'Hard Times';
SELECT COUNT(*) AS total_books FROM books;
GO

/* ---------- DROP demo ---------- */
CREATE TABLE temp_demo (id INT);
DROP TABLE temp_demo;
GO