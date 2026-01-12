# Used Car Marketplace Database

A comprehensive relational database system for an online used car marketplace platform. This project demonstrates database design, normalization, PostgreSQL implementation, and complex SQL querying capabilities.

**Course:** SQL & Relational Database - Pacmann Academy  
**Author:** Naufal Zainul Arifin  
**Tech Stack:** PostgreSQL, Python, Faker, pgAdmin 4

---

## 📋 Table of Contents

- [Project Overview](#project-overview)
- [Database Schema](#database-schema)
- [Features](#features)
- [Installation](#installation)
- [Usage](#usage)
- [Query Examples](#query-examples)
- [Project Structure](#project-structure)
- [Technologies](#technologies)
- [License](#license)

---

## 🎯 Project Overview

This database system powers an online marketplace where users can buy and sell used cars. The platform supports:

- **Seller Features:** List multiple vehicles with detailed specifications
- **Buyer Features:** Search by location, brand, body type, and price
- **Negotiation System:** Bid on vehicles with seller approval
- **Location-Based Search:** Find nearest available cars using geolocation

### Business Requirements

1. Users can list multiple used cars for sale
2. User profiles include location data for proximity searches
3. Advertisements contain complete vehicle specifications
4. Optional bidding system per listing
5. Search functionality across multiple criteria

---

## 🗄️ Database Schema

### Entity Relationship Diagram (ERD)

![ERD Diagram](docs/ERD.png)

### Database Structure

The database consists of **8 normalized tables** (3NF):

**Reference Tables:**
- `cities` - Geographic locations with coordinates (15 records)
- `brands` - Car manufacturers (4 records)
- `body_types` - Vehicle categories (5 records)
- `models` - Car models linked to brands (10 records)

**Core Tables:**
- `users` - Buyer and seller accounts (100 records)
- `products` - Used car inventory (50 records)
- `ads` - Advertisement listings (50 records)
- `bids` - Price negotiation offers (60 records)

**Total Records:** 303

### Key Relationships

```
cities (1) ──< (N) users
brands (1) ──< (N) models
brands (1) ──< (N) products
models (1) ──< (N) products
body_types (1) ──< (N) products
users (1) ──< (N) ads
products (1) ── (1) ads
ads (1) ──< (N) bids
users (1) ──< (N) bids
```

---

## ✨ Features

### Database Design
- ✅ Normalized to Third Normal Form (3NF)
- ✅ Comprehensive referential integrity constraints
- ✅ Business rule enforcement through CHECK constraints
- ✅ Optimized indexes for common queries
- ✅ Proper sequence management for auto-increment

### Data Generation
- ✅ Python-based dummy data generator
- ✅ Faker library for realistic Indonesian data
- ✅ Relational integrity validation
- ✅ Configurable dataset size

### Query Capabilities
- ✅ 5 Transactional queries (CRUD operations)
- ✅ 5 Analytical queries (Business intelligence)
- ✅ Window functions for advanced analytics
- ✅ Geospatial distance calculations
- ✅ Full-text search capabilities

---

## 🚀 Installation

### Prerequisites

- PostgreSQL 14+ installed
- Python 3.8+ (for data generation)
- pgAdmin 4 (optional, for GUI)

### Step 1: Clone Repository

```bash
git clone https://github.com/your-username/used-car-marketplace-db.git
cd used-car-marketplace-db
```

### Step 2: Create Database

```sql
CREATE DATABASE used_car_marketplace;
```

### Step 3: Execute DDL Script

```bash
psql -U postgres -d used_car_marketplace -f sql/ddl_schema.sql
```

Or in pgAdmin:
1. Open Query Tool
2. Load `sql/ddl_schema.sql`
3. Execute (F5)

### Step 4: Generate Dummy Data

```bash
# Install dependencies
pip install pandas faker openpyxl

# Run data generator
python data/generate_dummy_data.py
```

### Step 5: Import Data

```bash
psql -U postgres -d used_car_marketplace -f sql/import_data.sql
```

### Step 6: Reset Sequences

```bash
psql -U postgres -d used_car_marketplace -f sql/reset_sequences.sql
```

---

## 💻 Usage

### Running Transactional Queries

```bash
psql -U postgres -d used_car_marketplace -f sql/transactional_queries.sql
```

### Running Analytical Queries

```bash
psql -U postgres -d used_car_marketplace -f sql/analytical_queries.sql
```

### Backup Database

```bash
pg_dump -U postgres -d used_car_marketplace -F c -b -v \
  -f backup/used_car_marketplace_backup.backup
```

### Restore Database

```bash
pg_restore -U postgres -d used_car_marketplace_new -v \
  backup/used_car_marketplace_backup.backup
```

---

## 📊 Query Examples

### Transactional Queries

**Find cars from 2015 onwards:**
```sql
SELECT 
    p.product_id,
    b.brand_name AS merk,
    m.model_name AS model,
    p.year,
    p.price
FROM 
    products p
    JOIN brands b ON p.brand_id = b.brand_id
    JOIN models m ON p.model_id = m.model_id
WHERE 
    p.year >= 2015
ORDER BY 
    p.year DESC;
```

**Find nearest cars by location:**
```sql
SELECT 
    p.product_id,
    m.model_name,
    SQRT(
        POWER(c.latitude - -6.1352, 2) +
        POWER(c.longitude - 106.813301, 2)
    ) AS distance
FROM products p
JOIN ads a ON p.product_id = a.product_id
JOIN users u ON a.user_id = u.user_id
JOIN cities c ON u.city_id = c.city_id
ORDER BY distance ASC;
```

### Analytical Queries

**Model popularity by bid count:**
```sql
SELECT 
    m.model_name,
    COUNT(DISTINCT p.product_id) AS count_product,
    COUNT(b.bid_id) AS count_bid
FROM models m
LEFT JOIN products p ON m.model_id = p.model_id
LEFT JOIN ads a ON p.product_id = a.product_id
LEFT JOIN bids b ON a.ad_id = b.ad_id
GROUP BY m.model_name
ORDER BY count_bid DESC;
```

**Price comparison vs city average:**
```sql
SELECT 
    c.city_name,
    p.price,
    AVG(p.price) OVER (PARTITION BY c.city_id) AS avg_car_city
FROM products p
JOIN ads a ON p.product_id = a.product_id
JOIN users u ON a.user_id = u.user_id
JOIN cities c ON u.city_id = c.city_id
ORDER BY c.city_name;
```

See full query collection in:
- [`sql/transactional_queries.sql`](sql/transactional_queries.sql)
- [`sql/analytical_queries.sql`](sql/analytical_queries.sql)

---

## 📁 Project Structure

```
used-car-marketplace-db/
│
├── README.md                          # Project documentation
├── LICENSE                            # MIT License
│
├── docs/                              # Documentation files
│   ├── ERD.png                        # Entity Relationship Diagram
│   ├── database_design.md             # Detailed design documentation
│   └── database_backup_guide.sql      # Backup/restore procedures
│
├── sql/                               # SQL scripts
│   ├── ddl_schema.sql                 # Database schema creation
│   ├── import_data.sql                # Data import commands
│   ├── reset_sequences.sql            # Sequence reset after import
│   ├── transactional_queries.sql      # 5 transactional queries
│   └── analytical_queries.sql         # 5 analytical queries
│
├── data/                              # Data generation and samples
│   ├── generate_dummy_data.py         # Python data generator
│   ├── city.xlsx                      # Provided city data
│   ├── car_product.xlsx               # Provided car data
│   └── sample_csv/                    # Generated CSV files
│       ├── cities.csv
│       ├── brands.csv
│       ├── body_types.csv
│       ├── models.csv
│       ├── users.csv
│       ├── products.csv
│       ├── ads.csv
│       └── bids.csv
│
└── backup/                            # Database backups
    └── used_car_marketplace_backup.backup
```

---

## 🛠️ Technologies

- **Database:** PostgreSQL 16
- **Language:** SQL, Python 3.11
- **Libraries:** 
  - pandas (data manipulation)
  - Faker (dummy data generation)
  - openpyxl (Excel file reading)
- **Tools:** 
  - pgAdmin 4 (database management)
  - Draw.io (ERD creation)
  - VS Code (development)

---

## 📈 Database Statistics

| Metric | Value |
|--------|-------|
| Total Tables | 8 |
| Total Records | 303 |
| Foreign Keys | 9 |
| Indexes | 8 |
| Constraints | 15+ |
| Database Size | ~1 MB |

---

## 🎓 Learning Outcomes

This project demonstrates proficiency in:

1. **Database Design**
   - Requirements analysis
   - Entity-relationship modeling
   - Normalization (1NF, 2NF, 3NF)
   - Constraint definition

2. **PostgreSQL Implementation**
   - DDL (Data Definition Language)
   - DML (Data Manipulation Language)
   - Complex queries with JOINs
   - Window functions
   - Subqueries and CTEs

3. **Data Engineering**
   - ETL processes
   - Data generation and validation
   - Backup and recovery procedures
   - Performance optimization

4. **Python Integration**
   - Automated data generation
   - Faker library for realistic data
   - CSV file handling
   - Database connectivity

---

## 🔮 Future Enhancements

- [ ] Full-text search on descriptions
- [ ] Image storage for car photos
- [ ] Transaction history tracking
- [ ] User rating system
- [ ] Price history and trends
- [ ] RESTful API layer
- [ ] Web interface (React/Flask)

---

## 📝 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

## 👤 Author

**Naufal Zainul Arifin**

- LinkedIn: [www.linkedin.com/in/naufal-zainul-arifin/](https://www.linkedin.com/in/naufal-zainul-arifin/)
- Email: naufalzainula21@gmail.com

---

## 🙏 Acknowledgments

- **Pacmann Academy** - SQL & Relational Database Course
- **PostgreSQL Community** - Excellent documentation
- **Faker Library** - Realistic dummy data generation

---

## 📧 Contact

For questions or feedback, please open an issue or contact me directly.

---

⭐ **Star this repository if you find it helpful!**
