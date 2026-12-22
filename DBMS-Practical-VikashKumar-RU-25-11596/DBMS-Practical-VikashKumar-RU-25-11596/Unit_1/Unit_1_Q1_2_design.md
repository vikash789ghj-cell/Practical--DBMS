# Q1.2 Why a DBMS instead of files
- **Redundancy:** patient details are stored once and referenced by ID.
- **Consistency:** keys and CHECK constraints reject bad data.
- **Concurrent access:** transactions and locks stop conflicting updates; a doctor cannot be booked twice at one time.
- **Recovery:** the write-ahead log and backups restore data after a failure.

**Schema** is the structure (tables, types, constraints). **Instance** is the set of rows at a given moment.
