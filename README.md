# SQL Server 2022 Always On Availability Groups & Azure SQL MI Migration

Production Microsoft data-platform high availability and cloud migration toolkit: **SQL Server 2022 Always On Availability Groups** (2 Synchronous HA replicas + 1 Asynchronous DR replica + Read-Only Routing + Azure Cloud Witness), **T-SQL Integrity/Index/Wait-Stats Diagnostics**, **Azure SQL Managed Instance (SQL MI)** VNet-injected Bicep template, and **Migration Readiness Assessment** automation.

## Architecture Overview

![SQL Server Always On & Azure SQL MI Architecture](docs/images/architecture.png)

## Deployment Workflow

![SQL Server Always On Deployment Flow](docs/images/deployment-flow.png)

## Repository Contents

| Path | Description |
|---|---|
| `tsql/01-create-alwayson-ag-and-routing.sql` | Creates Database Mirroring endpoints, 3-node Availability Group (Sync HA + Async DR), AG Listener, and Read-Only Routing lists. |
| `tsql/02-ag-health-and-wait-stats-diagnostics.sql` | Real-time T-SQL monitoring for AG synchronization lag (`redo_queue_size`, `log_send_queue_size`), top Wait Stats, and blocking chains. |
| `tsql/03-index-and-integrity-maintenance.sql` | Production `DBCC CHECKDB` integrity check and smart fragmentation-based index reorganize/rebuild procedure. |
| `bicep/azure-sql-managed-instance.bicep` | Deploys VNet-injected Azure SQL Managed Instance (General Purpose / Business Critical) with dedicated subnet, NSG, UDR, and Entra-only admin support. |
| `scripts/Assess-SqlMigrationReadiness.ps1` | Audits on-premises SQL Server instances for deprecated features, cross-database ownership chaining, CLR assemblies, and Azure SQL MI sizing. |
| `runbooks/alwayson-failover-and-mi-cutover-sop.md` | Planned failover checklist, forced DR failover (`FORCE_FAILOVER_ALLOW_DATA_LOSS`) recovery, and Managed Instance Link cutover steps. |


## Operational Notes from Production

- Verify every application connection string includes `MultiSubnetFailover=True` before testing cross-subnet AG failover; otherwise legacy drivers wait sequentially for unreachable listener IPs and time out.

## Real-World Enterprise Context (Saudi Arabia & Egypt)

Mission-critical ERP & financial database tier running SQL Server 2022 Always On Availability Groups (2 Synchronous nodes in Riyadh HQ + 1 Asynchronous DR node in Jeddah/Azure UAE North) with Read-Only Routing for BI reporting.

## Prerequisites & Target Environment

| Requirement | Specification |
|---|---|
| **Database** | SQL Server 2022 Enterprise on WSFC + Azure SQL Managed Instance target |
| **Permissions** | sysadmin on SQL instances + Domain Admin for WSFC/AG Listener CNO creation |
| **Tooling** | SSMS, SqlServer PowerShell module (`dbatools`), Azure CLI (`az`) |
| **Ports** | TCP 1433 (SQL), TCP 5022 (AG Mirroring Endpoint), TCP 59999 (Azure LB Probe) |

## Quick-Start Implementation Steps

1. **Clone & Review Parameters:**
   ```bash
   git clone https://github.com/Eng-WaleedHassan/sql-server-alwayson-ag-azure-sql-mi.git
   cd sql-server-alwayson-ag-azure-sql-mi
   ```
2. **Validate & Deploy Azure Infrastructure (Bicep):**
   ```bash
   az deployment group what-if --resource-group rg-prod-mena-01 --template-file bicep/azure-sql-managed-instance.bicep
   az deployment group create  --resource-group rg-prod-mena-01 --template-file bicep/azure-sql-managed-instance.bicep
   ```
3. **Run PowerShell Automation & Compliance Audits:**
   ```powershell
   .\scripts\Assess-SqlMigrationReadiness.ps1
   ```

## Post-Deployment Verification Commands

