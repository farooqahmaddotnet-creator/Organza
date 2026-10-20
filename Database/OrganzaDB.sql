/* ============================================================
   Organzza - Manpower Management System
   SQL Server Database Schema
   Tools: ASP.NET Web Forms | LINQ to SQL | ADO.NET | SQL Server
   ============================================================ */

IF DB_ID('OrganzaDB') IS NULL
    CREATE DATABASE OrganzaDB;
GO

USE OrganzaDB;
GO

/* ---------- Drop old objects (clean re-runs) ---------- */
IF OBJECT_ID('dbo.ChatMessages', 'U') IS NOT NULL DROP TABLE dbo.ChatMessages;
IF OBJECT_ID('dbo.ChatRoomMembers', 'U') IS NOT NULL DROP TABLE dbo.ChatRoomMembers;
IF OBJECT_ID('dbo.ChatRooms', 'U') IS NOT NULL DROP TABLE dbo.ChatRooms;
IF OBJECT_ID('dbo.Payslips', 'U') IS NOT NULL DROP TABLE dbo.Payslips;
IF OBJECT_ID('dbo.PayrollRuns', 'U') IS NOT NULL DROP TABLE dbo.PayrollRuns;
IF OBJECT_ID('dbo.EmployeeSalaries', 'U') IS NOT NULL DROP TABLE dbo.EmployeeSalaries;
IF OBJECT_ID('dbo.NoticeReads', 'U') IS NOT NULL DROP TABLE dbo.NoticeReads;
IF OBJECT_ID('dbo.Notices', 'U') IS NOT NULL DROP TABLE dbo.Notices;
IF OBJECT_ID('dbo.LeaveBalances', 'U') IS NOT NULL DROP TABLE dbo.LeaveBalances;
IF OBJECT_ID('dbo.LeaveRequests', 'U') IS NOT NULL DROP TABLE dbo.LeaveRequests;
IF OBJECT_ID('dbo.LeaveTypes', 'U') IS NOT NULL DROP TABLE dbo.LeaveTypes;
IF OBJECT_ID('dbo.EmployeeShifts', 'U') IS NOT NULL DROP TABLE dbo.EmployeeShifts;
IF OBJECT_ID('dbo.Shifts', 'U') IS NOT NULL DROP TABLE dbo.Shifts;
IF OBJECT_ID('dbo.Attendance', 'U') IS NOT NULL DROP TABLE dbo.Attendance;
IF OBJECT_ID('dbo.Users', 'U') IS NOT NULL DROP TABLE dbo.Users;
IF OBJECT_ID('dbo.Departments', 'U') IS NOT NULL DROP TABLE dbo.Departments;
GO

/* ---------- Departments ---------- */
CREATE TABLE dbo.Departments
(
    DepartmentId   INT IDENTITY(1,1) PRIMARY KEY,
    DepartmentName NVARCHAR(100) NOT NULL,
    DepartmentCode NVARCHAR(20)  NOT NULL UNIQUE,
    HeadOfDepartment NVARCHAR(100) NULL,
    IsActive       BIT NOT NULL CONSTRAINT DF_Departments_IsActive DEFAULT(1)
);
GO

/* ---------- Users / Employees ---------- */
CREATE TABLE dbo.Users
(
    EmployeeId    INT IDENTITY(1,1) PRIMARY KEY,
    UserName      NVARCHAR(50)  NOT NULL UNIQUE,
    PasswordHash  NVARCHAR(200) NOT NULL,
    Salt          NVARCHAR(50)  NOT NULL,
    FullName      NVARCHAR(150) NOT NULL,
    Email         NVARCHAR(150) NULL,
    Phone         NVARCHAR(20)  NULL,
    Role          NVARCHAR(30)  NOT NULL,          -- Admin | HR | Manager | Employee
    DepartmentId  INT NULL,
    Designation   NVARCHAR(100) NULL,
    JoiningDate   DATE NULL,
    ManagerId     INT NULL,
    BasicSalary   DECIMAL(18,2) NOT NULL CONSTRAINT DF_Users_BasicSalary DEFAULT(0),
    IsActive      BIT NOT NULL CONSTRAINT DF_Users_IsActive DEFAULT(1),
    CreatedOn     DATETIME NOT NULL CONSTRAINT DF_Users_CreatedOn DEFAULT(GETDATE()),
    CONSTRAINT FK_Users_Departments FOREIGN KEY (DepartmentId) REFERENCES dbo.Departments(DepartmentId),
    CONSTRAINT FK_Users_Manager    FOREIGN KEY (ManagerId)    REFERENCES dbo.Users(EmployeeId),
    CONSTRAINT CK_Users_Role CHECK (Role IN ('Admin','HR','Manager','Employee'))
);
GO

