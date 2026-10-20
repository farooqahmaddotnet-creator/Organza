# Organzza — Enterprise Manpower Management System

**Organzza** is a complete web application that frees senior executives from day-to-day drudgery of manpower management. It covers five integrated modules:

| # | Module | Key screens |
|---|--------|-------------|
| 1 | **Attendance & Scheduling** | Mark Attendance, Attendance Report, Shift Schedule |
| 2 | **Leave Management** | Apply for Leave, Leave Balance, Leave Approval |
| 3 | **Notices & Announcements** | Notice Board, Create Notice |
| 4 | **Organzza Chat** | Internal chat (1-to-1 + rooms) with jQuery polling |
| 5 | **Payroll Management** | Salary Structure, Process Payroll, Payslip |

## Tools & Technologies

- **ASP.NET Web Forms** (.NET Framework 4.8) — UI and server logic
- **LINQ to SQL** — primary data access (`Organza/App_Code/OrganzaDB.dbml` + `OrganzaDB.designer.cs`)
- **ADO.NET** — dashboard payroll snapshot & the chat AJAX endpoint (`Chat/ChatApi.ashx`)
- **SQL Server** — relational schema in `Database/OrganzaDB.sql`
- **jQuery 3.7** — client behaviour, chat polling, validation helpers

## Solution layout

```
Organza.sln
├── Database/
│   ├── OrganzaDB.sql          # Schema (create database + tables)
│   └── SeedData.sql           # Departments, users, shifts, notices, salary…
└── Organza/                   # ASP.NET Web Application
    ├── Web.config             # Connection string + forms authentication
    ├── App_Code/
    │   ├── Common.cs          # Hashing, session/role helpers, ADO.NET utilities
    │   ├── OrganzaDB.dbml     # LINQ to SQL designer definition
    │   └── OrganzaDB.designer.cs
    ├── Site.Master            # Shell (sidebar, top bar, roles)
    ├── Login.aspx / Default.aspx
    ├── Attendance/            # Module 1
    ├── Leave/                 # Module 2
    ├── Notices/               # Module 3
    ├── Chat/                  # Module 4 (+ ChatApi.ashx)
    ├── Payroll/               # Module 5
    ├── css/site.css
    └── scripts/               # jquery-3.7.1.min.js + organza.js
```

## Getting started

### 1. Create the database

Open **SQL Server Management Studio** (or use `sqlcmd`) and run, in order:

```powershell
sqlcmd -S .\SQLEXPRESS -E -i Database\OrganzaDB.sql
sqlcmd -S .\SQLEXPRESS -E -i Database\SeedData.sql
```

Change `.\SQLEXPRESS` to your server instance. The scripts create **OrganzaDB**, all tables, FKs and sample data.

### 2. Point the app at your server

Edit `Organza/Web.config`:

```xml
<add name="OrganzaDB"
     connectionString="Data Source=.\SQLEXPRESS;Initial Catalog=OrganzaDB;Integrated Security=True;MultipleActiveResultSets=True"
     providerName="System.Data.SqlClient" />
```

### 3. Open & run

1. Open `Organza.sln` in **Visual Studio 2022** (ASP.NET and web development workload installed).
2. Set `Organza` as the startup project.
3. Press **F5**. IIS Express starts the site; the browser opens the login page.

> **Note:** This project targets classic **.NET Framework 4.8 Web Forms**. It must be built with Visual Studio / MSBuild on Windows (the `dotnet` CLI alone cannot host Web Forms). The LINQ to SQL `.dbml` custom tool regenerates `OrganzaDB.designer.cs` when you open the `.dbml` in Visual Studio — that is expected and safe.

### 4. Demo logins

| Role | User name | Password |
|------|-----------|----------|
| Admin | `admin` | `Admin@123` |
| HR | `hr` | `HR@123` |
| Manager (Finance) | `manager1` | `Manager@123` |
| Manager (Operations) | `manager2` | `Manager@123` |
| Employee | `employee1` | `Employee@123` |

Passwords are **SHA-256 hashed with a per-user salt** (`ORGANZA` in the seed). Never store plain-text passwords.

## Module notes

### Attendance & Scheduling
- Employees check in / check out for the current day; status auto-computed as **Present** or **Late** (shift start 09:00 + grace minutes).
- HR / Admin / Managers can mark the whole team as Present / Absent and filter by department.
- Shift CRUD + employee shift assignment with effective dates and working days (1=Mon … 7=Sun).
- Reports filter by employee and date range; summary counters are computed with LINQ.

### Leave Management
- Employees apply for leave with live balance check, overlap detection and reason validation.
- Managers approve/reject pending requests for their team; HR/Admin see everyone.
- Approving a request updates **LeaveBalances** and flags attendance rows as `OnLeave`.
- Balance screen shows entitlement / used / remaining with a utilisation bar.

### Notices & Announcements
- HR/Admin publish notices with category, priority, optional target role and publish window.
- Unread notices are highlighted; readers can mark notices read or mark all read.
- Employees see only notices that are active and targeted at them.

### Organzza Chat
- UI: jQuery-driven contact list (People / Rooms tabs), message bubbles, Enter-to-send.
- Transport: **`ChatApi.ashx`** — an `IHttpHandler` using **ADO.NET only** (`SqlCommand`, `SqlDataReader`) for `fetch` / `send` / `unread`.
- Polling every 4 seconds; direct messages auto-marked as read when fetched.
- Authentication: session first, Forms authentication ticket as fallback.

### Payroll Management
- **Salary Structure** (HR/Admin): basic pay, house/transport/medical/other allowance, provident fund, tax %. New effective dates create a new version row (history preserved).
- **Process Payroll**: computes gross/deductions/net for a month from active structures; Finalize → Mark paid (issues payslips).
- **Payslip**: print-friendly sheet (`window.print()`); employees see only their own slips, HR/Admin can browse anyone via `?payrollId=`.

## Security highlights

- ASP.NET **Forms Authentication** + role checks on every page (`Common.EnsureAuthenticated` / `EnsureRole`).
- Sidebar links for HR-only screens are hidden per role at master-page level.
- Passwords hashed with SHA-256 + salt; login uses parameterized LINQ queries.
- SQL used in ADO.NET paths is always parameterized (`SqlParameter`) — no string concatenation of user input.

## Troubleshooting

| Problem | Fix |
|---------|-----|
| "Login page works, everything else 401/redirects" | Run both SQL scripts; verify connection string. |
| Chat shows "Not authenticated" | Ensure you are signed in; check `OrganzaDB` connectivity from `ChatApi.ashx`. |
| jQuery 404 | Confirm `Organza/scripts/jquery-3.7.1.min.js` exists (downloaded with the project). |
| IIS Express port conflict | Right-click `Organza` project → Properties → Web → change the port. |
