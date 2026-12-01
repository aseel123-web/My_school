# 📊 Teacher Performance Evaluation System

### A Digital Platform for Teacher Evaluation & School Administration

A production-deployed web application designed to modernize school administration, streamline teacher performance evaluation, and improve educational management workflows.

The system is actively used in a real educational environment, providing administrators and teachers with a centralized platform to manage teaching assignments, monitor performance, review evaluations, and generate reports.

Built with **HTML5, CSS3, JavaScript, Supabase, and PostgreSQL**, the application combines a lightweight frontend with a secure backend architecture and offline support.

---

## 🌐 Live Application

**Status:** Live in Production

The system is deployed and actively used in real school operations.

---

## 📸 Application Overview

The platform provides dedicated interfaces for administrators and teachers, supporting daily educational and administrative workflows.

<!-- Add application screenshots here -->

---

## ✨ Key Features

### 👨‍💼 1. Administrative Dashboard

- Dedicated administrator dashboard.
- Management of morning and evening school shifts.
- Teacher account management.
- Monitoring of teacher performance evaluations.
- Advanced search and filtering.
- Centralized administrative control.

### 👩‍🏫 2. Teacher Management

- Create, update, and manage teacher accounts.
- Individual login credentials.
- Flexible teaching assignments.
- Multiple assignments per teacher.
- Dropdown-based selection of grades, sections, and subjects.
- Support for Arabic and international characters.

### 📋 3. Performance Evaluation

- Structured weekly evaluation workflows.
- Organized teacher performance records.
- Administrative notes and review permissions.
- Protected evaluation operations.
- Separation of teacher and administrator permissions.

### 📈 4. Reports & Data Management

- Filter reports by school shift.
- Filter by grade, section, and subject.
- Export reports to CSV.
- Print-ready evaluation reports.
- Organized access to evaluation records.

### 🔄 5. Offline Functionality

- Local storage of pending changes.
- Offline operation support.
- Synchronization queue for pending updates.
- Automatic synchronization when connectivity is restored.
- Progressive Web App (PWA) capabilities.

### 🔐 6. Security & Access Control

- Supabase-backed authentication.
- Role-based authorization.
- Password hashing using bcrypt.
- Short-lived session tokens.
- Database operations through secured RPC functions.
- Protected administrative operations.
- No service-role credentials exposed in frontend code.

---

## 🛠️ Technology Stack

| Technology | Application |
|---|---|
| HTML5 | Frontend Structure |
| CSS3 | UI Design & Styling |
| JavaScript | Application Logic |
| Supabase | Backend Services |
| PostgreSQL | Relational Database |
| Supabase RPC | Secure Database Operations |
| bcrypt | Password Hashing |
| Service Workers | Offline Support |
| PWA | Installable Web Application |

---

## 🏗️ System Architecture

The application uses a frontend-to-backend architecture with Supabase RPC functions managing protected database operations.

```text
             Users
               |
       Web Application
               |
       HTML / CSS / JS
               |
      Authentication Layer
               |
       Supabase RPC Functions
               |
          PostgreSQL
               |
      Evaluation & Management
               |
        Reports & Analytics
```

---

## 🏫 School Configuration

The system supports different academic and administrative structures.

### School Shifts
- Morning Shift
- Evening Shift

### Academic Configuration

The current configuration supports predefined:

- Grades
- Sections
- Subjects

These values are managed through JavaScript constants in `index.html`:

```javascript
GRADES
SECTIONS
SUBJECTS
```

Teaching assignments can be customized according to the school's academic structure.

---

## ⚙️ Installation & Setup

### Prerequisites

- A Supabase account.
- A Supabase project.
- Visual Studio Code or another code editor.
- A local web server such as Live Server.

### 1. Clone the Repository

```bash
git clone YOUR_REPOSITORY_URL
cd YOUR_PROJECT_FOLDER
```

### 2. Configure Supabase

For a new Supabase project:

1. Create a project at [Supabase](https://supabase.com).
2. Open SQL Editor.
3. Execute the complete `supabase_setup.sql` file.
4. Open Project Settings → API.
5. Copy your Project URL and Publishable/Anon Key.

For an existing project:

- Back up your database first.
- Review the changes.
- Use `supabase_update.sql` for the applicable updates.
- Do not rerun the initial setup script on a live database without reviewing its impact.

### 3. Configure Application Credentials

Open `index.html` and locate:

```javascript
const SB_URL = '', SB_KEY = '';
```

Configure your Supabase credentials:

```javascript
const SB_URL = 'YOUR_SUPABASE_PROJECT_URL';
const SB_KEY = 'YOUR_SUPABASE_PUBLISHABLE_KEY';
```

**Security:** Never place the Supabase `service_role` key in frontend code.

### 4. Run the Application Locally

Open the project using VS Code Live Server.

Do not open `index.html` directly through the file system.

---

## 🚀 Deployment

The application can be hosted on static HTTPS platforms, including:

- [Vercel](https://vercel.com)
- [Netlify](https://www.netlify.com)
- [GitHub Pages](https://pages.github.com)

HTTPS is required for proper PWA and Service Worker functionality.

Each deployment must use the correct Supabase project configuration.

---

## 📁 Project Structure

```text
Teacher-Performance-Evaluation/
│
├── index.html
│
├── supabase_setup.sql
│
├── supabase_update.sql
│
└── README.md
```

Additional assets and documentation may be included depending on the repository version.

---

## 🔒 Production & Maintenance Notes

- The application is connected to a real Supabase backend.
- Existing evaluation records must be preserved during database updates.
- Backups are recommended before applying SQL changes.
- Teacher assignments should not be deleted or reordered without a safe data migration.
- Images are currently stored as Base64 data in the database.
- Supabase Storage may be considered for larger image collections.
- Offline changes are queued locally for later synchronization.

---

## 🌟 Real-World Impact

This project was developed to address practical challenges in school administration and teacher performance monitoring.

By digitizing evaluation workflows, the system helps educational institutions:

- Reduce reliance on manual administrative processes.
- Organize teacher performance records.
- Improve access to evaluation information.
- Simplify reporting and administrative follow-up.
- Support more efficient school management.

**Built for real educational environments and practical administrative needs.**

---

## 📌 Project Information

| Attribute | Details |
|---|---|
| Project Type | Educational Management System |
| Application | Web Application |
| Deployment Status | Live in Production |
| Usage | Active School Operations |
| Backend | Supabase |
| Database | PostgreSQL |
| Architecture | Frontend + Backend RPC |
| Application Version | tp-v6 |

---

## 👩‍💻 Development & Collaboration

This project demonstrates the practical application of web development, database management, backend integration, and software engineering in an educational environment.

For technical discussions, collaboration, or further information, feel free to connect through GitHub.

---

**Empowering Educational Management Through Technology.** 🎓