/* ---------- Shifts / Scheduling ---------- */
CREATE TABLE dbo.Shifts
(
    ShiftId    INT IDENTITY(1,1) PRIMARY KEY,
    ShiftName  NVARCHAR(50) NOT NULL,
    StartTime  TIME NOT NULL,
    EndTime    TIME NOT NULL,
    GraceMinutes INT NOT NULL CONSTRAINT DF_Shifts_Grace DEFAULT(15),
    IsActive   BIT NOT NULL CONSTRAINT DF_Shifts_IsActive DEFAULT(1)
);
GO

CREATE TABLE dbo.EmployeeShifts
(
    EmployeeShiftId INT IDENTITY(1,1) PRIMARY KEY,
    EmployeeId      INT NOT NULL,
    ShiftId         INT NOT NULL,
    EffectiveFrom   DATE NOT NULL,
    EffectiveTo     DATE NULL,
    WorkingDays     NVARCHAR(20) NOT NULL CONSTRAINT DF_EmployeeShifts_WorkingDays DEFAULT('1,2,3,4,5'), -- 1=Mon..7=Sun
    CONSTRAINT FK_EmployeeShifts_Users  FOREIGN KEY (EmployeeId) REFERENCES dbo.Users(EmployeeId),
    CONSTRAINT FK_EmployeeShifts_Shifts FOREIGN KEY (ShiftId)    REFERENCES dbo.Shifts(ShiftId)
);
GO

/* ---------- Attendance ---------- */
CREATE TABLE dbo.Attendance
(
    AttendanceId   BIGINT IDENTITY(1,1) PRIMARY KEY,
    EmployeeId     INT NOT NULL,
    AttendanceDate DATE NOT NULL,
    CheckInTime    DATETIME NULL,
    CheckOutTime   DATETIME NULL,
    Status         NVARCHAR(20) NOT NULL,          -- Present | Absent | HalfDay | Late | OnLeave | Holiday
    WorkingMinutes INT NULL,
    Remarks        NVARCHAR(200) NULL,
    MarkedBy       INT NULL,
    CONSTRAINT FK_Attendance_Users FOREIGN KEY (EmployeeId) REFERENCES dbo.Users(EmployeeId),
    CONSTRAINT FK_Attendance_MarkedBy FOREIGN KEY (MarkedBy) REFERENCES dbo.Users(EmployeeId),
    CONSTRAINT UQ_Attendance_Emp_Date UNIQUE (EmployeeId, AttendanceDate)
);
GO

/* ---------- Leave Management ---------- */
CREATE TABLE dbo.LeaveTypes
(
    LeaveTypeId   INT IDENTITY(1,1) PRIMARY KEY,
    TypeName      NVARCHAR(50) NOT NULL,
    DaysPerYear   INT NOT NULL,
    IsPaid        BIT NOT NULL CONSTRAINT DF_LeaveTypes_IsPaid DEFAULT(1),
    IsActive      BIT NOT NULL CONSTRAINT DF_LeaveTypes_IsActive DEFAULT(1)
);
GO

CREATE TABLE dbo.LeaveRequests
(
    RequestId      BIGINT IDENTITY(1,1) PRIMARY KEY,
    EmployeeId     INT NOT NULL,
    LeaveTypeId    INT NOT NULL,
    FromDate       DATE NOT NULL,
    ToDate         DATE NOT NULL,
    TotalDays      DECIMAL(5,1) NOT NULL,
    Reason         NVARCHAR(500) NOT NULL,
    Status         NVARCHAR(20) NOT NULL CONSTRAINT DF_LeaveRequests_Status DEFAULT('Pending'), -- Pending | Approved | Rejected | Cancelled
    AppliedOn      DATETIME NOT NULL CONSTRAINT DF_LeaveRequests_AppliedOn DEFAULT(GETDATE()),
    ApprovedBy     INT NULL,
    ApprovedOn     DATETIME NULL,
    Remarks        NVARCHAR(300) NULL,
    CONSTRAINT FK_LeaveRequests_Users     FOREIGN KEY (EmployeeId) REFERENCES dbo.Users(EmployeeId),
    CONSTRAINT FK_LeaveRequests_Types     FOREIGN KEY (LeaveTypeId) REFERENCES dbo.LeaveTypes(LeaveTypeId),
    CONSTRAINT FK_LeaveRequests_Approver  FOREIGN KEY (ApprovedBy)  REFERENCES dbo.Users(EmployeeId),
    CONSTRAINT CK_LeaveRequests_Dates CHECK (ToDate >= FromDate)
);
GO

