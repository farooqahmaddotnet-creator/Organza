/* ============================================================
   Organzza - Garments Factory Sample Data
   ------------------------------------------------------------------
   Purpose : Loads a realistic ready-made-garments (RMG) factory
             dataset into OrganzaDB (Bangladesh context).
   Run AFTER OrganzaDB.sql (schema). Replaces the generic demo data.
   ------------------------------------------------------------------
   Demo logins (PasswordHash = SHA256(Salt + Password), Salt kept as ORGANZA):
     Admin    : admin      / Admin@123
     HR       : hr         / HR@123
     Manager  : manager1.. / Manager@123   (usernames *.._mgr)
     Employee : employee*  / Employee@123  (production & office staff)
   ------------------------------------------------------------------
   Tables loaded:
     Departments, Users, Shifts, EmployeeShifts, LeaveTypes,
     LeaveBalances, Attendance (last 7 weeks, working days),
     Notices, ChatRooms, ChatRoomMembers, ChatMessages,
     EmployeeSalaries, PayrollRuns + Payslips (previous month).
   ============================================================ */

USE OrganzaDB;
GO

/* ---------- 1. Clear existing data (FK-safe order) ---------- */
DELETE FROM dbo.Payslips;
DELETE FROM dbo.PayrollRuns;
DELETE FROM dbo.EmployeeSalaries;
DELETE FROM dbo.ChatMessages;
DELETE FROM dbo.ChatRoomMembers;
DELETE FROM dbo.ChatRooms;
DELETE FROM dbo.NoticeReads;
DELETE FROM dbo.Notices;
DELETE FROM dbo.LeaveBalances;
DELETE FROM dbo.LeaveRequests;
DELETE FROM dbo.Attendance;
DELETE FROM dbo.EmployeeShifts;
DELETE FROM dbo.Users;
DELETE FROM dbo.Departments;
DELETE FROM dbo.LeaveTypes;
DELETE FROM dbo.Shifts;
GO
Select * from dbo.Departments
/* ---------- 2. Departments ---------- */
SET IDENTITY_INSERT dbo.Departments ON;
INSERT INTO dbo.Departments (DepartmentId, DepartmentName, DepartmentCode, HeadOfDepartment, IsActive)
VALUES
    (1,  N'Executive Office',            N'EXO', N'Ayesha Rahman',         1),
    (2,  N'Human Resources & Admin',     N'HRA', N'Sarah Khan',            1),
    (3,  N'Finance & Accounts',          N'FIN', N'Imran Malik',           1),
    (4,  N'Merchandising',               N'MER', N'Nadia Karim',           1),
    (5,  N'Cutting',                     N'CUT', N'Rafiqul Islam',         1),
    (6,  N'Sewing',                      N'SEW', N'Mahmuda Begum',         1),
    (7,  N'Finishing & Packing',         N'FNP', N'Jasim Uddin',           1),
    (8,  N'Quality Control',             N'QCC', N'Rubel Hossain',         1),
    (9,  N'Compliance & Welfare',        N'CMP', N'Fatema Akter',          1),
    (10, N'Industrial Engineering',      N'IEN', N'Shahidul Alam',         1),
    (11, N'Maintenance',                 N'MNT', N'Anwar Hossain',         1),
    (12, N'Information Technology',      N'ITE', N'Ali Hassan',            1),
    (13, N'Store & Inventory',           N'STO', N'Kamal Ahmed',           1),
    (14, N'Security & Transport',        N'SCT', N'Nasir Khan',            1);
SET IDENTITY_INSERT dbo.Departments OFF;
GO

/* ---------- 3. Users (43 employees) ---------- */
-- Hashes: Admin@123 / HR@123 / Manager@123 / Employee@123 as above.
SET IDENTITY_INSERT dbo.Users ON;
INSERT INTO dbo.Users
    (EmployeeId, UserName, PasswordHash, Salt, FullName, Email, Phone, Role,
     DepartmentId, Designation, JoiningDate, ManagerId, BasicSalary, IsActive, CreatedOn)
VALUES
-- Management & Admin
    (1,  N'admin',         N'1sI8ArXvWijLHX+80Y6fMvbWFaIJcrDK21VMAzH/si4=', N'ORGANZA', N'Ayesha Rahman',  N'admin@organzza.com',     N'01710000001', N'Admin',    1,  N'Chief Executive Officer',   '2019-01-01', NULL, 250000, 1, GETDATE()),
    (2,  N'hr',            N'TNuu6Q7C+pe/ePm+omgisIT1N7sM2eV8BKjyuQD3ebg=', N'ORGANZA', N'Sarah Khan',     N'hr@organzza.com',        N'01710000002', N'HR',       2,  N'HR & Admin Director',       '2019-02-01', 1,   120000, 1, GETDATE()),
    (3,  N'factory_mgr',   N'6Pviqs+AYVU71dmLo33HuRQI9hzrCBFoz4zNO+GpUHk=', N'ORGANZA', N'Rashed Karim',   N'factory@organzza.com',   N'01710000003', N'Manager',  1,  N'Factory Manager',           '2019-03-01', 1,   180000, 1, GETDATE()),
