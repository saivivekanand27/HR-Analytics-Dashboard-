import sqlite3
import re
import os

def run_local_project():
    print("==================================================================")
    # Correct backslash to forward slash in paths
    schema_path = "c:/sales/hr-analytics/phase1_schema_and_data.sql"
    queries_path = "c:/sales/hr-analytics/phase2_analytical_queries.sql"
    
    if not os.path.exists(schema_path) or not os.path.exists(queries_path):
        print("Error: SQL files not found. Make sure they are in c:/sales/hr-analytics/")
        return

    output_lines = []
    output_lines.append("==================================================================")
    output_lines.append("Initializing in-memory SQLite database for validation...")
    conn = sqlite3.connect(":memory:")
    cursor = conn.cursor()

    # Read and parse schema/insert queries
    with open(schema_path, 'r', encoding='utf-8') as f:
        schema_sql = f.read()

    # Adapt PostgreSQL/MySQL schema/inserts to SQLite
    schema_adapted = schema_sql.replace("DECIMAL(10,2)", "REAL")
    schema_adapted = schema_adapted.replace("BOOLEAN", "INTEGER")
    schema_adapted = schema_adapted.replace("TRUE", "1")
    schema_adapted = schema_adapted.replace("FALSE", "0")
    
    # Execute the adapted schema in SQLite
    try:
        cursor.executescript(schema_adapted)
        conn.commit()
        output_lines.append("Schema created and 50 records loaded successfully into SQLite database!")
    except Exception as e:
        output_lines.append(f"Error loading schema: {e}")
        print(f"Error loading schema: {e}")
        return

    # Read analytical queries
    with open(queries_path, 'r', encoding='utf-8') as f:
        queries_sql = f.read()

    # Parse individual queries
    queries_adapted = queries_sql
    queries_adapted = queries_adapted.replace("EXTRACT(YEAR FROM e.hire_date)", "CAST(strftime('%Y', e.hire_date) AS INTEGER)")
    queries_adapted = queries_adapted.replace("EXTRACT(YEAR FROM a.exit_date)", "CAST(strftime('%Y', a.exit_date) AS INTEGER)")
    queries_adapted = queries_adapted.replace("CURRENT_DATE", "'2026-06-27'")
    queries_adapted = queries_adapted.replace("LIMIT 5", "LIMIT 5")
    
    query_blocks = re.split(r'-- =+[\r\n]+-- QUERY \d+:', queries_adapted)
    
    query_index = 1
    for block in query_blocks[1:]:
        lines = block.split('\n')
        title = lines[0].strip()
        
        query_lines = []
        for line in lines[1:]:
            if line.strip().startswith("-- ==="):
                continue
            if line.strip().startswith("--"):
                continue
            query_lines.append(line)
            
        query_text = "\n".join(query_lines).strip()
        end_idx = query_text.find(";")
        if end_idx != -1:
            query_text = query_text[:end_idx].strip()
            
        if not query_text:
            continue
            
        output_lines.append(f"\nQUERY {query_index}: {title}")
        output_lines.append("-" * 66)
        try:
            cursor.execute(query_text)
            columns = [col[0] for col in cursor.description]
            rows = cursor.fetchall()
            
            col_format = " | ".join([f"{col:<18}" for col in columns])
            output_lines.append(col_format)
            output_lines.append("-" * len(col_format))
            
            for row in rows:
                row_str = []
                for val in row:
                    if val is None:
                        row_str.append(f"{'NULL':<18}")
                    elif isinstance(val, float):
                        row_str.append(f"{val:<18.2f}")
                    else:
                        row_str.append(f"{str(val):<18}")
                output_lines.append(" | ".join(row_str))
        except Exception as e:
            output_lines.append(f"Execution Error: {e}")
            output_lines.append(f"Attempted Query:\n{query_text}")
        
        output_lines.append("=" * 66)
        query_index += 1

    conn.close()

    # Write output to file in UTF-8
    results_path = "c:/sales/hr-analytics/query_results_output.txt"
    with open(results_path, 'w', encoding='utf-8') as f:
        f.write("\n".join(output_lines))
    print(f"Results written to {results_path}")

if __name__ == "__main__":
    run_local_project()
