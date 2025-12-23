# EC2 Instance Pattern

## Overview

This pattern deploys a single EC2 instance with security best practices including:

- Security group with restricted SSH access
- IAM instance profile with SSM and CloudWatch permissions
- Latest Amazon Linux 2 AMI using SSM Parameter
- CloudFormation signal for creation validation
- IMDSv2 enforcement

## Use Cases

- Single application servers
- Development/test environments
- Bastion hosts
- Simple workloads that don't require high availability

## Prerequisites

- Existing VPC and subnet
- EC2 KeyPair for SSH access
- Appropriate IAM permissions to create EC2 and IAM resources

## Parameters

| Parameter | Description | Default |
|-----------|-------------|---------|
| InstanceType | EC2 instance type | t3.micro |
| KeyName | EC2 KeyPair name | Required |
| VpcId | VPC ID | Required |
| SubnetId | Subnet ID | Required |
| LatestAmiId | Amazon Linux 2 AMI | Latest from SSM |

## Architecture

```
┌─────────────────────────────────────┐
│              VPC                    │
│  ┌───────────────────────────────┐  │
│  │         Subnet                │  │
│  │  ┌─────────────────────────┐  │  │
│  │  │   EC2 Instance          │  │  │
│  │  │   - Security Group      │  │  │
│  │  │   - IAM Instance Profile│  │  │
│  │  │   - CloudWatch Agent    │  │  │
│  │  └─────────────────────────┘  │  │
│  └───────────────────────────────┘  │
└─────────────────────────────────────┘
```

## Infrastructure as Code Templates

=== "CloudFormation"

    ```yaml title="cloudformation/ec2-instance.yaml"
    --8<-- "cloudformation/ec2-instance.yaml"
    ```

=== "Terraform"

    ```hcl title="terraform/ec2-instance.tf"
    --8<-- "terraform/ec2-instance.tf"
    ```

## Deployment

### Using AWS Console

1. Navigate to CloudFormation in AWS Console
2. Click "Create stack" → "With new resources"
3. Upload the template file
4. Fill in the required parameters
5. Review and create

### Using AWS CLI

```bash
aws cloudformation create-stack \
  --stack-name my-ec2-instance \
  --template-body file://cloudformation/ec2-instance.yaml \
  --parameters \
    ParameterKey=KeyName,ParameterValue=my-keypair \
    ParameterKey=VpcId,ParameterValue=vpc-xxxxx \
    ParameterKey=SubnetId,ParameterValue=subnet-xxxxx \
  --capabilities CAPABILITY_IAM
```

## Best Practices

- **Security Groups**: Restrict SSH access to specific IP ranges or use AWS Systems Manager Session Manager instead
- **IAM Roles**: Use IAM roles instead of access keys for AWS API access
- **Monitoring**: Enable CloudWatch detailed monitoring for production workloads
- **Backups**: Create AMIs or snapshots regularly
- **Updates**: Keep the OS and applications updated

## Outputs

- **InstanceId**: The EC2 instance ID
- **PrivateIp**: Private IP address of the instance
- **SecurityGroupId**: Security group ID for reference

## Cost Considerations

- t3.micro instances are eligible for AWS Free Tier
- Consider using Savings Plans or Reserved Instances for production
- Stop instances when not in use to save costs

## Related Patterns

- [EC2 with Auto Scaling](ec2-autoscaling.md) - For scalable workloads
- [EC2 with Load Balancer](ec2-alb.md) - For high availability