-- Department heads
    (4,  N'fin_mgr',       N'6Pviqs+AYVU71dmLo33HuRQI9hzrCBFoz4zNO+GpUHk=', N'ORGANZA', N'Imran Malik',    N'fin@organzza.com',       N'01710000004', N'Manager',  3,  N'Finance Manager',           '2019-04-01', 1,   95000,  1, GETDATE()),
    (5,  N'mer_mgr',       N'6Pviqs+AYVU71dmLo33HuRQI9hzrCBFoz4zNO+GpUHk=', N'ORGANZA', N'Nadia Karim',    N'merch@organzza.com',     N'01710000005', N'Manager',  4,  N'Chief Merchandiser',        '2019-05-01', 1,   110000, 1, GETDATE()),
    (6,  N'cut_mgr',       N'6Pviqs+AYVU71dmLo33HuRQI9hzrCBFoz4zNO+GpUHk=', N'ORGANZA', N'Rafiqul Islam',  N'cutting@organzza.com',   N'01710000006', N'Manager',  5,  N'Cutting Manager',           '2019-06-01', 3,   70000,  1, GETDATE()),
    (7,  N'sew_mgr',       N'6Pviqs+AYVU71dmLo33HuRQI9hzrCBFoz4zNO+GpUHk=', N'ORGANZA', N'Mahmuda Begum',  N'sewing@organzza.com',    N'01710000007', N'Manager',  6,  N'Sewing Manager',            '2019-07-01', 3,   75000,  1, GETDATE()),
    (8,  N'finp_mgr',      N'6Pviqs+AYVU71dmLo33HuRQI9hzrCBFoz4zNO+GpUHk=', N'ORGANZA', N'Jasim Uddin',    N'finishing@organzza.com', N'01710000008', N'Manager',  7,  N'Finishing & Packing Manager', '2019-08-01', 3, 70000, 1, GETDATE()),
    (9,  N'qc_mgr',        N'6Pviqs+AYVU71dmLo33HuRQI9hzrCBFoz4zNO+GpUHk=', N'ORGANZA', N'Rubel Hossain',  N'quality@organzza.com',   N'01710000009', N'Manager',  8,  N'Quality Control Manager',   '2019-09-01', 3,   78000,  1, GETDATE()),
    (10, N'cmp_mgr',       N'6Pviqs+AYVU71dmLo33HuRQI9hzrCBFoz4zNO+GpUHk=', N'ORGANZA', N'Fatema Akter',   N'compliance@organzza.com',N'01710000010', N'Manager',  9,  N'Compliance & Welfare Manager', '2019-10-01', 1, 82000, 1, GETDATE()),
    (11, N'ie_mgr',        N'6Pviqs+AYVU71dmLo33HuRQI9hzrCBFoz4zNO+GpUHk=', N'ORGANZA', N'Shahidul Alam',  N'ie@organzza.com',        N'01710000011', N'Manager', 10, N'Industrial Engineering Manager', '2019-11-01', 3, 68000, 1, GETDATE()),
    (12, N'mnt_mgr',       N'6Pviqs+AYVU71dmLo33HuRQI9hzrCBFoz4zNO+GpUHk=', N'ORGANZA', N'Anwar Hossain',  N'maintenance@organzza.com', N'01710000012', N'Manager', 11, N'Maintenance Manager',      '2019-12-01', 3,   65000,  1, GETDATE()),
    (13, N'it_mgr',        N'6Pviqs+AYVU71dmLo33HuRQI9hzrCBFoz4zNO+GpUHk=', N'ORGANZA', N'Ali Hassan',     N'it@organzza.com',        N'01710000013', N'Manager', 12, N'IT Manager',                '2020-01-01', 1,   70000,  1, GETDATE()),
    (14, N'store_mgr',     N'6Pviqs+AYVU71dmLo33HuRQI9hzrCBFoz4zNO+GpUHk=', N'ORGANZA', N'Kamal Ahmed',    N'store@organzza.com',     N'01710000014', N'Manager', 13, N'Store & Inventory Manager', '2020-02-01', 3, 65000, 1, GETDATE()),
    (15, N'sct_mgr',       N'6Pviqs+AYVU71dmLo33HuRQI9hzrCBFoz4zNO+GpUHk=', N'ORGANZA', N'Nasir Khan',     N'security@organzza.com',  N'01710000015', N'Manager', 14, N'Security & Transport Manager', '2020-03-01', 1, 55000, 1, GETDATE()),
