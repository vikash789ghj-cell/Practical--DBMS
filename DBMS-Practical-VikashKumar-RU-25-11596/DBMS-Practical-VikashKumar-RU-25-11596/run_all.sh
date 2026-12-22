for f in Unit_*/*.sql; do d=$(dirname "$f"); psql -d dbms_practical -a -f "$f" > "$d/outputs/$(basename "$f" .sql).txt" 2>&1; done
