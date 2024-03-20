-- Smart Index Maintenance (Reorganize 10-30%, Rebuild >30% Online) + DBCC CHECKDB
SET NOCOUNT ON;
DECLARE @SchemaName sysname, @TableName sysname, @IndexName sysname, @Frag float, @SQL nvarchar(max);

DECLARE idx_cur CURSOR LOCAL FAST_FORWARD FOR
SELECT s.name, t.name, i.name, ips.avg_fragmentation_in_percent
FROM sys.dm_db_index_physical_stats(DB_ID(), NULL, NULL, NULL, 'LIMITED') ips
JOIN sys.indexes i ON ips.object_id = i.object_id AND ips.index_id = i.index_id
JOIN sys.tables t ON i.object_id = t.object_id
JOIN sys.schemas s ON t.schema_id = s.schema_id
WHERE ips.avg_fragmentation_in_percent >= 10.0
  AND ips.page_count >= 1000
  AND i.name IS NOT NULL;

OPEN idx_cur;
FETCH NEXT FROM idx_cur INTO @SchemaName, @TableName, @IndexName, @Frag;

WHILE @@FETCH_STATUS = 0
BEGIN
    IF @Frag >= 30.0
        SET @SQL = N'ALTER INDEX ' + QUOTENAME(@IndexName) + N' ON ' + QUOTENAME(@SchemaName) + N'.' + QUOTENAME(@TableName) + N' REBUILD WITH (ONLINE = ON, MAXDOP = 4);';
    ELSE
        SET @SQL = N'ALTER INDEX ' + QUOTENAME(@IndexName) + N' ON ' + QUOTENAME(@SchemaName) + N'.' + QUOTENAME(@TableName) + N' REORGANIZE;';

    PRINT @SQL;
    EXEC sp_executesql @SQL;
    FETCH NEXT FROM idx_cur INTO @SchemaName, @TableName, @IndexName, @Frag;
END
CLOSE idx_cur;
DEALLOCATE idx_cur;

DBCC CHECKDB WITH NO_INFOMSGS, ALL_ERRORMSGS;
GO