-- Merchanting / Office staff
    (16, N'mer_exec1',     N'Q5Jdr8UGMqqbxXfPipExCquY10L1DmDtOsfbdQsMWhI=', N'ORGANZA', N'Tanvir Hasan',   N'tanvir@organzza.com',    N'01710000016', N'Employee', 4,  N'Merchandiser',              '2021-01-05', 5,   45000,  1, GETDATE()),
    (17, N'mer_exec2',     N'Q5Jdr8UGMqqbxXfPipExCquY10L1DmDtOsfbdQsMWhI=', N'ORGANZA', N'Sohana Rahman',  N'sohana@organzza.com',    N'01710000017', N'Employee', 4,  N'Assistant Merchandiser',    '2021-03-09', 5,   35000,  1, GETDATE()),
    (43, N'acct_exec',     N'Q5Jdr8UGMqqbxXfPipExCquY10L1DmDtOsfbdQsMWhI=', N'ORGANZA', N'Mahmudul Hasan', N'mahmudul@organzza.com',  N'01710000043', N'Employee', 3,  N'Accounts Executive',        '2022-02-14', 4,   32000,  1, GETDATE()),
-- Cutting department
    (18, N'cut_sup',       N'Q5Jdr8UGMqqbxXfPipExCquY10L1DmDtOsfbdQsMWhI=', N'ORGANZA', N'Md. Shah Alam',  N'shahalam@organzza.com',  N'01710000018', N'Employee', 5,  N'Cutting Supervisor',        '2020-06-01', 6,   32000,  1, GETDATE()),
    (19, N'cut_op1',       N'Q5Jdr8UGMqqbxXfPipExCquY10L1DmDtOsfbdQsMWhI=', N'ORGANZA', N'Abdul Karim',    N'akarim@organzza.com',    N'01710000019', N'Employee', 5,  N'Cutting Operator',          '2021-04-12', 18,  18000,  1, GETDATE()),
    (20, N'cut_op2',       N'Q5Jdr8UGMqqbxXfPipExCquY10L1DmDtOsfbdQsMWhI=', N'ORGANZA', N'Ratan Mia',      N'ratan@organzza.com',     N'01710000020', N'Employee', 5,  N'Cutting Operator',          '2021-06-01', 18,  18000,  1, GETDATE()),
-- Sewing department (largest)
    (21, N'sew_sup',       N'Q5Jdr8UGMqqbxXfPipExCquY10L1DmDtOsfbdQsMWhI=', N'ORGANZA', N'Nasima Akter',   N'nasima@organzza.com',    N'01710000021', N'Employee', 6,  N'Line Supervisor',           '2020-08-10', 7,   30000,  1, GETDATE()),
    (22, N'sew_op1',       N'Q5Jdr8UGMqqbxXfPipExCquY10L1DmDtOsfbdQsMWhI=', N'ORGANZA', N'Rina Begum',     N'rina@organzza.com',      N'01710000022', N'Employee', 6,  N'Sewing Operator (Overlock)', '2021-05-06', 21, 17000, 1, GETDATE()),
    (23, N'sew_op2',       N'Q5Jdr8UGMqqbxXfPipExCquY10L1DmDtOsfbdQsMWhI=', N'ORGANZA', N'Salma Khatun',   N'salma@organzza.com',     N'01710000023', N'Employee', 6,  N'Sewing Operator (Flat)',     '2021-07-01', 21,  16500,  1, GETDATE()),
    (24, N'sew_op3',       N'Q5Jdr8UGMqqbxXfPipExCquY10L1DmDtOsfbdQsMWhI=', N'ORGANZA', N'Popy Nahar',     N'popy@organzza.com',      N'01710000024', N'Employee', 6,  N'Sewing Operator',           '2021-09-15', 21,  17000,  1, GETDATE()),
    (25, N'sew_hlp1',      N'Q5Jdr8UGMqqbxXfPipExCquY10L1DmDtOsfbdQsMWhI=', N'ORGANZA', N'Sohag Rana',     N'sohag@organzza.com',     N'01710000025', N'Employee', 6,  N'Sewing Helper',             '2022-01-10', 21,  13000,  1, GETDATE()),
    (26, N'sew_fin1',      N'Q5Jdr8UGMqqbxXfPipExCquY10L1DmDtOsfbdQsMWhI=', N'ORGANZA', N'Mina Akter',     N'mina@organzza.com',      N'01710000026', N'Employee', 6,  N'Finisher',                  '2022-03-20', 21,  15000,  1, GETDATE()),
    (27, N'sew_qc1',       N'Q5Jdr8UGMqqbxXfPipExCquY10L1DmDtOsfbdQsMWhI=', N'ORGANZA', N'Shimu Banik',    N'shimu@organzza.com',     N'01710000027', N'Employee', 6,  N'Line Quality Checker',      '2021-11-01', 21,  21000,  1, GETDATE()),
