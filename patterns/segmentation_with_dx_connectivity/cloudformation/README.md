# AWS Cloud WAN Segmentation with DX Connectivity (AWS CloudFormation)

## Prerequisites

- **AWS Account**: With appropriate IAM permissions
- **AWS CLI**: Installed and configured with credentials
- **Direct Connect**: An existing DX connection ID
- **Permissions required**:
  - CloudFormation
  - Network Manager
  - Direct Connect
  - EC2: VPC, subnets
- **Make**: Installed

## Deployment

```bash
# Navigate to the CloudFormation directory
cd patterns/segmentation_with_dx_connectivity/cloudformation

# Deploy everything (Core Network + DX Gateway + Workloads in 3 regions)
make deploy DX_CONNECTION_ID=dxcon-xxxxxxxx

# Or deploy step-by-step:
make deploy-cloudwan DX_CONNECTION_ID=dxcon-xxxxxxxx  # Deploy Core Network + DX first
make deploy-workloads                                  # Then deploy VPCs in all regions
```

## Cleanup

```bash
# Delete everything
make undeploy

# Or delete step-by-step:
make undeploy-workloads  # Delete workloads first
make undeploy-cloudwan   # Then delete Core Network + DX Gateway
```

## Architecture

- **Core Network**: 3 segments (Prod, Dev, Hybrid) across 3 edge locations
- **DX Gateway**: Connected to Core Network with Transit VIF for on-premises connectivity
- **Prod VPCs**: One per region, attached to Prod segment — can reach on-prem via Hybrid sharing
- **Dev VPCs**: One per region, attached to Dev segment — isolated, no on-prem access

## Next Steps

1. Verify segment associations in the Network Manager console
2. Confirm DX Gateway association with Core Network
3. Test Prod VPC → on-premises connectivity via Hybrid segment
4. Verify Dev VPCs cannot reach on-premises (isolation working)
