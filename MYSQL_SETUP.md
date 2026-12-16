# MySQL Setup Guide for Kafelo

This guide helps you set up MySQL alongside Firebase for backups and analytics.

## Installation Steps

### Step 1: Download MySQL
1. Go to: https://dev.mysql.com/downloads/mysql/
2. Download **MySQL Community Server** (latest version)
3. Choose your Windows version (64-bit or 32-bit)

### Step 2: Install MySQL
1. Run the installer
2. Choose **Setup Type**: "Developer Default" or "Server only"
3. Configure MySQL Server:
   - **Port**: 3306 (default)
   - **Configuration Type**: "Development Machine"
   - **MySQL Root Password**: Set a strong password
4. Complete installation

### Step 3: Verify Installation
Run this in PowerShell:
```powershell
mysql --version
```

You should see: `mysql Ver 8.0.xxx...`

---

## Create Kafelo Database

After MySQL is installed, run these commands:

```bash
# Connect to MySQL as root
mysql -u root -p

# Enter your root password when prompted
```

Then run these SQL commands:

```sql
-- Create the database
CREATE DATABASE IF NOT EXISTS coffeeshop CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- Use the database
USE coffeeshop;

-- Create tables (see below)
```

---

## Database Schema

### Table 1: Coffee Shops
```sql
CREATE TABLE shops (
    id VARCHAR(255) PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    description TEXT,
    address VARCHAR(500),
    location_lat DECIMAL(10, 8),
    location_lng DECIMAL(11, 8),
    phone VARCHAR(20),
    email VARCHAR(255),
    owner_id VARCHAR(255),
    rating DECIMAL(3, 2),
    review_count INT DEFAULT 0,
    favorite_count INT DEFAULT 0,
    view_count INT DEFAULT 0,
    is_open BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_owner (owner_id),
    INDEX idx_rating (rating),
    INDEX idx_location (location_lat, location_lng)
);
```

### Table 2: Menu Items
```sql
CREATE TABLE menu_items (
    id VARCHAR(255) PRIMARY KEY,
    shop_id VARCHAR(255) NOT NULL,
    name VARCHAR(255) NOT NULL,
    description TEXT,
    category VARCHAR(100),
    price DECIMAL(10, 2),
    is_available BOOLEAN DEFAULT TRUE,
    best_seller BOOLEAN DEFAULT FALSE,
    featured BOOLEAN DEFAULT FALSE,
    like_count INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (shop_id) REFERENCES shops(id) ON DELETE CASCADE,
    INDEX idx_shop (shop_id),
    INDEX idx_category (category)
);
```

### Table 3: Reviews
```sql
CREATE TABLE reviews (
    id VARCHAR(255) PRIMARY KEY,
    shop_id VARCHAR(255) NOT NULL,
    user_id VARCHAR(255) NOT NULL,
    user_name VARCHAR(255),
    rating INT CHECK (rating >= 1 AND rating <= 5),
    review_text TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (shop_id) REFERENCES shops(id) ON DELETE CASCADE,
    INDEX idx_shop (shop_id),
    INDEX idx_user (user_id),
    INDEX idx_rating (rating)
);
```

### Table 4: Users
```sql
CREATE TABLE users (
    id VARCHAR(255) PRIMARY KEY,
    email VARCHAR(255) NOT NULL UNIQUE,
    display_name VARCHAR(255),
    role ENUM('customer', 'owner') DEFAULT 'customer',
    phone VARCHAR(20),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_email (email),
    INDEX idx_role (role)
);
```

### Table 5: Collections (Saved Shops)
```sql
CREATE TABLE collections (
    id VARCHAR(255) PRIMARY KEY,
    user_id VARCHAR(255) NOT NULL,
    name VARCHAR(255) NOT NULL,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_user (user_id)
);
```

### Table 6: Collection Items
```sql
CREATE TABLE collection_items (
    id VARCHAR(255) PRIMARY KEY,
    collection_id VARCHAR(255) NOT NULL,
    shop_id VARCHAR(255) NOT NULL,
    added_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (collection_id) REFERENCES collections(id) ON DELETE CASCADE,
    FOREIGN KEY (shop_id) REFERENCES shops(id) ON DELETE CASCADE,
    UNIQUE KEY unique_item (collection_id, shop_id),
    INDEX idx_collection (collection_id),
    INDEX idx_shop (shop_id)
);
```

---

## Connection Details

