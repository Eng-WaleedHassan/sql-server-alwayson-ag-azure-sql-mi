# SQL Server Always On Failover & Azure SQL MI Cutover SOP

## Planned Zero-Data-Loss Failover
1. Run `tsql/02-ag-health-and-wait-stats-diagnostics.sql` and verify `SyncState = SYNCHRONIZED` and `RedoQueue_KB = 0`.
2. Connect to target synchronous secondary (`SQL-NODE02`) and run:
   ```sql
   ALTER AVAILABILITY GROUP [AG_CORP_ERP_PROD] FAILOVER;
   ```
3. Confirm application connection strings include `MultiSubnetFailover=True` and `ApplicationIntent=ReadOnly` for reporting workloads.

## Azure SQL Managed Instance Link Cutover
1. Establish Distributed Availability Group (Managed Instance Link) between on-premises `AG_CORP_ERP_PROD` and `sqlmi-corp-erp-prod-01`.
2. Quiesce application writes, verify final LSN sync, execute planned failover to Azure SQL MI, and repoint private DNS aliases.
