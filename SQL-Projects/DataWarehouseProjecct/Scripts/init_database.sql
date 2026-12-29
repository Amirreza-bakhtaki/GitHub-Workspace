/*
=============================================================
Create Database and Schemas
=============================================================
هدف اسکریپت : 
این اسکریپت ابتدا بررسی می‌کند که آیا پایگاه داده‌ای با نام مشخص‌شده از قبل وجود دارد یا خیر
اگر پایگاه داده از قبل وجود داشته باشد، ابتدا آن را حذف می‌کند و سپس مجدداً از ابتدا می‌سازد
در ادامه، سه ساختار مجزا برای دسته‌بندی و سازمان‌دهی اطلاعات در داخل پایگاه داده ایجاد می‌کند
نام این سه ساختار عبارت‌اند از:
bronze,silver,gold

هشدار:
اجرای این اسکریپت باعث حذف کامل پایگاه داده‌ای با نام مشخص‌شده خواهد شد، در صورتی که از قبل وجود داشته باشد
تمام اطلاعات موجود در این پایگاه داده برای همیشه حذف خواهند شد
بنابراین، پیش از اجرای اسکریپت با احتیاط عمل کنید و مطمئن شوید که از اطلاعات خود نسخه پشتیبان مناسبی تهیه کرده‌اید
*/

USE master;
GO

-- Drop and recreate the 'DataWarehouse' database
IF EXISTS (SELECT 1 FROM sys.databases WHERE name = 'DataWarehouse')
BEGIN
    ALTER DATABASE DataWarehouse SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE DataWarehouse;
END;
GO

-- Create the 'DataWarehouseProject' database
CREATE DATABASE DataWarehouseProject;
GO
USE DataWarehouseProject;
GO

-- Create Schemas
CREATE SCHEMA bronze;
GO

CREATE SCHEMA silver;
GO

CREATE SCHEMA gold;
GO