-- Finishing & packing
    (28, N'finp_sup',      N'Q5Jdr8UGMqqbxXfPipExCquY10L1DmDtOsfbdQsMWhI=', N'ORGANZA', N'Parvez Hossain', N'parvez@organzza.com',    N'01710000028', N'Employee', 7,  N'Finishing Supervisor',      '2020-10-01', 8,   30000,  1, GETDATE()),
    (29, N'finp_insp',     N'Q5Jdr8UGMqqbxXfPipExCquY10L1DmDtOsfbdQsMWhI=', N'ORGANZA', N'Liton Das',      N'liton@organzza.com',      N'01710000029', N'Employee', 7,  N'Quality Inspector',         '2021-02-15', 28,  20000,  1, GETDATE()),
    (30, N'finp_op1',      N'Q5Jdr8UGMqqbxXfPipExCquY10L1DmDtOsfbdQsMWhI=', N'ORGANZA', N'Mukta Rani',     N'mukta@organzza.com',     N'01710000030', N'Employee', 7,  N'Ironing Operator',          '2022-05-01', 28,  15000,  1, GETDATE()),
    (31, N'finp_pack',     N'Q5Jdr8UGMqqbxXfPipExCquY10L1DmDtOsfbdQsMWhI=', N'ORGANZA', N'Babul Akter',    N'babul@organzza.com',     N'01710000031', N'Employee', 7,  N'Packing Assistant',         '2022-08-10', 28,  13000,  1, GETDATE()),
-- Quality control
    (32, N'qc_insp1',      N'Q5Jdr8UGMqqbxXfPipExCquY10L1DmDtOsfbdQsMWhI=', N'ORGANZA', N'Hridoy Mia',     N'hridoy@organzza.com',    N'01710000032', N'Employee', 8,  N'Fabric Inspector',          '2021-08-01', 9,   22000,  1, GETDATE()),
    (33, N'qc_insp2',      N'Q5Jdr8UGMqqbxXfPipExCquY10L1DmDtOsfbdQsMWhI=', N'ORGANZA', N'Lucky Akter',    N'lucky@organzza.com',     N'01710000033', N'Employee', 8,  N'Inline Quality Inspector',  '2022-04-18', 9,   20000,  1, GETDATE()),
-- Compliance & welfare
    (34, N'welf_officer',  N'Q5Jdr8UGMqqbxXfPipExCquY10L1DmDtOsfbdQsMWhI=', N'ORGANZA', N'Rehana Parvin',  N'rehana@organzza.com',    N'01710000034', N'Employee', 9,  N'Welfare Officer',           '2020-12-01', 10,  28000,  1, GETDATE()),
    (35, N'fire_marshal',  N'Q5Jdr8UGMqqbxXfPipExCquY10L1DmDtOsfbdQsMWhI=', N'ORGANZA', N'Nirmol Roy',     N'nirmol@organzza.com',    N'01710000035', N'Employee', 9,  N'Fire Safety Officer',       '2021-01-10', 10,  25000,  1, GETDATE()),
-- Industrial engineering
    (36, N'ie_exec1',      N'Q5Jdr8UGMqqbxXfPipExCquY10L1DmDtOsfbdQsMWhI=', N'ORGANZA', N'Saif Uddin',     N'saif@organzza.com',      N'01710000036', N'Employee', 10, N'Industrial Engineer',       '2021-10-05', 11,  45000,  1, GETDATE()),
-- Maintenance
    (37, N'mnt_elec',      N'Q5Jdr8UGMqqbxXfPipExCquY10L1DmDtOsfbdQsMWhI=', N'ORGANZA', N'Sujon Babu',     N'sujon@organzza.com',     N'01710000037', N'Employee', 11, N'Electrician',               '2020-11-20', 12,  22000,  1, GETDATE()),
-- IT
    (38, N'it_exec1',      N'Q5Jdr8UGMqqbxXfPipExCquY10L1DmDtOsfbdQsMWhI=', N'ORGANZA', N'Shakil Ahmed',   N'shakil@organzza.com',    N'01710000038', N'Employee', 12, N'System Administrator',      '2021-12-15', 13,  45000,  1, GETDATE()),
-- Store & inventory
    (39, N'store_keeper',  N'Q5Jdr8UGMqqbxXfPipExCquY10L1DmDtOsfbdQsMWhI=', N'ORGANZA', N'Khokon Sarker',  N'khokon@organzza.com',    N'01710000039', N'Employee', 13, N'Store Keeper',              '2021-03-25', 14,  20000,  1, GETDATE()),
    (40, N'store_asst',    N'Q5Jdr8UGMqqbxXfPipExCquY10L1DmDtOsfbdQsMWhI=', N'ORGANZA', N'Delowar Hossain', N'delowar@organzza.com',   N'01710000040', N'Employee', 13, N'Store Assistant',           '2022-06-15', 39,  15000,  1, GETDATE()),
