-- Load errors (empty is good)
SELECT * FROM sys_load_error_detail ORDER BY start_time DESC LIMIT 10;

-- Slowest queries
SELECT query_id, elapsed_time, query_text
FROM sys_query_history
ORDER BY elapsed_time DESC
LIMIT 5;
