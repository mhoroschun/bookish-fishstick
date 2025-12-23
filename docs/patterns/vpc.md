# VPC with Subnets Pattern

## Overview

This pattern creates a production-ready VPC with:

- Public and private subnets across 2 availability zones
- Internet Gateway for public subnet internet access
- NAT Gateways in each AZ for private subnet internet access
- Route tables configured for each subnet type
- High availability with multi-AZ design

## Use Cases

- Foundation for any AWS infrastructure
- Isolated network environments
- Multi-tier applications
- Secure application hosting

## Prerequisites

- Understanding of VPC networking concepts
- CIDR block planning

## Parameters

| Parameter | Description | Default |
|-----------|-------------|---------|
| VpcCidr | VPC CIDR block | 10.0.0.0/16 |
| PublicSubnet1Cidr | Public subnet 1 CIDR | 10.0.1.0/24 |
| PublicSubnet2Cidr | Public subnet 2 CIDR | 10.0.2.0/24 |
| PrivateSubnet1Cidr | Private subnet 1 CIDR | 10.0.11.0/24 |
| PrivateSubnet2Cidr | Private subnet 2 CIDR | 10.0.12.0/24 |

## Architecture

```
┌─────────────────────────────────────────────────────────┐
│                    VPC (10.0.0.0/16)                    │
│                                                         │
│  ┌──────────────────────┐  ┌──────────────────────┐   │
│  │   AZ 1               │  │   AZ 2               │   │
│  │                      │  │                      │   │
│  │  ┌────────────────┐  │  │  ┌────────────────┐  │   │
│  │  │ Public Subnet  │  │  │  │ Public Subnet  │  │   │
│  │  │ 10.0.1.0/24    │  │  │  │ 10.0.2.0/24    │  │   │
│  │  │ ┌────────────┐ │  │  │  │ ┌────────────┐ │  │   │
│  │  │ │ NAT GW     │ │  │  │  │ │ NAT GW     │ │  │   │
│  │  │ └────────────┘ │  │  │  │ └────────────┘ │  │   │
│  │  └────────┬───────┘  │  │  └────────┬───────┘  │   │
│  │           │          │  │           │          │   │
│  │  ┌────────▼───────┐  │  │  ┌────────▼───────┐  │   │
│  │  │ Private Subnet │  │  │  │ Private Subnet │  │   │
│  │  │ 10.0.11.0/24   │  │  │  │ 10.0.12.0/24   │  │   │
│  │  └────────────────┘  │  │  └────────────────┘  │   │
│  └──────────────────────┘  └──────────────────────┘   │
│              │                        │                │
│              └────────┬───────────────┘                │
│                       ▼                                │
│              Internet Gateway                          │
└─────────────────────────────────────────────────────────┘
                        │
                        ▼
                    Internet
```

## Infrastructure as Code Templates

=== "CloudFormation"

    ```yaml title="cloudformation/vpc.yaml"
    --8<-- "cloudformation/vpc.yaml"
    ```

=== "Terraform"

    ```hcl title="terraform/vpc.tf"
    --8<-- "terraform/vpc.tf"
    ```

## Deployment

### Using AWS CLI

```bash
aws cloudformation create-stack \
  --stack-name my-vpc \
  --template-body file://cloudformation/vpc.yaml \
  --parameters \
    ParameterKey=VpcCidr,ParameterValue=10.0.0.0/16 \
    ParameterKey=PublicSubnet1Cidr,ParameterValue=10.0.1.0/24 \
    ParameterKey=PublicSubnet2Cidr,ParameterValue=10.0.2.0/24 \
    ParameterKey=PrivateSubnet1Cidr,ParameterValue=10.0.11.0/24 \
    ParameterKey=PrivateSubnet2Cidr,ParameterValue=10.0.12.0/24
```

## Network Design

### Public Subnets

- Have routes to Internet Gateway
- Resources get public IP addresses
- Used for: Load balancers, NAT Gateways, bastion hosts

### Private Subnets

- Have routes to NAT Gateway
- No direct internet access
- Used for: Application servers, databases

### NAT Gateways

- One NAT Gateway per availability zone
- Provides high availability
- Allows private subnet resources to access internet
- Prevents inbound connections from internet

## CIDR Planning

### Default Configuration

