# chain_audit

Campaign chain audit: load every Q1 and Q2 map headlessly and report, per
map, which exits load, which movers and triggers stay disabled, and which
targeted entities have no activation here. Drives and guards campaign flow.

QP_AUDIT_GAMES=q1,q2 (default) and QP_AUDIT_MAPS=e1m7,jail1 narrow the run.

## AuditRow

One map's findings.

## audit_map

Every recipient a use would reach should have an activation here.
Movers' and teleporters' targets are paths and destinations, not uses.