-- Security
    (41, N'sec_guard1',    N'Q5Jdr8UGMqqbxXfPipExCquY10L1DmDtOsfbdQsMWhI=', N'ORGANZA', N'Mohiuddin Khan', N'mohiuddin@organzza.com', N'01710000041', N'Employee', 14, N'Security Guard',            '2020-09-01', 15,  14000,  1, GETDATE()),
    (42, N'sec_guard2',    N'Q5Jdr8UGMqqbxXfPipExCquY10L1DmDtOsfbdQsMWhI=', N'ORGANZA', N'Babul Mia',      N'babulmia@organzza.com',  N'01710000042', N'Employee', 14, N'Security Guard',            '2021-07-20', 15,  14000,  1, GETDATE());
SET IDENTITY_INSERT dbo.Users OFF;
GO

/* ---------- 4. Shifts (garments factory hours) ---------- */
SET IDENTITY_INSERT dbo.Shifts ON;
INSERT INTO dbo.Shifts (ShiftId, ShiftName, StartTime, EndTime, GraceMinutes, IsActive)
VALUES
    (1, N'General Shift',  CAST('08:00:00' AS TIME), CAST('17:00:00' AS TIME), 15, 1),  -- office & admin
    (2, N'Morning Shift',  CAST('06:00:00' AS TIME), CAST('14:00:00' AS TIME), 20, 1),  -- cutting / sewing / QC
    (3, N'Day Shift',      CAST('09:00:00' AS TIME), CAST('18:00:00' AS TIME), 15, 1),  -- merchandising / IT
    (4, N'Evening Shift',  CAST('14:00:00' AS TIME), CAST('22:00:00' AS TIME), 15, 1),  -- finishing
    (5, N'Night Shift',    CAST('22:00:00' AS TIME), CAST('06:00:00' AS TIME), 30, 1);  -- maintenance / security
SET IDENTITY_INSERT dbo.Shifts OFF;
GO

/* ---------- 5. Employee shift assignments ---------- */
INSERT INTO dbo.EmployeeShifts (EmployeeId, ShiftId, EffectiveFrom, WorkingDays)
SELECT u.EmployeeId,
       sft.ShiftId,
       '2026-01-01' AS EffectiveFrom,
       CASE WHEN sft.ShiftId IN (4, 5) THEN '1,2,3,4,5,6,7' ELSE '1,2,3,4,5' END AS WorkingDays
FROM dbo.Users u
JOIN dbo.Shifts sft ON sft.ShiftId =
    CASE
        WHEN u.DepartmentId IN (1, 2, 3)    THEN 1   -- Exec / HR / Finance -> General
        WHEN u.DepartmentId IN (5, 6, 8)    THEN 2   -- Cutting / Sewing / QC -> Morning
        WHEN u.DepartmentId IN (4, 12)      THEN 3   -- Merch / IT -> Day
        WHEN u.DepartmentId IN (7)          THEN 4   -- Finishing -> Evening
        ELSE 5                                      -- Maintenance / Security -> Night
    END;
GO

/* ---------- 6. Leave types ---------- */
SET IDENTITY_INSERT dbo.LeaveTypes ON;
INSERT INTO dbo.LeaveTypes (LeaveTypeId, TypeName, DaysPerYear, IsPaid, IsActive)
VALUES
    (1, N'Casual Leave',   10, 1, 1),
    (2, N'Sick Leave',      7, 1, 1),
    (3, N'Annual Leave',   15, 1, 1),
    (4, N'Earned Leave',   11, 1, 1),
    (5, N'Maternity Leave', 90, 1, 1),
    (6, N'Unpaid Leave',   30, 0, 1),
    (7, N'Paternity Leave',  5, 1, 1);
SET IDENTITY_INSERT dbo.LeaveTypes OFF;
GO

/* ---------- 7. Sample leave requests + balances (current year) ---------- */
DECLARE @Y INT = YEAR(GETDATE());

DELETE FROM dbo.LeaveRequests;
DELETE FROM dbo.LeaveBalances WHERE CalendarYear = @Y;

INSERT INTO dbo.LeaveBalances (EmployeeId, LeaveTypeId, CalendarYear, TotalDays, UsedDays)
SELECT u.EmployeeId, lt.LeaveTypeId, @Y, lt.DaysPerYear, 0
FROM dbo.Users u
CROSS JOIN dbo.LeaveTypes lt
WHERE u.IsActive = 1;

