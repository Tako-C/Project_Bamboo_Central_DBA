-- เช็คว่าเราอยู่ที่ไหน (ควรเป็น CDB$ROOT)
SHOW CON_NAME;
-- ดูห้อง (PDB) ทั้งหมดที่มี
SHOW PDBS;

CREATE PLUGGABLE DATABASE BAMBOO_PDB 
ADMIN USER pdb_admin IDENTIFIED BY "bamboopdb"
FILE_NAME_CONVERT = ('/opt/oracle/oradata/XE/pdbseed/', '/opt/oracle/oradata/XE/bamboo_pdb/');

-- เปิดห้องให้ใช้งานได้
ALTER PLUGGABLE DATABASE BAMBOO_PDB OPEN;

-- บันทึกสถานะให้เปิดอัตโนมัติพร้อมตึกหลัก
ALTER PLUGGABLE DATABASE BAMBOO_PDB SAVE STATE;

-- ย้ายตัวเข้าไปในห้อง BAMBOO_PDB
ALTER SESSION SET CONTAINER = BAMBOO_PDB;

-- เช๋ค tablespace ที่มีอยู่ในห้อง BAMBOO_PDB
SELECT TABLESPACE_NAME 
FROM USER_TABLESPACES;

-- 1. สร้าง Tablespace
CREATE TABLESPACE TS_WAREHOUSE 
DATAFILE 'bamboo_wh01.dbf' 
SIZE 50M 
AUTOEXTEND ON NEXT 100M MAXSIZE 2G;

-- 2. สร้าง User ที่เป็นเจ้าของคลังสินค้า
CREATE USER WH_ADMIN IDENTIFIED BY "BambooAdmin"
DEFAULT TABLESPACE TS_WAREHOUSE;

-- 3. ให้สิทธิ์การทำงาน
GRANT CONNECT, RESOURCE TO WH_ADMIN;
ALTER USER WH_ADMIN QUOTA UNLIMITED ON TS_WAREHOUSE;

-- ALTER USER PDB_ADMIN QUOTA UNLIMITED ON TS_WAREHOUSE;
-- GRANT UNLIMITED TABLESPACE TO PDB_ADMIN;