## 🛠 Oracle Database: Archivelog Configuration Guide
>คู่มือการเปิดใช้งานโหมด ARCHIVELOG สำหรับ Oracle Database เพื่อเพิ่มความปลอดภัยให้กับข้อมูล และรองรับการกู้คืนข้อมูลแบบ Point-in-Time Recovery (กู้คืนได้จนถึงวินาทีที่เสียหาย)

---

## 📌 ทำไมต้องเปิด ARCHIVELOG?
โดยปกติ Oracle จะถูกตั้งค่าเป็น NOARCHIVELOG ซึ่งหากระบบขัดข้อง จะสามารถกู้คืนข้อมูลได้เฉพาะจากไฟล์ Backup ล่าสุดเท่านั้น แต่การใช้ ARCHIVELOG จะช่วยให้:

    ✅ กู้คืนข้อมูลได้จนถึง "วินาทีสุดท้าย" ก่อนเกิดปัญหา

    ✅ รองรับการทำ Online Backup (Backup ขณะใช้งาน)

    ✅ เพิ่มความน่าเชื่อถือให้กับระบบฐานข้อมูลระดับ Production

## 🚀 ขั้นตอนการตั้งค่า (Step-by-Step)
### Step 1: ตรวจสอบสถานะปัจจุบัน
คุณต้องเชื่อมต่อในฐานะ SYSDBA ผ่าน Container Database (CDB) เพื่อตรวจสอบโหมดการทำงาน

```sql
SQL
-- เชื่อมต่อด้วยสิทธิ์สูงสุด
CONN / AS SYSDBA

-- ตรวจสอบสถานะ Archivelog
ARCHIVE LOG LIST;
```

**IMPORTANT**
หากผลลัพธ์แสดงว่า "No Archive Mode" หมายความว่าระบบยังไม่ได้รับการปกป้อง และคุณต้องดำเนินการตามขั้นตอนถัดไป

### Step 2: วิธีเปลี่ยนเป็นโหมด ARCHIVELOG
การเปลี่ยนโหมดนี้จำเป็นต้องมีการ Restart Database ดังนั้นควรทำในช่วง Maintenance Window

- ปิด Database อย่างปลอดภัย:
    ```sql
    SQL
    SHUTDOWN IMMEDIATE;
    ```

- เปิด Database ในโหมด Mount:
    ```sql
    SQL
    STARTUP MOUNT;
    ```
- เปลี่ยนโหมดเป็น Archivelog:
    ```sql
    SQL
    ALTER DATABASE ARCHIVELOG;
    ```
- เปิดใช้งาน Database ปกติ:
    ```sql
    SQL
    ALTER DATABASE OPEN;
    ```

### Step 3: ยืนยันผลการตั้งค่า
รันคำสั่งเดิมอีกครั้งเพื่อความมั่นใจ:

```sql
SQL
ARCHIVE LOG LIST;
สถานะควรเปลี่ยนเป็น "Archive Mode" เรียบร้อยแล้ว
```
### ⚠️ ข้อควรระวัง
***Disk Space***: ไฟล์ Archive Log จะถูกสร้างขึ้นเรื่อยๆ ตามการเขียนข้อมูล อย่าลืมตรวจสอบพื้นที่ใน FRA (Flash Recovery Area) เพื่อไม่ให้ Disk เต็ม ซึ่งอาจทำให้ Database หยุดทำงานได้

***Backup Strategy***: เมื่อเปิดโหมดนี้แล้ว ควรวางแผนการทำ Backup ของไฟล์ Archive Log ออกไปยัง Storage อื่นอย่างสม่ำเสมอ