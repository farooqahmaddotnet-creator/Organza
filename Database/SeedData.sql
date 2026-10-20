/* ============================================================
   Organzza - Seed Data
   Run AFTER OrganzaDB.sql
   Default logins (passwords hashed with salt = ORGANZA):
     Admin     / Admin@123
     HR        / HR@123
     Manager1  / Manager@123
     Employee1 / Employee@123
   ============================================================ */

USE OrganzaDB;
GO

/* ---------- Departments ---------- */
SET IDENTITY_INSERT dbo.Departments ON;
MERGE dbo.Departments AS t
USING (VALUES
    (1, N'Executive Office',   N'EXO', N'Ayesha Rahman'),
    (2, N'Human Resources',    N'HRD', N'Sarah Khan'),
    (3, N'Finance & Accounts', N'FIN', N'Imran Malik'),
    (4, N'Information Tech',   N'ITE', N'Ali Hassan'),
    (5, N'Operations',         N'OPS', N'Zara Ahmed')
) AS s(DepartmentId, DepartmentName, DepartmentCode, HeadOfDepartment)
ON t.DepartmentId = s.DepartmentId
WHEN NOT MATCHED THEN
    INSERT (DepartmentId, DepartmentName, DepartmentCode, HeadOfDepartment)
    VALUES (s.DepartmentId, s.DepartmentName, s.DepartmentCode, s.HeadOfDepartment);
SET IDENTITY_INSERT dbo.Departments OFF;
GO

/* ---------- Users ---------- */
-- Hashes: SHA256(Salt + Password), Salt = ORGANZA
SET IDENTITY_INSERT dbo.Users ON;
MERGE dbo.Users AS t
USING (VALUES
    (1,  N'admin',     N'1sI8ArXvWijLHX+80Y6fMvbWFaIJcrDK21VMAzH/si4=',  N'ORGANZA', N'Ayesha Rahman',  N'admin@organzza.com',   N'01700000001', N'Admin',    1, N'Chief Executive Officer',   '2020-01-15', NULL, 250000),
    (2,  N'hr',        N'TNuu6Q7C+pe/ePm+omgisIT1N7sM2eV8BKjyuQD3ebg=',  N'ORGANZA', N'Sarah Khan',     N'hr@organzza.com',      N'01700000002', N'HR',       2, N'HR Director',               '2020-02-01', 1,   120000),
    (3,  N'manager1',  N'6Pviqs+AYVU71dmLo33HuRQI9hzrCBFoz4zNO+GpUHk=',  N'ORGANZA', N'Imran Malik',    N'manager1@organzza.com', N'01700000003', N'Manager',  3, N'Finance Manager',           '2020-03-10', 1,   95000),
    (4,  N'manager2',  N'6Pviqs+AYVU71dmLo33HuRQI9hzrCBFoz4zNO+GpUHk=',  N'ORGANZA', N'Zara Ahmed',     N'manager2@organzza.com', N'01700000004', N'Manager',  5, N'Operations Manager',        '2020-05-20', 1,   90000),
    (5,  N'employee1', N'Q5Jdr8UGMqqbxXfPipExCquY10L1DmDtOsfbdQsMWhI=',  N'ORGANZA', N'Ali Hassan',     N'employee1@organzza.com',N'01700000005', N'Employee', 4, N'Software Engineer',         '2021-01-11', 2,   55000),
    (6,  N'employee2', N'Q5Jdr8UGMqqbxXfPipExCquY10L1DmDtOsfbdQsMWhI=',  N'ORGANZA', N'Nusrat Jahan',   N'employee2@organzza.com',N'01700000006', N'Employee', 4, N'UI/UX Designer',            '2021-04-01', 2,   48000),
    (7,  N'employee3', N'Q5Jdr8UGMqqbxXfPipExCquY10L1DmDtOsfbdQsMWhI=',  N'ORGANZA', N'Karim Uddin',    N'employee3@organzza.com',N'01700000007', N'Employee', 5, N'Supervisor',                '2021-06-15', 4,   42000),
    (8,  N'employee4', N'Q5Jdr8UGMqqbxXfPipExCquY10L1DmDtOsfbdQsMWhI=',  N'ORGANZA', N'Fatima Noor',    N'employee4@organzza.com',N'01700000008', N'Employee', 3, N'Accountant',                '2022-02-01', 3,   45000)
) AS s(EmployeeId, UserName, PasswordHash, Salt, FullName, Email, Phone, Role, DepartmentId, Designation, JoiningDate, ManagerId, BasicSalary)
ON t.EmployeeId = s.EmployeeId
WHEN NOT MATCHED THEN
    INSERT (EmployeeId, UserName, PasswordHash, Salt, FullName, Email, Phone, Role, DepartmentId, Designation, JoiningDate, ManagerId, BasicSalary)
    VALUES (s.EmployeeId, s.UserName, s.PasswordHash, s.Salt, s.FullName, s.Email, s.Phone, s.Role, s.DepartmentId, s.Designation, s.JoiningDate, s.ManagerId, s.BasicSalary);
