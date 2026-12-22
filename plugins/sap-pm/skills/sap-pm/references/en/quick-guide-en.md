<!-- Claude-authored draft (community review welcome) -->

# SAP PM Quick Guide (English)

## Environment Intake
1. SAP release (ECC EhP / S/4HANA year)
2. Deployment model (On-Premise / RISE / Cloud PE)
3. Planning Plant
4. Industry (manufacturing, chemical, energy, utilities)

## Key T-codes

### Equipment Master
| T-code | Use |
|--------|------|
| IE01 | Create equipment |
| IE02 | Change equipment |
| IE03 | Display equipment |
| IL01 | Create functional location |
| IL02 | Change functional location |

### Maintenance Notification
| T-code | Use |
|--------|------|
| IW21 | Create notification (breakdown report) |
| IW22 | Change notification |
| IW28 | Notification list |
| IW29 | Display notification list |

### Maintenance Order
| T-code | Use |
|--------|------|
| IW31 | Create order (work order issuance) |
| IW32 | Change order |
| IW38 | Order list |
| IW39 | Display order list |

### Preventive Maintenance
| T-code | Use |
|--------|------|
| IP01 | Create maintenance plan |
| IP10 | Schedule maintenance plan |
| IP30 | Deadline monitoring |
| IA01 | Create equipment task list |

### Settlement / KPI
| T-code | Use |
|--------|------|
| KO88 | Order settlement |
| IK11 | Create measurement document (counter reading) |

## Locale Considerations

### Occupational safety regulation
- Equipment inspection history: retention period depends on local law
- Severe-accident liability: strengthened equipment safety duty
- Reflect statutory inspection cycles in preventive maintenance plans

### Manufacturing equipment management
- MES integration: equipment status → notification through an interface (custom development)
- 3-shift operation: per-shift equipment handover record
- Outsourced maintenance: external operation in the order → PO → goods receipt or service entry (ML81N)

### KPI
- MTBF (mean time between failures): higher is better
- MTTR (mean time to repair): lower is better
- OEE (overall equipment effectiveness): availability × performance × quality

## Related
- `../../SKILL.md` — full content
- `/plugins/sap-mm/skills/sap-mm/SKILL.md` — materials/spare parts
- `/plugins/sap-co/skills/sap-co/SKILL.md` — maintenance cost
