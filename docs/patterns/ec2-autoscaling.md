# EC2 Auto Scaling Group Pattern

## Overview

This pattern creates an Auto Scaling Group with:

- Launch template with latest Amazon Linux 2
- CPU-based scaling policies
- CloudWatch alarms for automatic scaling
- IAM instance profile with SSM access
- Security group configuration

## Use Cases

- Web applications requiring elasticity
- Workloads with variable traffic patterns
- Applications requiring automatic recovery
- Horizontally scalable services

## Prerequisites

- Existing VPC with multiple subnets (preferably in different AZs)
- Understanding of your application's scaling requirements

## Parameters

| Parameter | Description | Default |
|-----------|-------------|---------|
| InstanceType | EC2 instance type | t3.micro |
| VpcId | VPC ID | Required |
| SubnetIds | List of subnet IDs | Required |
| MinSize | Minimum instances | 1 |
| MaxSize | Maximum instances | 4 |
| DesiredCapacity | Desired instances | 2 |

## Architecture

```
┌──────────────────────────────────────────────┐
│                    VPC                       │
│  ┌────────────────┐    ┌────────────────┐   │
│  │   Subnet 1     │    │   Subnet 2     │   │
│  │  ┌──────────┐  │    │  ┌──────────┐  │   │
│  │  │ Instance │  │    │  │ Instance │  │   │
│  │  └──────────┘  │    │  └──────────┘  │   │
│  └────────────────┘    └────────────────┘   │
│           ▲                     ▲            │
│           └─────────┬───────────┘            │
│              Auto Scaling Group              │
│         (CloudWatch Alarms trigger)          │
└──────────────────────────────────────────────┘
```

## Infrastructure as Code Templates

=== "CloudFormation"

    ```yaml title="cloudformation/ec2-autoscaling.yaml"
    --8<-- "cloudformation/ec2-autoscaling.yaml"
    ```

=== "Terraform"

    ```hcl title="terraform/ec2-autoscaling.tf"
    --8<-- "terraform/ec2-autoscaling.tf"
    ```

## Deployment

### Using AWS CLI

```bash
aws cloudformation create-stack \
  --stack-name my-autoscaling-group \
  --template-body file://cloudformation/ec2-autoscaling.yaml \
  --parameters \
    ParameterKey=VpcId,ParameterValue=vpc-xxxxx \
    ParameterKey=SubnetIds,ParameterValue="subnet-xxxxx,subnet-yyyyy" \
    ParameterKey=MinSize,ParameterValue=2 \
    ParameterKey=MaxSize,ParameterValue=6 \
    ParameterKey=DesiredCapacity,ParameterValue=2 \
  --capabilities CAPABILITY_IAM
```

## Scaling Behavior

### Scale Up
- Triggers when CPU > 70% for 10 minutes
- Adds 1 instance
- 60 second cooldown period

### Scale Down
- Triggers when CPU < 30% for 10 minutes
- Removes 1 instance
- 60 second cooldown period

## Best Practices

- **Multi-AZ**: Deploy across multiple availability zones for high availability
- **Health Checks**: Configure appropriate health check grace periods
- **Scaling Policies**: Tune thresholds based on your application's behavior
- **Launch Template**: Use versioned launch templates for controlled updates
- **Monitoring**: Set up CloudWatch dashboards to monitor scaling activities

## Customization

### Adjust Scaling Thresholds

Modify the CloudWatch alarms in the template:

```yaml
CPUAlarmHigh:
  Properties:
    Threshold: 70  # Change this value
    EvaluationPeriods: 2  # Number of periods
```

### Change Scaling Increment

Modify the scaling policies:

```yaml
ScaleUpPolicy:
  Properties:
    ScalingAdjustment: 1  # Add more instances
```

## Outputs

- **AutoScalingGroupName**: Name of the Auto Scaling group
- **LaunchTemplateId**: ID of the launch template

## Cost Optimization

- Use spot instances for non-critical workloads
- Implement scheduled scaling for predictable patterns
- Right-size instance types based on actual usage

## Related Patterns

- [EC2 with Load Balancer](ec2-alb.md) - Add load balancing
- [EC2 Instance](ec2-instance.md) - Single instance pattern
