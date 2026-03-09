# 🎋 Project Bamboo: Oracle RMAN Backup & Recovery Guide

เอกสารนี้อธิบายการใช้งาน **Oracle RMAN (Recovery Manager)**
สำหรับการสำรองและกู้คืนข้อมูลใน Project Bamboo

------------------------------------------------------------------------

# 🛡️ Step 2: เข้าสู่โลกของ RMAN (Recovery Manager)

**RMAN (Recovery Manager)** เป็นเครื่องมือของ Oracle ที่ใช้สำหรับ

-   Backup ฐานข้อมูล
-   Recovery ฐานข้อมูล
-   จัดการไฟล์สำรอง

RMAN เป็น **โปรแกรมแยกจาก SQL** จึงต้องเรียกใช้งานผ่าน Terminal หรือ Command
Prompt

------------------------------------------------------------------------

# 💻 การเข้าใช้งาน RMAN

เปิด Terminal แล้วพิมพ์

``` bash
rman target /
```

คำอธิบาย

  Command    ความหมาย
  ---------- ---------------------------------------
  rman       เรียกโปรแกรม RMAN
  target /   เชื่อมต่อ database ด้วย OS authentication

เมื่อเข้าใช้งานสำเร็จจะเห็น prompt

    RMAN>

------------------------------------------------------------------------

# 🔄 คำสั่ง Backup ที่ DBA ใช้เป็นประจำ

## 1️⃣ Backup Database + Archivelog

สำรองข้อมูลทั้ง

-   Container Database (CDB)
-   Pluggable Database (PDB)
-   Archivelog

``` bash
RMAN> BACKUP DATABASE PLUS ARCHIVELOG;
```

คำสั่งนี้จะสำรอง

-   Datafiles
-   Control files
-   Archive logs

ซึ่งช่วยให้สามารถ **กู้คืนข้อมูลได้ถึงวินาทีสุดท้าย**

------------------------------------------------------------------------

## 2️⃣ ตรวจสอบ Backup ที่มีอยู่

ดูรายการ backup ทั้งหมด

``` bash
RMAN> LIST BACKUP;
```

ตัวอย่างผลลัพธ์

    BS Key  Size       Device Type
    ------- ---------- -----------
    12      2.1G       DISK
    13      500M       DISK

------------------------------------------------------------------------

# ⚡ Advanced Recovery

## 🔁 Recover Table ตามช่วงเวลา

สามารถกู้คืน **Table เดียว** ไปยังเวลาที่ต้องการ

``` sql
RECOVER TABLE WH_ADMIN.BAMBOO_STOCK
UNTIL TIME "TO_DATE('2026-03-07 15:00:00','YYYY-MM-DD HH24:MI:SS')"
AUXILIARY DESTINATION '/tmp/recovery';
```

คำอธิบาย

  Parameter               ความหมาย
  ----------------------- ----------------------------------------
  RECOVER TABLE           กู้เฉพาะ table
  UNTIL TIME              เวลาที่ต้องการย้อนกลับ
  AUXILIARY DESTINATION   path สำหรับ temporary recovery database

------------------------------------------------------------------------

# 🗑️ ตรวจสอบ Table ที่ถูกลบ

Oracle มีระบบ **Recycle Bin** สำหรับเก็บ table ที่ถูกลบ

``` sql
SELECT object_name,
       original_name,
       type,
       droptime
FROM recyclebin;
```

ตัวอย่างผลลัพธ์

  OBJECT_NAME        ORIGINAL_NAME   TYPE    DROPTIME
  ------------------ --------------- ------- -----------
  BIN\$abc123==\$0   BAMBOO_STOCK    TABLE   07-MAR-26

------------------------------------------------------------------------

# ♻️ Flashback Table

หากเผลอลบ table สามารถกู้คืนได้ทันที

``` sql
FLASHBACK TABLE WH_ADMIN.BAMBOO_STOCK
TO BEFORE DROP;
```

ผลลัพธ์

-   table กลับคืน
-   โครงสร้างและข้อมูลกลับมาครบ

------------------------------------------------------------------------

# 🧠 DBA Recovery Workflow

    Start
     │
     ▼
    Open RMAN
     │
     ▼
    Backup Database
     │
     ▼
    Check Backup
     │
     ▼
    Recovery (ถ้ามีปัญหา)
     │
     ▼
    Flashback Table (กรณีลบผิด)

------------------------------------------------------------------------

# 📦 Environment

ระบบนี้ใช้กับ

-   Oracle Database XE
-   Docker Oracle Container
-   Project Bamboo Warehouse System