SET IDENTITY_INSERT dbo.Users OFF;
GO

/* ---------- Shifts ---------- */
SET IDENTITY_INSERT dbo.Shifts ON;
MERGE dbo.Shifts AS t
USING (VALUES
    (1, N'Day Shift',      CAST('09:00:00' AS TIME), CAST('18:00:00' AS TIME), 15),
    (2, N'Evening Shift',  CAST('14:00:00' AS TIME), CAST('23:00:00' AS TIME), 15),
    (3, N'Night Shift',    CAST('22:00:00' AS TIME), CAST('07:00:00' AS TIME), 30)
) AS s(ShiftId, ShiftName, StartTime, EndTime, GraceMinutes)
ON t.ShiftId = s.ShiftId
WHEN NOT MATCHED THEN
    INSERT (ShiftId, ShiftName, StartTime, EndTime, GraceMinutes)
    VALUES (s.ShiftId, s.ShiftName, s.StartTime, s.EndTime, s.GraceMinutes);
SET IDENTITY_INSERT dbo.Shifts OFF;
GO

/* ---------- Employee Shift Assignments (current) ---------- */
DELETE FROM dbo.EmployeeShifts;
INSERT INTO dbo.EmployeeShifts (EmployeeId, ShiftId, EffectiveFrom, WorkingDays)
VALUES
    (1, 1, '2025-01-01', '1,2,3,4,5'),
    (2, 1, '2025-01-01', '1,2,3,4,5'),
    (3, 1, '2025-01-01', '1,2,3,4,5'),
    (4, 2, '2025-01-01', '1,2,3,4,5'),
    (5, 1, '2025-01-01', '1,2,3,4,5'),
    (6, 1, '2025-01-01', '1,2,3,4,5'),
    (7, 2, '2025-01-01', '1,2,3,4,5'),
    (8, 1, '2025-01-01', '1,2,3,4,5');
GO

/* ---------- Leave Types ---------- */
SET IDENTITY_INSERT dbo.LeaveTypes ON;
MERGE dbo.LeaveTypes AS t
USING (VALUES
    (1, N'Casual Leave',     10, 1),
    (2, N'Sick Leave',        7, 1),
    (3, N'Annual Leave',     15, 1),
    (4, N'Earned Leave',      8, 1),
    (5, N'Maternity Leave',  90, 1),
    (6, N'Unpaid Leave',     30, 0)
) AS s(LeaveTypeId, TypeName, DaysPerYear, IsPaid)
ON t.LeaveTypeId = s.LeaveTypeId
WHEN NOT MATCHED THEN
    INSERT (LeaveTypeId, TypeName, DaysPerYear, IsPaid)
    VALUES (s.LeaveTypeId, s.TypeName, s.DaysPerYear, s.IsPaid);