- VPC: 10.0.0.0/16 (65,536 IPs)
- Public Subnet 1: 10.0.1.0/24 (256 IPs)
- Public Subnet 2: 10.0.2.0/24 (256 IPs)
- Private Subnet 1: 10.0.11.0/24 (256 IPs)
- Private Subnet 2: 10.0.12.0/24 (256 IPs)

### Custom CIDR Blocks

For larger deployments, consider:

```bash
# Larger VPC with /20 subnets
--parameters \
  ParameterKey=VpcCidr,ParameterValue=10.0.0.0/16 \
  ParameterKey=PublicSubnet1Cidr,ParameterValue=10.0.0.0/20 \
  ParameterKey=PublicSubnet2Cidr,ParameterValue=10.0.16.0/20 \
  ParameterKey=PrivateSubnet1Cidr,ParameterValue=10.0.32.0/20 \
  ParameterKey=PrivateSubnet2Cidr,ParameterValue=10.0.48.0/20
```

## Best Practices

- **Multi-AZ**: Always deploy across multiple availability zones
- **CIDR Planning**: Plan CIDR blocks to allow for future growth
- **Subnet Sizing**: Size subnets based on expected resource count
- **NAT Gateways**: Use one per AZ for high availability
- **VPC Flow Logs**: Enable for network traffic analysis
- **DNS**: Enable DNS hostnames and DNS resolution
- **Tagging**: Use consistent tagging for resource management

## Enabling VPC Flow Logs

```bash
# Create CloudWatch log group
aws logs create-log-group --log-group-name /aws/vpc/flowlogs

# Create IAM role for Flow Logs
# (Role creation commands omitted for brevity)

# Enable Flow Logs
VPC_ID=$(aws cloudformation describe-stacks \
  --stack-name my-vpc \
  --query 'Stacks[0].Outputs[?OutputKey==`VpcId`].OutputValue' \
  --output text)

aws ec2 create-flow-logs \
  --resource-type VPC \
  --resource-ids $VPC_ID \
  --traffic-type ALL \
  --log-destination-type cloud-watch-logs \
  --log-group-name /aws/vpc/flowlogs \
  --deliver-logs-permission-arn arn:aws:iam::ACCOUNT:role/flowlogsRole
```

## Outputs

- **VpcId**: VPC ID for use in other stacks
- **PublicSubnet1Id**: Public subnet 1 ID
- **PublicSubnet2Id**: Public subnet 2 ID
- **PrivateSubnet1Id**: Private subnet 1 ID
- **PrivateSubnet2Id**: Private subnet 2 ID

All outputs are exported for cross-stack references.

## Using Outputs in Other Stacks

Reference VPC resources in other CloudFormation templates:

```yaml
Parameters:
  VpcId:
    Type: String
    Default: !ImportValue my-vpc-VpcId
  
  SubnetIds:
    Type: List<String>
    Default: !Join
      - ','
      - - !ImportValue my-vpc-PrivateSubnet1
        - !ImportValue my-vpc-PrivateSubnet2
```

## Cost Considerations

### NAT Gateway Costs

NAT Gateways are charged per hour and per GB processed:

- ~$0.045 per hour per NAT Gateway
- ~$0.045 per GB processed

For cost optimization:

- Use a single NAT Gateway (reduces availability)
- Use NAT Instances (more management overhead)
- Use VPC endpoints for AWS services (avoids NAT Gateway)

### VPC Endpoints

Add VPC endpoints to avoid NAT Gateway charges for AWS services:

```bash
# S3 Gateway Endpoint (free)
aws ec2 create-vpc-endpoint \
  --vpc-id $VPC_ID \
  --service-name com.amazonaws.region.s3 \
  --route-table-ids rtb-xxxxx

# DynamoDB Gateway Endpoint (free)
aws ec2 create-vpc-endpoint \
  --vpc-id $VPC_ID \
  --service-name com.amazonaws.region.dynamodb \
  --route-table-ids rtb-xxxxx
```

## Monitoring

Monitor these CloudWatch metrics:

- NAT Gateway bytes in/out
- NAT Gateway packets in/out
- NAT Gateway connection count
- VPC Flow Logs for traffic analysis

## Related Patterns

- [EC2 Instance](ec2-instance.md) - Deploy instances in VPC
- [RDS Instance](rds-instance.md) - Database in private subnets
- [EC2 with ALB](ec2-alb.md) - Load balanced application
