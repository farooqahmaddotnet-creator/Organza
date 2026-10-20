USE OrganzaDB;
GO
/* Part 3 - Attendance generator (last 45 days, Mon-Fri, garment shifts). */
DELETE FROM dbo.Attendance;
GO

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
    CASE
        WHEN c.ck < 5 THEN NULL
        WHEN c.ck < 9 THEN DATEADD(MINUTE, DATEDIFF(MINUTE, 0, c.StartTime) + 30 + (c.ck % 35), CAST(c.d AS DATETIME))
        ELSE DATEADD(MINUTE, DATEDIFF(MINUTE, 0, c.StartTime) + (c.ck % 12), CAST(c.d AS DATETIME))
    END,
    CASE
        WHEN c.ck < 5 THEN NULL
        WHEN c.ck >= 97 THEN DATEADD(MINUTE, DATEDIFF(MINUTE, 0, c.EndTime) + 10, CAST(c.d AS DATETIME))
        ELSE DATEADD(MINUTE, DATEDIFF(MINUTE, 0, c.EndTime), CAST(c.d AS DATETIME))
    END,
    CASE WHEN c.ck < 3  THEN 'Absent'
         WHEN c.ck < 5  THEN 'OnLeave'
         WHEN c.ck < 9  THEN 'Late'
         ELSE 'Present' END,
    CASE WHEN c.ck < 5  THEN NULL
         WHEN c.ck < 9  THEN 450
         ELSE 540 END,
    NULL,
    2
FROM Ctx c;
GO