### MySQL Credentials
```
Host: localhost
Port: 3306
Database: coffeeshop
Username: root
Password: [Your password set during installation]
```

### For Applications
```
Connection String: 
mysql://root:password@localhost:3306/coffeeshop
```

---

## Backup & Sync Strategy

### Automatic Daily Backups
Create a batch file to backup Firebase data to MySQL:

**File: `backup_firebase_to_mysql.bat`**
```batch
@echo off
REM Backup Firebase data to MySQL daily

cd C:\coffeeshop

REM Export Firebase data (using admin SDK)
node scripts/export-firebase-to-mysql.js

REM Timestamp
echo [%date% %time%] Backup completed >> backup.log
```

Schedule this to run daily using Windows Task Scheduler.

---

## Firebase to MySQL Sync (Node.js Script)

Create file: `c:\coffeeshop\scripts\export-firebase-to-mysql.js`

```javascript
const admin = require('firebase-admin');
const mysql = require('mysql2/promise');

// Initialize Firebase
admin.initializeApp({
  credential: admin.credential.cert(require('./serviceAccountKey.json')),
  databaseURL: 'https://kafelo-mobile-application.firebaseio.com'
});

const pool = mysql.createPool({
  host: 'localhost',
  user: 'root',
  password: 'your_password_here',
  database: 'coffeeshop',
  waitForConnections: true,
  connectionLimit: 10,
  queueLimit: 0
});

async function syncFirebaseToMySQL() {
  try {
    const db = admin.firestore();
    const connection = await pool.getConnection();

    // Sync Shops
    const shopsSnapshot = await db.collection('shops').get();
    for (const doc of shopsSnapshot.docs) {
      const data = doc.data();
      await connection.execute(
        `INSERT INTO shops (id, name, description, address, phone, owner_id, rating, review_count)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?)
         ON DUPLICATE KEY UPDATE
         name=?, description=?, address=?, phone=?, rating=?, review_count=?`,
        [
          doc.id, data.name, data.description, data.address, data.phone, data.ownerId, data.rating, data.reviewCount,
          data.name, data.description, data.address, data.phone, data.rating, data.reviewCount
        ]
      );
    }

    console.log('✅ Sync completed successfully');
    connection.release();
  } catch (error) {
    console.error('❌ Sync failed:', error);
  }
}

syncFirebaseToMySQL();
```

---

## Analytics Queries

### Top Rated Shops
```sql
SELECT name, rating, review_count 
FROM shops 
ORDER BY rating DESC, review_count DESC 
LIMIT 10;
```

### Most Reviewed Items
```sql
SELECT m.name, m.shop_id, COUNT(r.id) as review_count
FROM menu_items m
LEFT JOIN reviews r ON m.shop_id = r.shop_id
GROUP BY m.id
ORDER BY review_count DESC
LIMIT 20;
```

### User Engagement
```sql
SELECT 
    COUNT(DISTINCT user_id) as total_users,
    COUNT(DISTINCT shop_id) as shops_reviewed,
    AVG(rating) as average_rating
FROM reviews
WHERE created_at >= DATE_SUB(NOW(), INTERVAL 30 DAY);
```

---

## Important Notes

⚠️ **Keep Firebase as Primary**
- Flutter app continues to use Firebase
- MySQL is for backups and analytics only
- Do NOT modify MySQL data while Firebase is running

✅ **Firebase is Authoritative**
- All app logic uses Firebase
- MySQL stays in sync via scheduled exports
- If data conflicts, Firebase is correct

📊 **Use MySQL for:**
- Business analytics
- Data backups
- Reporting dashboards
- Historical data analysis

---

## Troubleshooting

### "MySQL command not found"
- MySQL is not installed or not in PATH
- Solution: Reinstall MySQL, make sure to add to PATH

### "Connection refused"
- MySQL service is not running
- Solution: 
  ```powershell
  net start MySQL80  # Start MySQL service
  ```

### "Access denied for user 'root'"
- Wrong password
- Solution: Reset MySQL root password

### "Database coffeeshop not found"
- Database wasn't created
- Solution: Run the SQL commands above to create it

---

## Next Steps

1. ✅ Install MySQL
2. ✅ Create database and tables (SQL above)
3. ✅ Set up daily backup schedule
4. ✅ Create Node.js sync script
5. ✅ Monitor data sync

**Your app will continue working with Firebase while MySQL handles backups and analytics!**
