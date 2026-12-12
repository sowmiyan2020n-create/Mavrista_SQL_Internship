## Task 1: Bookstore Catalog Database

### Scenario
A bookstore client needs internal tooling for its book catalog. This task designs and populates the database behind it.

### Problem
The bookstore tracked inventory in spreadsheets, which led to duplicate entries and pricing errors. A relational schema fixes this: each author and category is stored once, and rules on the tables reject invalid data.

### Objectives
- Design tables with suitable data types
- Practice DDL and DML commands
- Write basic SELECT queries

### Database Design
| Table | Columns |
|---|---|
| authors | author_id, author_name |
| categories | category_id, category_name |
| books | book_id, title, author_id, category_id, price, stock, added_on |

### Relationships
- One author can have many books (`books.author_id`)
- One category can have many books (`books.category_id`)

### Constraints
- **PRIMARY KEY** on every table
- **FOREIGN KEY** from books to authors and categories
- **UNIQUE** on author name, category name, and title with author
- **CHECK** so that price is above 0 and stock is not negative
- **DEFAULT** values for stock and date added

### Sample Data
52 books by 16 authors across 7 categories: Fiction, Fantasy, Mystery, Science, Self-Help, Programming and History.

### SQL Operations
| Operation | Example |
|---|---|
| Filtering | Books priced below 300 with more than 10 in stock |
| Sorting | Top 10 most expensive books |
| LIKE search | Titles containing "Harry Potter", authors starting with "J" |
| ALTER | Added the `added_on` column |
| UPDATE | Changed the price of "Atomic Habits" |
| DELETE | Removed "Hard Times" |
| DROP | Created and dropped a demo table |

### Example Query
```sql
SELECT title, price, stock
FROM books
WHERE price < 300 AND stock > 10;
```

### Sample Output
| Title | Author | Category | Price | Stock |
|---|---|---|---|---|
| 1984 | George Orwell | Fiction | 199.00 | 5 |
| Animal Farm | George Orwell | Fiction | 236.00 | 12 |
| Burmese Days | George Orwell | Fiction | 273.00 | 19 |

Total books after the delete: **51**

### How to Run
1. Open `task1_bookstore.sql` in SSMS.
2. Connect to your SQL Server.
3. Press **F5**. The script creates `BookstoreDB`, its tables and sample data.

### What I Learned
Data types, primary and foreign keys, constraints, and writing SELECT, UPDATE and DELETE queries.
