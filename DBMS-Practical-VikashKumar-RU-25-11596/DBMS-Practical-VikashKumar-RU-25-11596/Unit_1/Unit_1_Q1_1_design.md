# Q1.1 Design (Vikash Kumar, RU-25-11596)

| User | Responsibility | Data needed |
|---|---|---|
| Administrator | Manage schema, accounts, backups | All data |
| Faculty | Teach and grade | Class lists, grades |
| Student | Enrol, view results | Own profile, courses, grades |
| Examination cell | Publish results | Enrolments, grades |

```mermaid
flowchart TB
  A[External: student, faculty, exam views] --> B[Conceptual: Department, Student, Course, Enrollment]
  B --> C[Internal: tables on disk, indexes, pages]
```

**Logical data independence:** adding `student.phone` changes the conceptual schema, but `faculty_view` still works.

**Physical data independence:** adding an index on `student.name` changes storage, but no query has to be rewritten.
