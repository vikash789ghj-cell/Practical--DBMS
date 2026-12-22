@echo off
for /d %%d in (Unit_*) do for %%f in (%%d\*.sql) do psql -U postgres -d dbms_practical -a -f %%f > %%d\outputs\%%~nf.txt 2>&1
