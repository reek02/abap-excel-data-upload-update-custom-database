## 🏷️ Title
**SAP ABAP Report for Excel Data Upload to Custom Table with Upsert Logic**

---

## 🧾 Overview

This project demonstrates an SAP ABAP report program that uploads data from an Excel (.xlsx) file and updates a custom database table using that data.

The report provides a file selection option on the selection screen, allowing users to choose an Excel file from the frontend system. The program reads all data from the Excel file into an internal table, processes and validates the data, and then maps it to a custom SAP table.

It implements an upsert mechanism, meaning:

- Existing records are updated  
- New records are inserted  

This solution showcases an end-to-end data upload flow including file handling, Excel parsing, dynamic internal table processing, and database operations in ABAP.

---

## 🚀 Features

-  Upload Excel (.xlsx) file from frontend
-  Selection-screen file input with F4 help
-  Reads Excel into internal table
-  Dynamic mapping using field-symbols
-  Data validation and cleansing
-  Handles numeric conversion safely
-  Upsert logic (INSERT / UPDATE)
-  Error handling using TRY-CATCH

---

## 📂 Project Structure

```
abap-excel-data-upload-update-custom-database/
│
├── src/
│   └── zreek_emp_excel.abap
│
├── sample-data/
│   └── employee_template.xlsx
│
└── README.md
```

---

## 📥 Excel Template Location

Place your Excel file here:

```
sample-data/employee_template.xlsx
```

---

## 📑 Expected Excel Format

| EMP_ID | EMP_NAME | AGE | GENDER | DEPT | SALARY | CURRENCY | JOIN_DATE |
|--------|----------|-----|--------|------|--------|----------|-----------|
| 101    | John     | 30  | M      | IT   | 50000  | INR      | 20230101  |

### Notes:
- Sheet name must be **Sheet1**
- First row must be header
- Numeric fields should not contain invalid data
- Salary may contain commas (handled in code)

---

## ▶️ Execution Steps

1. Create a custom table (`ZREEK_EMPLOYEE`) with relevant fields and some initial sample data
2. Open transaction **SE38 / SA38**
3. Execute program `ZREEK_EMP_EXCEL`
4. Select Excel file using F4 help
5. Run the report

---

## 🔄 Processing Flow

Excel File → Upload → Convert → Internal Table → Validate → Map → Database Update

---

## 🔁 Upsert Logic

| Condition | Action |
|----------|--------|
| Record exists | UPDATE |
| Record does not exist | INSERT |

---

## 💡 Purpose

- Automate bulk upload of data into SAP
- Reduce manual effort
- Ensure data consistency
- Demonstrate Excel handling in ABAP

---

## 🏷️ Tags

`sap` `abap` `excel-upload` `data-import` `sap-abap`

---

## 👨‍💻 Author

Reekparna Sen  
SAP ABAP Developer