-- A few realistic requests
INSERT INTO dbo.LeaveRequests (EmployeeId, LeaveTypeId, FromDate, ToDate, TotalDays, Reason, Status, AppliedOn, ApprovedBy, ApprovedOn, Remarks)
VALUES
    (22, 1, DATEADD(DAY, -20, GETDATE()), DATEADD(DAY, -19, GETDATE()), 2, N'Annual family function',                N'Approved', DATEADD(DAY, -25, GETDATE()), 21, DATEADD(DAY, -24, GETDATE()), N'Approved by line supervisor'),
    (29, 2, DATEADD(DAY, -12, GETDATE()), DATEADD(DAY, -11, GETDATE()), 2, N'Sick with physician''s note',          N'Approved', DATEADD(DAY, -13, GETDATE()), 28, DATEADD(DAY, -13, GETDATE()), NULL),
    (19, 3, DATEADD(DAY, -8,  GETDATE()), DATEADD(DAY, -5,  GETDATE()), 4, N'Village home visit (harvest season)',  N'Pending',  DATEADD(DAY, -10 , GETDATE()), NULL, NULL, NULL),
    (35, 4, DATEADD(DAY, -3,  GETDATE()), DATEADD(DAY, -1,  GETDATE()), 3, N'Earned leave accumulation',            N'Approved', DATEADD(DAY, -6, GETDATE()), 10, NULL, NULL),
    (30, 5, DATEADD(DAY, -60, GETDATE()), DATEADD(DAY, -9,  GETDATE()), 52, N'Maternity leave before delivery',      N'Approved', DATEADD(DAY, -70, GETDATE()), 10, DATEADD(DAY, -68, GETDATE()), N'90 days available per policy');

-- Reflect UsedDays from the approved requests (approx: count approved dates overlapping current year)
UPDATE lb
SET UsedDays = UsedDays + r.days
FROM dbo.LeaveBalances lb
JOIN (SELECT EmployeeId, LeaveTypeId, SUM(TotalDays) AS days
      FROM dbo.LeaveRequests WHERE Status = 'Approved' GROUP BY EmployeeId, LeaveTypeId) r
  ON r.EmployeeId = lb.EmployeeId AND r.LeaveTypeId = lb.LeaveTypeId AND lb.CalendarYear = @Y;
GO

/* ---------- 8. Attendance - last 45 days (working days only) ---------- */
DELETE FROM dbo.Attendance;

WITH Days(d) AS (
    SELECT CAST(DATEADD(DAY, -n, CAST(GETDATE() AS DATE)) AS DATE)
    FROM (SELECT TOP 45 n = ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) - 1 FROM sys.objects) t(n)
),
Ctx AS (
    SELECT u.EmployeeId, d.d, es.ShiftId, s.StartTime, s.EndTime,
           ABS(CHECKSUM(u.EmployeeId, CAST(d.d AS DATETIME))) % 100 AS ck
    FROM dbo.Users u
    CROSS JOIN Days d
    LEFT JOIN dbo.EmployeeShifts es ON es.EmployeeId = u.EmployeeId AND d.d >= es.EffectiveFrom
    LEFT JOIN dbo.Shifts s ON s.ShiftId = es.ShiftId
    WHERE u.IsActive = 1
      AND DATEPART(WEEKDAY, d.d) BETWEEN 2 AND 6
)
INSERT INTO dbo.Attendance (EmployeeId, AttendanceDate, CheckInTime, CheckOutTime, Status, WorkingMinutes, Remarks, MarkedBy)
SELECT
    c.EmployeeId,
    c.d,
    CASE -- Absent / OnLeave -> no punches
        WHEN c.ck < 5 THEN NULL
        -- Late  -> 30-64 min past shift start
        WHEN c.ck < 9 THEN DATEADD(MINUTE, DATEDIFF(MINUTE, 0, c.StartTime) + 30 + (c.ck % 35), CAST(c.d AS DATETIME))
        -- Present -> within grace (0-11 min past shift start)
        ELSE DATEADD(MINUTE, DATEDIFF(MINUTE, 0, c.StartTime) + (c.ck % 12), CAST(c.d AS DATETIME))
    END,
    CASE
        WHEN c.ck < 5 THEN NULL
        WHEN c.ck >= 97 THEN DATEADD(MINUTE, DATEDIFF(MINUTE, 0, c.EndTime) + 10, CAST(c.d AS DATETIME)) -- rare overtime
        ELSE DATEADD(MINUTE, DATEDIFF(MINUTE, 0, c.EndTime), CAST(c.d AS DATETIME))
    END,
    CASE WHEN c.ck < 3  THEN 'Absent'
         WHEN c.ck < 5  THEN 'OnLeave'
         WHEN c.ck < 9  THEN 'Late'
         ELSE 'Present' END,
    CASE WHEN c.ck < 5  THEN NULL
         WHEN c.ck < 9  THEN 450
         ELSE 540 END,   -- 9h minus 1h break
    NULL,
    2
FROM Ctx c;
GO

