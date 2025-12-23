# RDS MySQL Instance Pattern

## Overview

This pattern creates a production-ready RDS MySQL instance with:

- Encrypted storage
- Automated backups
- Multi-AZ deployment option
- Secrets Manager for password management
- CloudWatch Logs integration
- Deletion protection

## Use Cases

- Relational database for applications
- Transactional workloads
- Structured data storage
- Legacy application migrations

## Prerequisites

- VPC with private subnets in multiple AZs
- Understanding of database sizing requirements

## Parameters

| Parameter | Description | Default |
|-----------|-------------|---------|
| VpcId | VPC ID | Required |
| SubnetIds | Subnet IDs for DB subnet group | Required |
| DBInstanceClass | Instance class | db.t3.micro |
| DBName | Database name | mydb |
| DBUsername | Admin username | admin |
| MultiAZ | Enable Multi-AZ | true |

## Architecture

```
┌──────────────────────────────────────────┐
│              VPC                         │
│  ┌────────────────┐  ┌────────────────┐ │
│  │   Subnet 1     │  │   Subnet 2     │ │
│  │  ┌──────────┐  │  │  ┌──────────┐  │ │
│  │  │ Primary  │◄─┼──┼─►│ Standby  │  │ │
│  │  │ RDS      │  │  │  │ RDS      │  │ │
│  │  │ Instance │  │  │  │ Instance │  │ │
│  │  └──────────┘  │  │  └──────────┘  │ │
│  └────────────────┘  └────────────────┘ │
│                                          │
│  ┌────────────────────────────────────┐ │
│  │   Secrets Manager                  │ │
│  │   (Database Credentials)           │ │
│  └────────────────────────────────────┘ │
└──────────────────────────────────────────┘
```

## Infrastructure as Code Templates

=== "CloudFormation"

    ```yaml title="cloudformation/rds-instance.yaml"
    --8<-- "cloudformation/rds-instance.yaml"
    ```

=== "Terraform"

    ```hcl title="terraform/rds-instance.tf"
    --8<-- "terraform/rds-instance.tf"
    ```

## Deployment

### Using AWS CLI

```bash
aws cloudformation create-stack \
  --stack-name my-rds-database \
  --template-body file://cloudformation/rds-instance.yaml \
  --parameters \
    ParameterKey=VpcId,ParameterValue=vpc-xxxxx \
    ParameterKey=SubnetIds,ParameterValue="subnet-xxxxx,subnet-yyyyy" \
    ParameterKey=DBInstanceClass,ParameterValue=db.t3.small \
    ParameterKey=DBName,ParameterValue=myappdb \
    ParameterKey=DBUsername,ParameterValue=admin \
    ParameterKey=MultiAZ,ParameterValue=true
```

## Password Management

The template uses AWS Secrets Manager to automatically generate and store the database password:

- 32-character random password
- Automatically rotated (optional)
- Securely stored and encrypted
- No passwords in CloudFormation parameters

### Retrieving the Password

```bash
# Get the secret ARN
SECRET_ARN=$(aws cloudformation describe-stacks \
  --stack-name my-rds-database \
  --query 'Stacks[0].Outputs[?OutputKey==`DBSecretArn`].OutputValue' \
  --output text)

# Retrieve the password
aws secretsmanager get-secret-value \
  --secret-id $SECRET_ARN \
  --query SecretString \
  --output text | jq -r .password
```

## Connecting to the Database

### Get Connection Details

```bash
# Get endpoint
DB_ENDPOINT=$(aws cloudformation describe-stacks \
  --stack-name my-rds-database \
  --query 'Stacks[0].Outputs[?OutputKey==`DBInstanceEndpoint`].OutputValue' \
  --output text)

# Get password from Secrets Manager
DB_PASSWORD=$(aws secretsmanager get-secret-value \
  --secret-id $SECRET_ARN \
  --query SecretString \
  --output text | jq -r .password)

# Connect using MySQL client
mysql -h $DB_ENDPOINT -u admin -p$DB_PASSWORD myappdb
```

### From Application

Use the Secrets Manager SDK to retrieve credentials:

```python
import boto3
import json

# Get secret
client = boto3.client('secretsmanager')
response = client.get_secret_value(SecretId='secret-arn')
secret = json.loads(response['SecretString'])

# Connect to database
import pymysql
connection = pymysql.connect(
    host=secret['host'],
    user=secret['username'],
    password=secret['password'],
    database='myappdb'
)
```

## Multi-AZ Deployment

When Multi-AZ is enabled:

- Synchronous replication to standby instance
- Automatic failover in case of failure
- Failover typically completes in 1-2 minutes
- No data loss during failover
- Higher availability (99.95% SLA)

## Backup and Recovery

### Automated Backups

- Retention period: 7 days
- Backup window: 03:00-04:00 UTC
- Point-in-time recovery available

### Manual Snapshots

```bash
aws rds create-db-snapshot \
  --db-instance-identifier my-rds-database-db \
  --db-snapshot-identifier my-manual-snapshot
```

### Restore from Snapshot

```bash
aws rds restore-db-instance-from-db-snapshot \
  --db-instance-identifier restored-db \
  --db-snapshot-identifier my-manual-snapshot
```

## Monitoring

### CloudWatch Logs

The template enables these log types:

- Error logs
- General logs
- Slow query logs

### Key Metrics

Monitor these CloudWatch metrics:

- CPUUtilization
- DatabaseConnections
- FreeableMemory
- ReadLatency / WriteLatency
- ReadIOPS / WriteIOPS

## Best Practices

- **Multi-AZ**: Always enable for production databases
- **Encryption**: Enabled by default, cannot be disabled after creation
- **Backups**: Automated backups with 7-day retention
- **Maintenance**: Schedule maintenance windows during low-traffic periods
- **Parameter Groups**: Customize database parameters for your workload
- **Security Groups**: Restrict access to application security groups only
- **Monitoring**: Set up CloudWatch alarms for key metrics
- **Secrets Rotation**: Enable automatic password rotation

## Security

### Network Security

The security group allows MySQL traffic (port 3306) only from within the VPC:

```yaml
SecurityGroupIngress:
  - IpProtocol: tcp
    FromPort: 3306
    ToPort: 3306
    CidrIp: 10.0.0.0/8
```

### Deletion Protection

Deletion protection is enabled by default to prevent accidental deletion.

## Outputs

- **DBInstanceEndpoint**: Database endpoint address
- **DBInstancePort**: Database port (3306)
- **DBSecretArn**: ARN of the Secrets Manager secret

## Cost Optimization

- Use Reserved Instances for production databases (up to 69% savings)
- Right-size instance class based on actual usage
- Consider Aurora for better price/performance
- Use storage autoscaling to avoid over-provisioning
- Delete old manual snapshots

## Upgrading

### Minor Version Upgrades

Automatic minor version upgrades are disabled. To upgrade:

```bash
aws rds modify-db-instance \
  --db-instance-identifier my-rds-database-db \
  --engine-version 8.0.36 \
  --apply-immediately
```

### Major Version Upgrades

Test in a non-production environment first, then:

```bash
aws rds modify-db-instance \
  --db-instance-identifier my-rds-database-db \
  --engine-version 8.0 \
  --allow-major-version-upgrade \
  --apply-immediately
```

## Related Patterns

- [VPC with Subnets](vpc.md) - Network foundation
- [EC2 Instance](ec2-instance.md) - Application servers
- [S3 Bucket](s3-bucket.md) - For database backups
