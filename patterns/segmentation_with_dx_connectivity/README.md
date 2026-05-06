# Cloud WAN Segmentation with Direct Connect Connectivity

This pattern deploys an AWS Cloud WAN network with three segments (Prod, Dev, Hybrid) across three AWS Regions, connected to on-premises via Direct Connect Gateway with a Transit Virtual Interface.

## Architecture

```
                        ┌─────────────────────────────────────────────┐
                        │            AWS Cloud WAN                     │
                        │                                             │
                        │  ┌──────────┐ ┌──────────┐ ┌──────────┐   │
                        │  │  Prod    │ │   Dev    │ │  Hybrid  │   │
                        │  │ Segment  │ │ Segment  │ │ Segment  │   │
                        │  └────┬─────┘ └────┬─────┘ └────┬─────┘   │
                        │       │             │             │         │
                        │  Shares routes      │        Shares routes  │
                        │  with Hybrid    Isolated     with Prod      │
                        └───────┼─────────────┼─────────────┼─────────┘
                                │             │             │
                 ┌──────────────┼─────────────┼─────────────┼──────────┐
                 │              │             │             │          │
        ┌────────┴───────┐ ┌───┴────┐  ┌────┴───┐  ┌─────┴──────┐  │
        │  us-east-1     │ │ca-cntl-1│  │eu-west-1│  │ DX Gateway │  │
        │  Prod + Dev    │ │Prod+Dev │  │Prod+Dev │  │            │  │
        │  VPCs          │ │VPCs     │  │VPCs     │  │Transit VIF │  │
        └────────────────┘ └─────────┘  └─────────┘  └─────┬──────┘  │
                                                            │         │
                                                     ┌──────┴───────┐ │
                                                     │  On-Premises │ │
                                                     │  (BGP 65001) │ │
                                                     └──────────────┘ │
```

## Segments & Routing

| Segment | Purpose | Sharing | Isolation |
|---------|---------|---------|-----------|
| **Prod** | Production workloads | Shares with Hybrid | No |
| **Dev** | Development workloads | None | Yes (isolate_attachments) |
| **Hybrid** | On-premises connectivity via DX | Shares with Prod | No |

### Routing Behavior

- **Prod VPCs** can reach on-premises (via Hybrid segment sharing) and other Prod VPCs
- **Dev VPCs** can only reach other Dev VPCs (isolated, no sharing)
- **Hybrid segment** receives DX attachment and shares on-prem routes with Prod
- **On-premises** can reach Prod VPCs (Prod shares with Hybrid) but NOT Dev VPCs

## Prerequisites

- An existing Direct Connect connection (provide the connection ID)
- AWS account with permissions for Cloud WAN, Direct Connect, and VPC resources

## Deployment

```bash
terraform init
terraform plan -var="dx_connection_id=dxcon-xxxxxxxx"
terraform apply -var="dx_connection_id=dxcon-xxxxxxxx"
```

## Variables

| Name | Description | Default |
|------|-------------|---------|
| `identifier` | Project identifier | `cloudwan-segmentation-dx` |
| `aws_regions` | Edge locations | us-east-1, ca-central-1, eu-west-1 |
| `dx_connection_id` | Existing DX connection ID | (required) |
| `dx_gateway_asn` | DX Gateway ASN | 64512 |
| `customer_bgp_asn` | Customer BGP ASN | 65001 |
| `dx_vlan` | VLAN for Transit VIF | 100 |

## Outputs

| Name | Description |
|------|-------------|
| `cloud_wan` | Global Network and Core Network IDs |
| `dx_gateway` | DX Gateway ID and ASN |
| `vpcs` | VPC IDs per region |
