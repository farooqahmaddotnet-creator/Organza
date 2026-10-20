USE OrganzaDB;
GO
/* Part 2 - Shifts + EmployeeShifts + LeaveTypes + LeaveBalances + LeaveRequests */
SET IDENTITY_INSERT dbo.Shifts ON;
INSERT INTO dbo.Shifts (ShiftId, ShiftName, StartTime, EndTime, GraceMinutes, IsActive)
VALUES
    (1, N'General Shift',  CAST('08:00:00' AS TIME), CAST('17:00:00' AS TIME), 15, 1),
    (2, N'Morning Shift',  CAST('06:00:00' AS TIME), CAST('14:00:00' AS TIME), 20, 1),
    (3, N'Day Shift',      CAST('09:00:00' AS TIME), CAST('18:00:00' AS TIME), 15, 1),
    (4, N'Evening Shift',  CAST('14:00:00' AS TIME), CAST('22:00:00' AS TIME), 15, 1),
    (5, N'Night Shift',    CAST('22:00:00' AS TIME), CAST('06:00:00' AS TIME), 30, 1);
SET IDENTITY_INSERT dbo.Shifts OFF;
GO

DELETE FROM dbo.EmployeeShifts;
INSERT INTO dbo.EmployeeShifts (EmployeeId, ShiftId, EffectiveFrom, WorkingDays)
SELECT u.EmployeeId,
        CASE
            WHEN u.DepartmentId IN (1, 2, 3)  THEN 1
            WHEN u.DepartmentId IN (5, 6, 8)  THEN 2
            WHEN u.DepartmentId IN (4, 12)    THEN 3
            WHEN u.DepartmentId IN (7)        THEN 4
            ELSE 5
        END AS ShiftId,
       '2026-01-01' AS EffectiveFrom,
       CASE WHEN u.DepartmentId IN (7, 11, 14) THEN '1,2,3,4,5,6,7' ELSE '1,2,3,4,5' END AS WorkingDays
FROM dbo.Users u
WHERE u.IsActive = 1;
GO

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

DECLARE @Y INT = YEAR(GETDATE());
DELETE FROM dbo.LeaveRequests;
DELETE FROM dbo.LeaveBalances WHERE CalendarYear = @Y;

INSERT INTO dbo.LeaveBalances (EmployeeId, LeaveTypeId, CalendarYear, TotalDays, UsedDays)
SELECT u.EmployeeId, lt.LeaveTypeId, @Y, lt.DaysPerYear, 0
FROM dbo.Users u
CROSS JOIN dbo.LeaveTypes lt
WHERE u.IsActive = 1;

INSERT INTO dbo.LeaveRequests (EmployeeId, LeaveTypeId, FromDate, ToDate, TotalDays, Reason, Status, AppliedOn, ApprovedBy, ApprovedOn, Remarks)
VALUES
    (22, 1, DATEADD(DAY, -20, GETDATE()), DATEADD(DAY, -19, GETDATE()), 2, N'Annual family function',                N'Approved', DATEADD(DAY, -25, GETDATE()), 21, DATEADD(DAY, -24, GETDATE()), N'Approved by line supervisor'),
    (29, 2, DATEADD(DAY, -12, GETDATE()), DATEADD(DAY, -11, GETDATE()), 2, N'Sick with physician''s note',          N'Approved', DATEADD(DAY, -13, GETDATE()), 28, DATEADD(DAY, -13, GETDATE()), NULL),
    (19, 3, DATEADD(DAY, -8,  GETDATE()), DATEADD(DAY, -5,  GETDATE()), 4, N'Village home visit (harvest season)',  N'Pending',  DATEADD(DAY, -10 , GETDATE()), NULL, NULL, NULL),
    (35, 4, DATEADD(DAY, -3,  GETDATE()), DATEADD(DAY, -1,  GETDATE()), 3, N'Earned leave accumulation',            N'Approved', DATEADD(DAY, -6, GETDATE()), 10, NULL, NULL),
    (30, 5, DATEADD(DAY, -60, GETDATE()), DATEADD(DAY, -9,  GETDATE()), 52, N'Maternity leave before delivery',      N'Approved', DATEADD(DAY, -70, GETDATE()), 10, DATEADD(DAY, -68, GETDATE()), N'90 days available per policy');

UPDATE lb
SET UsedDays = UsedDays + r.days
FROM dbo.LeaveBalances lb
JOIN (SELECT EmployeeId, LeaveTypeId, SUM(TotalDays) AS days
      FROM dbo.LeaveRequests WHERE Status = 'Approved' GROUP BY EmployeeId, LeaveTypeId) r
  ON r.EmployeeId = lb.EmployeeId AND r.LeaveTypeId = lb.LeaveTypeId AND lb.CalendarYear = @Y;
GO