CREATE TABLE dbo.LeaveBalances
(
    BalanceId      INT IDENTITY(1,1) PRIMARY KEY,
    EmployeeId     INT NOT NULL,
    LeaveTypeId    INT NOT NULL,
    CalendarYear   INT NOT NULL,
    TotalDays      DECIMAL(5,1) NOT NULL CONSTRAINT DF_LeaveBalances_Total DEFAULT(0),
    UsedDays       DECIMAL(5,1) NOT NULL CONSTRAINT DF_LeaveBalances_Used DEFAULT(0),
    CONSTRAINT UQ_LeaveBalances UNIQUE (EmployeeId, LeaveTypeId, CalendarYear),
    CONSTRAINT FK_LeaveBalances_Users FOREIGN KEY (EmployeeId)  REFERENCES dbo.Users(EmployeeId),
    CONSTRAINT FK_LeaveBalances_Type FOREIGN KEY (LeaveTypeId) REFERENCES dbo.LeaveTypes(LeaveTypeId)
);
GO

/* ---------- Notices & Announcements ---------- */
CREATE TABLE dbo.Notices
(
    NoticeId     BIGINT IDENTITY(1,1) PRIMARY KEY,
    Title        NVARCHAR(200) NOT NULL,
    Content      NVARCHAR(MAX) NOT NULL,
    Category     NVARCHAR(50) NOT NULL,            -- General | HR | Finance | IT | Safety | Event
    Priority     NVARCHAR(20) NOT NULL CONSTRAINT DF_Notices_Priority DEFAULT('Normal'), -- Low | Normal | High | Critical
    TargetRole   NVARCHAR(30)  NULL,               -- NULL = all roles
    CreatedBy    INT NOT NULL,
    CreatedOn    DATETIME NOT NULL CONSTRAINT DF_Notices_CreatedOn DEFAULT(GETDATE()),
    PublishFrom  DATE NULL,
    PublishTo    DATE NULL,
    IsActive     BIT NOT NULL CONSTRAINT DF_Notices_IsActive DEFAULT(1),
    CONSTRAINT FK_Notices_Users FOREIGN KEY (CreatedBy) REFERENCES dbo.Users(EmployeeId)
);
GO

CREATE TABLE dbo.NoticeReads
(
    NoticeReadId BIGINT IDENTITY(1,1) PRIMARY KEY,
    NoticeId     BIGINT NOT NULL,
    EmployeeId   INT NOT NULL,
    ReadOn       DATETIME NOT NULL CONSTRAINT DF_NoticeReads_ReadOn DEFAULT(GETDATE()),
    CONSTRAINT UQ_NoticeReads UNIQUE (NoticeId, EmployeeId),
    CONSTRAINT FK_NoticeReads_Notices FOREIGN KEY (NoticeId)   REFERENCES dbo.Notices(NoticeId) ON DELETE CASCADE,
    CONSTRAINT FK_NoticeReads_Users   FOREIGN KEY (EmployeeId) REFERENCES dbo.Users(EmployeeId)
);
GO

/* ---------- Organzza Chat ---------- */
CREATE TABLE dbo.ChatRooms
(
    RoomId       BIGINT IDENTITY(1,1) PRIMARY KEY,
    RoomName     NVARCHAR(100) NOT NULL,
    CreatedBy    INT NOT NULL,
    CreatedOn    DATETIME NOT NULL CONSTRAINT DF_ChatRooms_CreatedOn DEFAULT(GETDATE()),
    CONSTRAINT FK_ChatRooms_Users FOREIGN KEY (CreatedBy) REFERENCES dbo.Users(EmployeeId)
);
GO

CREATE TABLE dbo.ChatRoomMembers
(
    RoomId       BIGINT NOT NULL,
    EmployeeId   INT NOT NULL,
    JoinedOn     DATETIME NOT NULL CONSTRAINT DF_ChatRoomMembers_JoinedOn DEFAULT(GETDATE()),
    PRIMARY KEY (RoomId, EmployeeId),
    CONSTRAINT FK_ChatRoomMembers_Rooms FOREIGN KEY (RoomId)     REFERENCES dbo.ChatRooms(RoomId) ON DELETE CASCADE,
    CONSTRAINT FK_ChatRoomMembers_Users FOREIGN KEY (EmployeeId) REFERENCES dbo.Users(EmployeeId)
);
GO

