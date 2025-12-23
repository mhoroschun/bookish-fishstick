# CloudFormation Best Practices

## General Guidelines

### Template Organization

- Use clear, descriptive resource names
- Add meaningful descriptions to templates and parameters
- Group related resources together
- Use consistent naming conventions
- Add comments for complex logic

### Parameters

- Provide sensible defaults where possible
- Use parameter constraints to validate inputs
- Use AWS-specific parameter types (AWS::EC2::VPC::Id, etc.)
- Document each parameter with clear descriptions
- Use AllowedValues for restricted choices

### Security

- Never hardcode credentials in templates
- Use AWS Secrets Manager for sensitive data
- Enable encryption by default
- Follow principle of least privilege for IAM roles
- Block public access unless explicitly required
- Use security groups with minimal required access

## Resource-Specific Best Practices

### EC2 Instances

- Use IAM roles instead of access keys
- Enable detailed monitoring for production
- Use latest AMIs via SSM parameters
- Implement proper tagging strategy
- Use user data for bootstrapping
- Enable termination protection for critical instances

### Auto Scaling Groups

- Deploy across multiple AZs
- Configure appropriate health checks
- Set reasonable cooldown periods
- Use launch templates (not launch configurations)
- Implement proper scaling policies
- Monitor scaling activities

### Load Balancers

- Enable access logs
- Configure health checks properly
- Use HTTPS with valid certificates
- Enable deletion protection
- Consider AWS WAF for security
- Monitor target health

### RDS Databases

- Enable Multi-AZ for production
- Use Secrets Manager for passwords
- Enable automated backups
- Enable deletion protection
- Encrypt data at rest
- Enable CloudWatch Logs
- Use appropriate instance sizing

### S3 Buckets

- Enable versioning for important data
- Block public access by default
- Enable encryption
- Implement lifecycle policies
- Enable access logging
- Use bucket policies to enforce HTTPS

### VPC Networking

- Plan CIDR blocks carefully
- Use multiple AZs
- Separate public and private subnets
- Use NAT Gateways for HA
- Enable VPC Flow Logs
- Use VPC endpoints for AWS services

## Stack Management

### Naming

- Use descriptive stack names
- Include environment in name (dev, staging, prod)
- Use consistent naming patterns
- Consider using prefixes for organization

### Tags

Apply consistent tags to all resources:

```yaml
Tags:
  - Key: Environment
    Value: Production
  - Key: Application
    Value: MyApp
  - Key: CostCenter
    Value: Engineering
  - Key: ManagedBy
    Value: CloudFormation
```

### Outputs

- Export values that other stacks need
- Use descriptive output names
- Include all important resource identifiers
- Document what each output represents

### Stack Updates

- Test changes in non-production first
- Review change sets before applying
- Use stack policies to protect critical resources
- Have rollback plan ready
- Monitor during updates

## Cost Optimization

- Right-size resources based on actual usage
- Use Reserved Instances or Savings Plans
- Implement auto-scaling
- Use lifecycle policies for storage
- Delete unused resources
- Enable cost allocation tags
- Use AWS Cost Explorer

## High Availability

- Deploy across multiple AZs
- Use Auto Scaling for compute
- Enable Multi-AZ for databases
- Use multiple NAT Gateways
- Implement health checks
- Design for failure

## Monitoring and Logging

- Enable CloudWatch Logs
- Set up CloudWatch Alarms
- Use CloudWatch Dashboards
- Enable AWS Config for compliance
- Use CloudTrail for audit logs
- Monitor stack events

## Deployment Strategies

### Blue/Green Deployments

- Create new stack alongside old
- Test new stack thoroughly
- Switch traffic to new stack
- Keep old stack for rollback
- Delete old stack after validation

### Rolling Updates

- Use Auto Scaling rolling updates
- Configure update policies
- Set appropriate pause times
- Monitor during updates
- Have rollback plan

## Testing

- Validate templates before deployment
- Test in non-production environments
- Use AWS CloudFormation Linter (cfn-lint)
- Perform security scanning
- Test disaster recovery procedures

## Documentation

- Document architecture decisions
- Maintain README for each pattern
- Include deployment instructions
- Document dependencies
- Keep examples up to date

## Compliance

- Follow organizational policies
- Implement required security controls
- Use AWS Config rules
- Enable AWS Security Hub
- Regular security audits
- Maintain compliance documentation

## Troubleshooting

### Common Issues

1. **Stack creation fails**
   - Check CloudFormation events
   - Verify IAM permissions
   - Check resource limits
   - Validate parameter values

2. **Resource creation timeout**
   - Increase timeout values
   - Check resource dependencies
   - Verify network connectivity
   - Review security group rules

3. **Update fails**
   - Review change set
   - Check for resource conflicts
   - Verify update is supported
   - Check stack policy

### Debugging Tips

- Use CloudFormation events for details
- Check CloudWatch Logs
- Verify IAM permissions
- Test with minimal template first
- Use AWS CLI for detailed errors

## Additional Resources

- [AWS CloudFormation Documentation](https://docs.aws.amazon.com/cloudformation/)
- [AWS Well-Architected Framework](https://aws.amazon.com/architecture/well-architected/)
- [AWS Security Best Practices](https://aws.amazon.com/security/best-practices/)
- [AWS Cost Optimization](https://aws.amazon.com/pricing/cost-optimization/)