SET IDENTITY_INSERT dbo.LeaveTypes OFF;
GO

/* ---------- Leave Balances (current year) ---------- */
DECLARE @Y INT = YEAR(GETDATE());
DELETE FROM dbo.LeaveBalances WHERE CalendarYear = @Y;

INSERT INTO dbo.LeaveBalances (EmployeeId, LeaveTypeId, CalendarYear, TotalDays, UsedDays)
SELECT u.EmployeeId, lt.LeaveTypeId, @Y, lt.DaysPerYear, 0
FROM dbo.Users u
CROSS JOIN dbo.LeaveTypes lt
WHERE u.IsActive = 1;

UPDATE dbo.LeaveBalances SET UsedDays = 2 WHERE EmployeeId = 5 AND LeaveTypeId = 1 AND CalendarYear = @Y;
UPDATE dbo.LeaveBalances SET UsedDays = 3 WHERE EmployeeId = 6 AND LeaveTypeId = 3 AND CalendarYear = @Y;
GO

/* ---------- Sample Attendance (last 7 days) ---------- */
DELETE FROM dbo.Attendance WHERE AttendanceDate >= DATEADD(DAY, -7, CAST(GETDATE() AS DATE));

INSERT INTO dbo.Attendance (EmployeeId, AttendanceDate, CheckInTime, CheckOutTime, Status, WorkingMinutes, Remarks, MarkedBy)
SELECT
    u.EmployeeId,
    d.AttendanceDate,
    DATEADD(HOUR, CASE WHEN u.EmployeeId = 4 THEN 14 ELSE 9 END, CAST(d.AttendanceDate AS DATETIME)),
    DATEADD(HOUR, CASE WHEN u.EmployeeId = 4 THEN 23 ELSE 18 END, CAST(d.AttendanceDate AS DATETIME)),
    CASE WHEN u.EmployeeId = 6 AND d.AttendanceDate = DATEADD(DAY, -2, CAST(GETDATE() AS DATE)) THEN 'Absent'
         WHEN u.EmployeeId IN (3, 7) AND d.AttendanceDate = DATEADD(DAY, -3, CAST(GETDATE() AS DATE)) THEN 'OnLeave'
         ELSE 'Present' END,
    CASE WHEN u.EmployeeId = 6 AND d.AttendanceDate = DATEADD(DAY, -2, CAST(GETDATE() AS DATE)) THEN NULL ELSE 540 END,
    NULL,
    2
FROM dbo.Users u
CROSS JOIN (SELECT CAST(DATEADD(DAY, -n, CAST(GETDATE() AS DATE)) AS DATE) AS AttendanceDate
            FROM (VALUES (0),(1),(2),(3),(4),(5),(6)) v(n)) d
WHERE u.IsActive = 1
  AND DATEPART(WEEKDAY, d.AttendanceDate) BETWEEN 2 AND 6; -- Mon-Fri
GO

/* ---------- Notices ---------- */
DELETE FROM dbo.Notices;

INSERT INTO dbo.Notices (Title, Content, Category, Priority, TargetRole, CreatedBy, PublishFrom, PublishTo)
VALUES
(N'Welcome to Organzza',
 N'Organzza is now live for all executives and employees. Use this portal for attendance, leave, notices, internal chat and payroll queries.',
 N'General', N'High', NULL, 1, DATEADD(DAY, -30, GETDATE()), DATEADD(DAY, 90, GETDATE())),
(N'New Leave Policy Update',
 N'Annual leave balance is now pro-rated from the date of joining. Managers must approve leave requests within 48 hours.',
 N'HR', N'High', NULL, 2, DATEADD(DAY, -15, GETDATE()), NULL),
(N'Monthly Payroll Processing',
 N'Payroll for this month will be finalized on the 25th. Please verify your attendance before that date.',
 N'Finance', N'Normal', NULL, 3, DATEADD(DAY, -7, GETDATE()), NULL),