```bash
SELECT ag.name, ar.replica_server_name, ars.role_desc, ars.synchronization_health_desc FROM sys.dm_hadr_availability_replica_states ars JOIN sys.availability_replicas ar ON ars.replica_id = ar.replica_id JOIN sys.availability_groups ag ON ag.group_id = ar.group_id;
Test-NetConnection -ComputerName <AG-Listener-FQDN> -Port 1433
az sql mi show --name <mi-name> --resource-group <rg> --query state
```

## KSA & Egypt Multi-Site Topology & IP Plan

![sql-server-alwayson-ag-azure-sql-mi Topology](docs/images/topology-and-matrix.png)

## Enterprise IP Addressing & VLAN Allocation Plan (KSA & Egypt)

| Site / Segment | Subnet / CIDR | VLAN | Purpose & Security Zone |
|---|---|---|---|
| **Riyadh HQ — Core Servers & AD** | `10.10.10.0/24` | VLAN 10 | Domain Controllers, AD CS PKI, DNS/DHCP, Management |
| **Riyadh HQ — ERP & App Tier** | `10.10.20.0/24` | VLAN 20 | SQL Always On, VMware vCenter, ERP/SharePoint/RDS |
| **Riyadh HQ — Backup & Storage** | `10.10.30.0/24` | VLAN 30 | Veeam v12 Hardened Linux Immutable Repo, iSCSI/vSAN |
| **Cairo Operations / DR Site** | `10.20.10.0/24` | VLAN 10 | Cairo Local DC, Branch File Sync, Secondary Firewall |
| **Regional Branches (Jeddah/Dammam/Alex)** | `10.30.0.0/16` | VLAN 40 | Branch Users, POS/Kiosk, Branch Switching & Wi-Fi |
| **Azure UAE North Hub & Spokes** | `10.100.0.0/16` | Cloud VNet | GatewaySubnet, Azure Firewall, Private Endpoints, AVD |
| **Isolated OT / Medical IoT / Quarantine** | `10.90.0.0/24` | VLAN 90/999 | Zero-Trust Isolated Zone (No Direct Internet Egress) |


## Notion Workspace Integration

Import the bundled `notion/` folder (`notion/Notion-Project-Hub.md` + `notion/implementation-tasks.csv`) directly into **Notion** (*Settings → Import → Markdown & CSV*) for an interactive project hub and task board.

## Author, Services & Direct Contact

**Waleed Abdel Wanis Hassan Hassanin** — *Senior IT Infrastructure & Systems Engineer | Founder of ServaSpace*  
12+ years of hands-on enterprise experience across **Saudi Arabia (Riyadh — Council of Cooperative Societies, 2015–2024; Al Sabiqat Technical Consultant, 2024–Present)** and **Egypt (Cairo — Independent Senior Consultant & Founder of ServaSpace)**.

- **Personal CV & Portfolio Website:** [https://waleedhassan.servaspace.com](https://waleedhassan.servaspace.com) *(Official ATS Executive CV & PDF)*
- **Enterprise IT & Cloud Services:** [https://servaspace.com](https://servaspace.com)
- **WhatsApp (Primary):** [+20 103 7777 823](https://wa.me/201037777823)
- **WhatsApp (Secondary):** [+20 155 44 82 882](https://wa.me/201554482882)
- **LinkedIn:** [https://www.linkedin.com/in/Eng-WaleedHassan](https://www.linkedin.com/in/Eng-WaleedHassan)
- **GitHub:** [https://github.com/Eng-WaleedHassan](https://github.com/Eng-WaleedHassan)
- **Email:** [eng.waleedhassan12@gmail.com](mailto:eng.waleedhassan12@gmail.com)
- **Certifications:** Fortinet NSE 4 FortiOS (2026) | Microsoft SC-300, AZ-104, MD-102 (2026) | Cisco CCNP Enterprise | MCSE (Cloud, Productivity, SharePoint, Server) | MCSA | Veeam & VMware Enterprise Specialist
