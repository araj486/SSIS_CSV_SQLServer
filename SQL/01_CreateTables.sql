IF DB_ID(N'SSISDemo') IS NULL
    CREATE DATABASE SSISDemo;
GO
USE SSISDemo;
GO

IF OBJECT_ID(N'dbo.EmployeeImportReject', N'U') IS NULL
CREATE TABLE dbo.EmployeeImportReject
(
    RejectID bigint IDENTITY(1,1) PRIMARY KEY,
    RawRow nvarchar(max) NULL,
    ErrorMessage nvarchar(2000) NOT NULL,
    RejectedAtUtc datetime2(0) NOT NULL
        CONSTRAINT DF_EmployeeImportReject_RejectedAtUtc DEFAULT SYSUTCDATETIME()
);
GO

IF OBJECT_ID(N'dbo.Employee', N'U') IS NULL
CREATE TABLE dbo.Employee
(
    EmployeeID int NOT NULL PRIMARY KEY,
    FirstName nvarchar(100) NOT NULL,
    LastName nvarchar(100) NOT NULL,
    Email nvarchar(320) NULL,
    Department nvarchar(100) NULL,
    Salary decimal(18,2) NULL,
    JoiningDate date NULL,
    ImportedAtUtc datetime2(0) NOT NULL
        CONSTRAINT DF_Employee_ImportedAtUtc DEFAULT SYSUTCDATETIME()
);
GO