(N'System Maintenance Window',
 N'Servers will be under maintenance on Saturday 02:00-04:00 AM. Chat may be briefly unavailable.',
 N'IT', N'Normal', NULL, 5, DATEADD(DAY, -2, GETDATE()), DATEADD(DAY, 3, GETDATE())),
(N'Safety Training Reminder',
 N'All operations staff must complete the quarterly safety refresher before end of month.',
 N'Safety', N'Critical', N'Employee', 4, DATEADD(DAY, -5, GETDATE()), DATEADD(DAY, 20, GETDATE()));
GO

/* ---------- Chat Rooms ---------- */
DELETE FROM dbo.ChatRoomMembers;
DELETE FROM dbo.ChatRooms;

INSERT INTO dbo.ChatRooms (RoomName, CreatedBy)
VALUES (N'General Discussion', 1), (N'HR Support', 2), (N'IT Helpdesk', 5);

INSERT INTO dbo.ChatRoomMembers (RoomId, EmployeeId)
SELECT r.RoomId, u.EmployeeId
FROM dbo.ChatRooms r
CROSS JOIN dbo.Users u
WHERE u.IsActive = 1;
GO

/* ---------- Employee Salary Structures ---------- */
DELETE FROM dbo.EmployeeSalaries;

INSERT INTO dbo.EmployeeSalaries (EmployeeId, BasicPay, HouseAllowance, TransportAllowance, MedicalAllowance, OtherAllowance, ProvidentFund, TaxPercent, EffectiveFrom)
SELECT
    EmployeeId,
    BasicSalary,
    ROUND(BasicSalary * 0.40, 2),
    ROUND(BasicSalary * 0.10, 2),
    ROUND(BasicSalary * 0.05, 2),
    ROUND(BasicSalary * 0.05, 2),
    ROUND(BasicSalary * 0.10, 2),
    CASE WHEN BasicSalary >= 100000 THEN 15.00
         WHEN BasicSalary >= 50000  THEN 10.00
         ELSE 5.00 END,
    DATEADD(MONTH, -6, GETDATE())
FROM dbo.Users
WHERE IsActive = 1;
GO

/* ---------- Sample payroll for previous month ---------- */
DECLARE @M INT = MONTH(DATEADD(MONTH, -1, GETDATE()));
DECLARE @Y INT = YEAR(DATEADD(MONTH, -1, GETDATE()));

DELETE FROM dbo.Payslips;
DELETE FROM dbo.PayrollRuns WHERE PayMonth = @M AND PayYear = @Y;

INSERT INTO dbo.PayrollRuns
    (EmployeeId, PayMonth, PayYear, BasicPay, Allowances, GrossPay, Deductions, NetPay, Status, ProcessedBy, ProcessedOn)
SELECT
    s.EmployeeId,
    @M,
    @Y,
    s.BasicPay,
    s.HouseAllowance + s.TransportAllowance + s.MedicalAllowance + s.OtherAllowance,
    s.BasicPay + s.HouseAllowance + s.TransportAllowance + s.MedicalAllowance + s.OtherAllowance,
    s.ProvidentFund + ROUND((s.BasicPay + s.HouseAllowance + s.TransportAllowance + s.MedicalAllowance + s.OtherAllowance) * s.TaxPercent / 100.0, 2),
    (s.BasicPay + s.HouseAllowance + s.TransportAllowance + s.MedicalAllowance + s.OtherAllowance)
      - (s.ProvidentFund + ROUND((s.BasicPay + s.HouseAllowance + s.TransportAllowance + s.MedicalAllowance + s.OtherAllowance) * s.TaxPercent / 100.0, 2)),
    'Paid',
    2,
    DATEADD(DAY, -5, GETDATE())
FROM dbo.EmployeeSalaries s
WHERE s.IsActive = 1;
GO

PRINT 'OrganzaDB seed data loaded.';
GO
