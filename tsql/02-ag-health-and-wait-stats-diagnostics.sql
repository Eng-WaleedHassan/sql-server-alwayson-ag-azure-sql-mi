-- 1. Always On Availability Group Replication Lag & Queue Health
SELECT
    ag.name AS AGName,
    ar.replica_server_name AS Replica,
    rs.role_desc AS Role,
    DB_NAME(drs.database_id) AS DatabaseName,
    drs.synchronization_state_desc AS SyncState,
    drs.synchronization_health_desc AS SyncHealth,
    drs.log_send_queue_size AS LogSendQueue_KB,
    drs.redo_queue_size AS RedoQueue_KB,
    drs.last_commit_time
FROM sys.dm_hadr_database_replica_states drs
JOIN sys.availability_replicas ar ON drs.replica_id = ar.replica_id
JOIN sys.availability_groups ag ON drs.group_id = ag.group_id
JOIN sys.dm_hadr_availability_replica_states rs ON drs.replica_id = rs.replica_id
ORDER BY ag.name, ar.replica_server_name, DatabaseName;
GO

-- 2. Top 10 Non-Benign SQL Server Wait Statistics
WITH Waits AS (
    SELECT wait_type, wait_time_ms / 1000.0 AS WaitS, waiting_tasks_count,
           100.0 * wait_time_ms / SUM(wait_time_ms) OVER() AS Pct
    FROM sys.dm_os_wait_stats
    WHERE wait_type NOT IN (
        'CLR_SEMAPHORE','LAZYWRITER_SLEEP','RESOURCE_QUEUE','SLEEP_TASK','SQLTRACE_BUFFER_FLUSH',
        'WAITFOR','LOGMGR_QUEUE','CHECKPOINT_QUEUE','HADR_FILESTREAM_IOMGR_IOCOMPLETION',
        'BROKER_TO_FLUSH','BROKER_TASK_STOP','DIRTY_PAGE_POLL','XE_DISPATCHER_WAIT'
    )
    AND waiting_tasks_count > 0
)
SELECT TOP 10 wait_type, CAST(WaitS AS DECIMAL(16,2)) AS WaitSec, waiting_tasks_count, CAST(Pct AS DECIMAL(5,2)) AS Pct
FROM Waits
ORDER BY WaitS DESC;
GO
