# EC2 with Application Load Balancer Pattern

## Overview

This pattern deploys a complete load-balanced application infrastructure:

- Application Load Balancer in public subnets
- Auto Scaling Group in private subnets
- Target group with health checks
- Security groups for ALB and instances
- Optional HTTPS listener with ACM certificate

## Use Cases

- Production web applications
- High-availability services
- Applications requiring SSL/TLS termination
- Microservices requiring path-based routing

## Prerequisites

- VPC with public and private subnets in multiple AZs
- (Optional) ACM certificate for HTTPS

## Parameters

| Parameter | Description | Default |
|-----------|-------------|---------|
| VpcId | VPC ID | Required |
| PublicSubnetIds | Public subnets for ALB | Required |
| PrivateSubnetIds | Private subnets for instances | Required |
| InstanceType | EC2 instance type | t3.micro |
| CertificateArn | ACM certificate ARN | Optional |

## Architecture

```
                    Internet
                       │
                       ▼
        ┌──────────────────────────┐
        │  Application Load        │
        │  Balancer (Public)       │
        └──────────────────────────┘
                       │
        ┌──────────────┴──────────────┐
        ▼                             ▼
┌───────────────┐            ┌───────────────┐
│ Private       │            │ Private       │
│ Subnet 1      │            │ Subnet 2      │
│ ┌───────────┐ │            │ ┌───────────┐ │
│ │ Instance  │ │            │ │ Instance  │ │
│ └───────────┘ │            │ └───────────┘ │
└───────────────┘            └───────────────┘
```

## Infrastructure as Code Templates

=== "CloudFormation"

    ```yaml title="cloudformation/ec2-alb.yaml"
    --8<-- "cloudformation/ec2-alb.yaml"
    ```

=== "Terraform"

    ```hcl title="terraform/ec2-alb.tf"
    --8<-- "terraform/ec2-alb.tf"
    ```

## Deployment

### Using AWS CLI

```bash
aws cloudformation create-stack \
  --stack-name my-web-app \
  --template-body file://cloudformation/ec2-alb.yaml \
  --parameters \
    ParameterKey=VpcId,ParameterValue=vpc-xxxxx \
    ParameterKey=PublicSubnetIds,ParameterValue="subnet-pub1,subnet-pub2" \
    ParameterKey=PrivateSubnetIds,ParameterValue="subnet-priv1,subnet-priv2" \
    ParameterKey=CertificateArn,ParameterValue=arn:aws:acm:region:account:certificate/xxxxx \
  --capabilities CAPABILITY_IAM
```

## Health Checks

The target group performs health checks:

- **Path**: `/`
- **Interval**: 30 seconds
- **Timeout**: 5 seconds
- **Healthy threshold**: 2 consecutive successes
- **Unhealthy threshold**: 3 consecutive failures

## Best Practices

- **SSL/TLS**: Always use HTTPS in production with valid certificates
- **Security Groups**: Follow principle of least privilege
- **Health Checks**: Configure health check paths that verify application functionality
- **Access Logs**: Enable ALB access logs for troubleshooting
- **WAF**: Consider adding AWS WAF for additional security
- **Cross-Zone Load Balancing**: Enabled by default for even distribution

## Monitoring

Key metrics to monitor:

- Target response time
- Healthy/unhealthy host count
- Request count
- HTTP 4xx/5xx errors
- Target connection errors

## SSL/TLS Configuration

To enable HTTPS:

1. Request or import a certificate in ACM
2. Provide the certificate ARN in the `CertificateArn` parameter
3. The template will automatically create an HTTPS listener on port 443

## Outputs

- **LoadBalancerDNS**: DNS name to access your application
- **LoadBalancerArn**: ARN of the load balancer
- **TargetGroupArn**: ARN of the target group

## Testing

After deployment, test your application:

```bash
# Get the ALB DNS name
ALB_DNS=$(aws cloudformation describe-stacks \
  --stack-name my-web-app \
  --query 'Stacks[0].Outputs[?OutputKey==`LoadBalancerDNS`].OutputValue' \
  --output text)

# Test HTTP endpoint
curl http://$ALB_DNS

# Test HTTPS endpoint (if configured)
curl https://$ALB_DNS
```

## Cost Considerations

- ALB charges per hour and per LCU (Load Balancer Capacity Unit)
- Consider using Network Load Balancer for TCP traffic
- Review CloudWatch metrics to optimize instance count

## Related Patterns

- [EC2 Auto Scaling](ec2-autoscaling.md) - Auto Scaling without ALB
- [VPC with Subnets](vpc.md) - Network foundation
