USE OrganzaDB;
GO
/* Part 4 - Notices, Chat, EmployeeSalaries, PayrollRuns + Payslips, reseeds, summary */

DELETE FROM dbo.Payslips;
DELETE FROM dbo.PayrollRuns;
DELETE FROM dbo.EmployeeSalaries;
DELETE FROM dbo.ChatMessages;
DELETE FROM dbo.ChatRoomMembers;
DELETE FROM dbo.ChatRooms;
DELETE FROM dbo.NoticeReads;
DELETE FROM dbo.Notices;
GO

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

SET IDENTITY_INSERT dbo.ChatRooms ON;
INSERT INTO dbo.ChatRooms (RoomId, RoomName, CreatedBy)
VALUES (1, N'General Discussion', 1), (2, N'HR & Admin', 2), (3, N'Production Floor', 3), (4, N'Compliance & Safety', 10), (5, N'IT Helpdesk', 13);
SET IDENTITY_INSERT dbo.ChatRooms OFF;
GO

INSERT INTO dbo.ChatRoomMembers (RoomId, EmployeeId)
SELECT r.RoomId, u.EmployeeId
FROM dbo.ChatRooms r
CROSS JOIN dbo.Users u
WHERE u.IsActive = 1;
GO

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

DECLARE @M INT = MONTH(DATEADD(MONTH, -1, GETDATE()));
DECLARE @PY INT = YEAR(DATEADD(MONTH, -1, GETDATE()));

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

DBCC CHECKIDENT('dbo.ChatRooms', RESEED, 5);
GO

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
PRINT 'Garments factory sample data (parts) loaded.';
PRINT '  Departments : ' + CONVERT(NVARCHAR(4), @cDept);
PRINT '  Employees   : ' + CONVERT(NVARCHAR(4), @cUsers);
PRINT '  Shifts      : ' + CONVERT(NVARCHAR(4), @cShift);
PRINT '  Attendance  : ' + CONVERT(NVARCHAR(5), @cAtt);
PRINT '  Leave reqs  : ' + CONVERT(NVARCHAR(4), @cLReq);
PRINT '  Notices     : ' + CONVERT(NVARCHAR(4), @cNot);
PRINT '  Chat rooms  : ' + CONVERT(NVARCHAR(4), @cRoom);
PRINT '  Messages    : ' + CONVERT(NVARCHAR(4), @cMsg);
PRINT '  Salary rows : ' + CONVERT(NVARCHAR(4), @cSal);
PRINT '  Payroll runs: ' + CONVERT(NVARCHAR(4), @cPay);
PRINT 'Demo logins: admin/Admin@123, hr/HR@123, manager1..n/Manager@123, employee*/Employee@123';
GO