/* ---------- 9. Notices (garments factory flavour) ---------- */
INSERT INTO dbo.Notices (Title, Content, Category, Priority, TargetRole, CreatedBy, PublishFrom, PublishTo)
VALUES
(N'Q4 Production Target & OT Notice',
 N'To meet the Q4 export target, overtime (OT) will run Mon-Sat this month in Sewing and Finishing. Floor in-charges must approve OT via the portal before 16:00.',
 N'General', N'High', NULL, 3, DATEADD(DAY, -25, GETDATE()), DATEADD(DAY, 40, GETDATE())),
(N'Eid-ul-Fitr Bonus Disbursement',
 N'The festival bonus will be credited with the monthly salary on the 25th. Eligible staff are those who completed 180 days of continuous service.',
 N'HR', N'High', NULL, 2, DATEADD(DAY, -20, GETDATE()), NULL),
(N'Buyer Audit - Safety & Compliance',
 N'A major EU buyer audit is scheduled next month. All floors must maintain clear gangways, proper machine guards and PPE compliance. Fire drills will be held this Friday.',
 N'Safety', N'Critical', NULL, 10, DATEADD(DAY, -12, GETDATE()), DATEADD(DAY, 30, GETDATE())),
(N'Monthly Payroll Processing',
 N'Payroll for this month will be finalized on the 25th. Please verify your attendance and mark overtime before finalization.',
 N'Finance', N'Normal', NULL, 4, DATEADD(DAY, -6, GETDATE()), NULL),
(N'Factory Maintenance - Generator & Boiler',
 N'Planned maintenance of the generator and boiler will take place on Saturday. Sewing & Finishing will run on a reduced speed schedule that day.',
 N'IT', N'Normal', N'Manager', 12, DATEADD(DAY, -4, GETDATE()), DATEADD(DAY, 5, GETDATE())),
(N'Canteen Menu & Welfare Update',
 N'The canteen will now serve evening tiffin for night-shift workers. Welfare office hours extended to 20:00. Contact Rehana Parvin (Welfare Officer) for support.',
 N'HR', N'Low', N'Employee', 34, DATEADD(DAY, -2, GETDATE()), NULL),
(N'New Fabric Roll - Store Release',
 N'Store department: new fabric rolls for the Activewear line will be released on Thursday. Update the bin cards before shipment.',
 N'General', N'Normal', NULL, 14, DATEADD(DAY, -1, GETDATE()), DATEADD(DAY, 10, GETDATE()));
GO

/* ---------- 10. Chat rooms + members + sample messages ---------- */
SET IDENTITY_INSERT dbo.ChatRooms ON;
INSERT INTO dbo.ChatRooms (RoomId, RoomName, CreatedBy)
VALUES (1, N'General Discussion', 1), (2, N'HR & Admin', 2), (3, N'Production Floor', 3), (4, N'Compliance & Safety', 10), (5, N'IT Helpdesk', 13);
SET IDENTITY_INSERT dbo.ChatRooms OFF;

INSERT INTO dbo.ChatRoomMembers (RoomId, EmployeeId)
SELECT r.RoomId, u.EmployeeId
FROM dbo.ChatRooms r
CROSS JOIN dbo.Users u
WHERE u.IsActive = 1;

INSERT INTO dbo.ChatMessages (SenderId, ReceiverId, RoomId, Message, SentOn, IsRead)
VALUES
    (1, NULL, 1, N'Welcome everyone to Organzza! Please complete your daily attendance from your dashboard.', DATEADD(DAY, -20, GETDATE()), 1),
    (2, NULL, 2, N'Reminder: Eid bonus eligibility list is published on the notice board.', DATEADD(DAY, -15, GETDATE()), 0),
    (3, NULL, 3, N'Today''s target: 12,000 pcs on line 2 by 17:00. Cutting must feed fabric by 08:30.', DATEADD(DAY, -9, GETDATE()), 0),
    (6, NULL, 3, N'Fabric laying started for the Activewear order.', DATEADD(DAY, -8, GETDATE()), 0),
    (7, NULL, 3, N'Line 1 balanced. Sampling ready for first piece approval.', DATEADD(DAY, -7, GETDATE()), 0),
    (10, NULL, 4, N'Fire drill this Friday 11:00. All monitors report to the assembly point.', DATEADD(DAY, -6, GETDATE()), 0),
    (13, NULL, 5, N'New password policy effective Monday. 8+ characters required.', DATEADD(DAY, -3, GETDATE()), 0),
    (21, NULL, 3, N'Need 2 more helpers on line 2 from tomorrow.', DATEADD(DAY, -2, GETDATE()), 0),
    (5, 17, NULL, N'Please update the trim card for the Polo order by EOD.', DATEADD(DAY, -1, GETDATE()), 0),
    (17, 5, NULL, N'Done. Trim card updated and sent to Store.', DATEADD(HOUR, -12, GETDATE()), 0);
GO

/* ---------- 11. Salary structures (from Users.BasicSalary) ---------- */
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
    CAST(DATEADD(MONTH, -6, CAST(GETDATE() AS DATE)) AS DATE)
