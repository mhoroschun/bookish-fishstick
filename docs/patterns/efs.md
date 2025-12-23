# EFS File System Pattern

## Overview

This pattern creates an Amazon EFS file system with:

- Encryption at rest
- Mount targets in multiple availability zones
- Lifecycle management to transition to Infrequent Access
- Security group for NFS access
- Configurable performance modes

## Use Cases

- Shared storage for EC2 instances
- Container persistent storage
- Content management systems
- Development environments
- Big data analytics

## Prerequisites

- VPC with multiple subnets in different AZs
- EC2 instances or containers that need shared storage

## Parameters

| Parameter | Description | Default |
|-----------|-------------|---------|
| VpcId | VPC ID | Required |
| SubnetIds | Subnet IDs for mount targets | Required |
| PerformanceMode | Performance mode | generalPurpose |
| ThroughputMode | Throughput mode | bursting |

## Architecture

```
┌──────────────────────────────────────────┐
│              VPC                         │
│  ┌────────────────┐  ┌────────────────┐ │
│  │   Subnet 1     │  │   Subnet 2     │ │
│  │  ┌──────────┐  │  │  ┌──────────┐  │ │
│  │  │  Mount   │  │  │  │  Mount   │  │ │
│  │  │  Target  │  │  │  │  Target  │  │ │
│  │  └────┬─────┘  │  │  └────┬─────┘  │ │
│  └───────┼────────┘  └───────┼────────┘ │
│          └──────────┬─────────┘          │
│                     ▼                    │
│            ┌─────────────────┐           │
│            │   EFS File      │           │
│            │   System        │           │
│            │   (Encrypted)   │           │
│            └─────────────────┘           │
└──────────────────────────────────────────┘
```

## Infrastructure as Code Templates

=== "CloudFormation"

    ```yaml title="cloudformation/efs.yaml"
    --8<-- "cloudformation/efs.yaml"
    ```

=== "Terraform"

    ```hcl title="terraform/efs.tf"
    --8<-- "terraform/efs.tf"
    ```

## Deployment

### Using AWS CLI

```bash
aws cloudformation create-stack \
  --stack-name my-efs \
  --template-body file://cloudformation/efs.yaml \
  --parameters \
    ParameterKey=VpcId,ParameterValue=vpc-xxxxx \
    ParameterKey=SubnetIds,ParameterValue="subnet-xxxxx,subnet-yyyyy" \
    ParameterKey=PerformanceMode,ParameterValue=generalPurpose \
    ParameterKey=ThroughputMode,ParameterValue=bursting
```

## Performance Modes

### General Purpose (Default)
- Lowest latency
- Suitable for most workloads
- Up to 7,000 file operations per second

### Max I/O
- Higher latency
- Virtually unlimited throughput and IOPS
- For highly parallelized workloads

## Throughput Modes

### Bursting (Default)
- Throughput scales with file system size
- Suitable for spiky workloads
- Includes burst credits

### Provisioned
- Fixed throughput independent of size
- For applications with high throughput requirements
- Additional cost

## Mounting the File System

### On Amazon Linux 2

```bash
# Install EFS utilities
sudo yum install -y amazon-efs-utils

# Get the file system ID
FILE_SYSTEM_ID=$(aws cloudformation describe-stacks \
  --stack-name my-efs \
  --query 'Stacks[0].Outputs[?OutputKey==`FileSystemId`].OutputValue' \
  --output text)

# Create mount point
sudo mkdir -p /mnt/efs

# Mount using EFS helper
sudo mount -t efs $FILE_SYSTEM_ID:/ /mnt/efs

# Add to /etc/fstab for automatic mounting
echo "$FILE_SYSTEM_ID:/ /mnt/efs efs defaults,_netdev 0 0" | sudo tee -a /etc/fstab
```

### Using NFS Client

```bash
# Get mount target DNS
MOUNT_TARGET_DNS="$FILE_SYSTEM_ID.efs.$AWS_REGION.amazonaws.com"

# Mount using NFS
sudo mount -t nfs4 -o nfsvers=4.1,rsize=1048576,wsize=1048576,hard,timeo=600,retrans=2 \
  $MOUNT_TARGET_DNS:/ /mnt/efs
```

## Lifecycle Management

The template configures automatic lifecycle management:

- Files not accessed for 30 days → Infrequent Access (IA) storage class
- Files accessed in IA → Automatically moved back to Standard storage

This can reduce storage costs by up to 92%.

## Best Practices

- **Multi-AZ**: Deploy mount targets in multiple AZs for high availability
- **Security Groups**: Restrict NFS access to specific security groups
- **Encryption**: Always enable encryption for sensitive data
- **Backup**: Use AWS Backup for automated backups
- **Monitoring**: Monitor file system metrics in CloudWatch
- **Access Points**: Use EFS Access Points for application-specific access

## Security

### Network Security

The security group allows NFS traffic (port 2049) only from within the VPC:

```yaml
SecurityGroupIngress:
  - IpProtocol: tcp
    FromPort: 2049
    ToPort: 2049
    CidrIp: 10.0.0.0/8
```

### Encryption

- Encryption at rest is enabled by default
- Encryption in transit can be enabled using the EFS mount helper with TLS

## Outputs

- **FileSystemId**: EFS file system ID
- **FileSystemArn**: ARN of the file system
- **MountTargetSecurityGroupId**: Security group for mount targets

## Monitoring

Key metrics to monitor:

- BurstCreditBalance
- ClientConnections
- DataReadIOBytes
- DataWriteIOBytes
- PercentIOLimit
- StorageBytes

## Cost Optimization

- Enable lifecycle management to move infrequently accessed files to IA storage
- Use Infrequent Access storage class (saves up to 92%)
- Monitor and right-size throughput mode
- Delete unused file systems

## Related Patterns

- [S3 Bucket](s3-bucket.md) - For object storage
- [EC2 Instance](ec2-instance.md) - To mount EFS
- [EC2 Auto Scaling](ec2-autoscaling.md) - Shared storage for ASG
