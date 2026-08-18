-- SQL Server | Banco e schema do Data Warehouse

USE master;
GO

IF DB_ID(N'compras_normalizada') IS NULL
BEGIN
    CREATE DATABASE compras_normalizada;
END;
GO

USE compras_normalizada;
GO

IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = N'DW')
BEGIN
    EXEC(N'CREATE SCHEMA DW');
END;
GO