FROM dbo.Users
WHERE IsActive = 1;
GO

/* ---------- 12. Payroll runs + payslips (previous month, Paid) ---------- */
DECLARE @M INT = MONTH(DATEADD(MONTH, -1, GETDATE()));
DECLARE @PY INT = YEAR(DATEADD(MONTH, -1, GETDATE()));

DELETE FROM dbo.Payslips;
DELETE FROM dbo.PayrollRuns WHERE PayMonth = @M AND PayYear = @PY;

INSERT INTO dbo.PayrollRuns
    (EmployeeId, PayMonth, PayYear, BasicPay, Allowances, GrossPay, Deductions, NetPay, Status, ProcessedBy, ProcessedOn, PaidOn)
SELECT
    s.EmployeeId,
    @M, @PY,
    s.BasicPay,
    s.HouseAllowance + s.TransportAllowance + s.MedicalAllowance + s.OtherAllowance,
    s.BasicPay + s.HouseAllowance + s.TransportAllowance + s.MedicalAllowance + s.OtherAllowance,
    s.ProvidentFund + ROUND((s.BasicPay + s.HouseAllowance + s.TransportAllowance + s.MedicalAllowance + s.OtherAllowance) * s.TaxPercent / 100.0, 2),
    (s.BasicPay + s.HouseAllowance + s.TransportAllowance + s.MedicalAllowance + s.OtherAllowance)
      - (s.ProvidentFund + ROUND((s.BasicPay + s.HouseAllowance + s.TransportAllowance + s.MedicalAllowance + s.OtherAllowance) * s.TaxPercent / 100.0, 2)),
    'Paid',
    2,
    DATEADD(DAY, -8, GETDATE()),
    DATEADD(DAY, -5, GETDATE())
FROM dbo.EmployeeSalaries s
WHERE s.IsActive = 1;

INSERT INTO dbo.Payslips (PayrollId, Notes)
SELECT PayrollId, N'Auto-generated sample payslip for month ' + CONVERT(NVARCHAR(2), @M) + '/' + CONVERT(NVARCHAR(4), @PY)
FROM dbo.PayrollRuns
WHERE PayMonth = @M AND PayYear = @PY AND Status = 'Paid';
GO

/* ---------- 13. Reset identity counters to avoid collisions with UI inserts ---------- */
DBCC CHECKIDENT('dbo.Departments', RESEED, 14);
DBCC CHECKIDENT('dbo.Users', RESEED, 43);
DBCC CHECKIDENT('dbo.Shifts', RESEED, 5);
DBCC CHECKIDENT('dbo.LeaveTypes', RESEED, 7);
GO

/* ---------- 14. Summary ---------- */
DECLARE @cDept  INT = (SELECT COUNT(*) FROM dbo.Departments);
DECLARE @cUsers INT = (SELECT COUNT(*) FROM dbo.Users);
DECLARE @cShift INT = (SELECT COUNT(*) FROM dbo.Shifts);
DECLARE @cAtt   INT = (SELECT COUNT(*) FROM dbo.Attendance);
DECLARE @cLReq  INT = (SELECT COUNT(*) FROM dbo.LeaveRequests);
DECLARE @cNot   INT = (SELECT COUNT(*) FROM dbo.Notices);
DECLARE @cRoom  INT = (SELECT COUNT(*) FROM dbo.ChatRooms);
DECLARE @cMsg   INT = (SELECT COUNT(*) FROM dbo.ChatMessages);
DECLARE @cSal   INT = (SELECT COUNT(*) FROM dbo.EmployeeSalaries);
DECLARE @cPay   INT = (SELECT COUNT(*) FROM dbo.PayrollRuns);
PRINT 'Garments factory sample data loaded:';
PRINT '  Departments     : ' + CONVERT(NVARCHAR(10), @cDept);
PRINT '  Employees       : ' + CONVERT(NVARCHAR(10), @cUsers);
PRINT '  Shifts          : ' + CONVERT(NVARCHAR(10), @cShift);
PRINT '  Attendance rows : ' + CONVERT(NVARCHAR(10), @cAtt);
PRINT '  Leave requests  : ' + CONVERT(NVARCHAR(10), @cLReq);
PRINT '  Notices         : ' + CONVERT(NVARCHAR(10), @cNot);
PRINT '  Chat rooms      : ' + CONVERT(NVARCHAR(10), @cRoom);
PRINT '  Messages        : ' + CONVERT(NVARCHAR(10), @cMsg);
PRINT '  Salary rows     : ' + CONVERT(NVARCHAR(10), @cSal);
PRINT '  Payroll runs    : ' + CONVERT(NVARCHAR(10), @cPay);
PRINT 'Demo logins: admin/Admin@123, hr/HR@123, manager1..n/Manager@123, employee*/Employee@123';
GO