CREATE TABLE dbo.ChatMessages
(
    MessageId    BIGINT IDENTITY(1,1) PRIMARY KEY,
    SenderId     INT NOT NULL,
    ReceiverId   INT NULL,                         -- NULL when sent to a room
    RoomId       BIGINT NULL,                      -- NULL for 1-to-1 chat
    Message      NVARCHAR(1000) NOT NULL,
    SentOn       DATETIME NOT NULL CONSTRAINT DF_ChatMessages_SentOn DEFAULT(GETDATE()),
    IsRead       BIT NOT NULL CONSTRAINT DF_ChatMessages_IsRead DEFAULT(0),
    ReadOn       DATETIME NULL,
    CONSTRAINT FK_ChatMessages_Senders   FOREIGN KEY (SenderId)   REFERENCES dbo.Users(EmployeeId),
    CONSTRAINT FK_ChatMessages_Receivers FOREIGN KEY (ReceiverId) REFERENCES dbo.Users(EmployeeId),
    CONSTRAINT FK_ChatMessages_Rooms     FOREIGN KEY (RoomId)     REFERENCES dbo.ChatRooms(RoomId) ON DELETE CASCADE,
    CONSTRAINT CK_ChatMessages_Dest CHECK (ReceiverId IS NOT NULL OR RoomId IS NOT NULL)
);
GO

/* ---------- Payroll Management ---------- */
CREATE TABLE dbo.EmployeeSalaries
(
    EmployeeSalaryId INT IDENTITY(1,1) PRIMARY KEY,
    EmployeeId       INT NOT NULL,
    BasicPay         DECIMAL(18,2) NOT NULL,
    HouseAllowance   DECIMAL(18,2) NOT NULL CONSTRAINT DF_EmployeeSalaries_HA DEFAULT(0),
    TransportAllowance DECIMAL(18,2) NOT NULL CONSTRAINT DF_EmployeeSalaries_TA DEFAULT(0),
    MedicalAllowance DECIMAL(18,2) NOT NULL CONSTRAINT DF_EmployeeSalaries_MA DEFAULT(0),
    OtherAllowance   DECIMAL(18,2) NOT NULL CONSTRAINT DF_EmployeeSalaries_OA DEFAULT(0),
    ProvidentFund    DECIMAL(18,2) NOT NULL CONSTRAINT DF_EmployeeSalaries_PF DEFAULT(0),
    TaxPercent       DECIMAL(5,2)  NOT NULL CONSTRAINT DF_EmployeeSalaries_Tax DEFAULT(0),
    EffectiveFrom    DATE NOT NULL CONSTRAINT DF_EmployeeSalaries_From DEFAULT(GETDATE()),
    IsActive         BIT NOT NULL CONSTRAINT DF_EmployeeSalaries_IsActive DEFAULT(1),
    CONSTRAINT FK_EmployeeSalaries_Users FOREIGN KEY (EmployeeId) REFERENCES dbo.Users(EmployeeId)
);
GO

CREATE TABLE dbo.PayrollRuns
(
    PayrollId    BIGINT IDENTITY(1,1) PRIMARY KEY,
    EmployeeId   INT NOT NULL,
    PayMonth     INT NOT NULL,
    PayYear      INT NOT NULL,
    BasicPay     DECIMAL(18,2) NOT NULL,
    Allowances   DECIMAL(18,2) NOT NULL,
    GrossPay     DECIMAL(18,2) NOT NULL,
    Deductions   DECIMAL(18,2) NOT NULL,
    NetPay       DECIMAL(18,2) NOT NULL,
    Status       NVARCHAR(20) NOT NULL CONSTRAINT DF_PayrollRuns_Status DEFAULT('Draft'), -- Draft | Finalized | Paid
    ProcessedBy  INT NULL,
    ProcessedOn  DATETIME NULL,
    PaidOn       DATETIME NULL,
    CONSTRAINT UQ_PayrollRuns UNIQUE (EmployeeId, PayMonth, PayYear),
    CONSTRAINT FK_PayrollRuns_Users   FOREIGN KEY (EmployeeId)  REFERENCES dbo.Users(EmployeeId),
    CONSTRAINT FK_PayrollRuns_Process FOREIGN KEY (ProcessedBy) REFERENCES dbo.Users(EmployeeId)
);
GO

CREATE TABLE dbo.Payslips
(
    PayslipId    BIGINT IDENTITY(1,1) PRIMARY KEY,
    PayrollId    BIGINT NOT NULL,
    IssuedOn     DATETIME NOT NULL CONSTRAINT DF_Payslips_IssuedOn DEFAULT(GETDATE()),
    Notes        NVARCHAR(300) NULL,
    CONSTRAINT FK_Payslips_Payroll FOREIGN KEY (PayrollId) REFERENCES dbo.PayrollRuns(PayrollId)
);
GO

PRINT 'OrganzaDB schema created successfully.';
GO
