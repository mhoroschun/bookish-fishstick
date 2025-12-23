# S3 Bucket Pattern

## Overview

This pattern creates a secure S3 bucket with:

- Server-side encryption (AES256)
- Versioning enabled
- Public access blocked
- Lifecycle policies for cost optimization
- Bucket policy enforcing secure transport

## Use Cases

- Application data storage
- Static website hosting
- Backup and archive storage
- Data lake storage
- Log aggregation

## Prerequisites

- Appropriate IAM permissions to create S3 buckets
- Understanding of S3 storage classes

## Parameters

| Parameter | Description | Default |
|-----------|-------------|---------|
| BucketName | Bucket name (optional) | Auto-generated |
| EnableVersioning | Enable versioning | true |
| EnableEncryption | Enable encryption | true |

## Architecture

```
┌─────────────────────────────────────┐
│         S3 Bucket                   │
│  ┌───────────────────────────────┐  │
│  │ - Encryption: AES256          │  │
│  │ - Versioning: Enabled         │  │
│  │ - Public Access: Blocked      │  │
│  │ - Lifecycle Rules:            │  │
│  │   • 30 days → Standard-IA     │  │
│  │   • 90 days → Glacier         │  │
│  │   • Old versions deleted      │  │
│  └───────────────────────────────┘  │
└─────────────────────────────────────┘
```

## Infrastructure as Code Templates

=== "CloudFormation"

    ```yaml title="cloudformation/s3-bucket.yaml"
    --8<-- "cloudformation/s3-bucket.yaml"
    ```

=== "Terraform"

    ```hcl title="terraform/s3-bucket.tf"
    --8<-- "terraform/s3-bucket.tf"
    ```

## Deployment

### Using AWS CLI

```bash
aws cloudformation create-stack \
  --stack-name my-s3-bucket \
  --template-body file://cloudformation/s3-bucket.yaml \
  --parameters \
    ParameterKey=BucketName,ParameterValue=my-unique-bucket-name \
    ParameterKey=EnableVersioning,ParameterValue=true \
    ParameterKey=EnableEncryption,ParameterValue=true
```

### Auto-Generated Bucket Name

Leave `BucketName` empty for CloudFormation to generate a unique name:

```bash
aws cloudformation create-stack \
  --stack-name my-s3-bucket \
  --template-body file://cloudformation/s3-bucket.yaml
```

## Lifecycle Policies

The template includes cost-optimization lifecycle rules:

| Age | Action |
|-----|--------|
| 30 days | Transition to Standard-IA |
| 90 days | Transition to Glacier |
| 90 days | Delete old versions |

## Security Features

### Public Access Block

All public access is blocked by default:

- BlockPublicAcls: true
- BlockPublicPolicy: true
- IgnorePublicAcls: true
- RestrictPublicBuckets: true

### Encryption

Server-side encryption with AES256 is enabled by default. All objects are automatically encrypted.

### Secure Transport

The bucket policy denies all requests that don't use HTTPS:

```yaml
Condition:
  Bool:
    'aws:SecureTransport': false
```

## Best Practices

- **Naming**: Use descriptive, unique bucket names
- **Versioning**: Enable for important data to protect against accidental deletion
- **Encryption**: Always enable encryption for sensitive data
- **Lifecycle Policies**: Configure based on your data retention requirements
- **Access Logging**: Enable S3 access logging for audit trails
- **MFA Delete**: Enable for critical buckets
- **Cross-Region Replication**: Consider for disaster recovery

## Accessing the Bucket

### Using AWS CLI

```bash
# Get bucket name from stack outputs
BUCKET_NAME=$(aws cloudformation describe-stacks \
  --stack-name my-s3-bucket \
  --query 'Stacks[0].Outputs[?OutputKey==`BucketName`].OutputValue' \
  --output text)

# Upload a file
aws s3 cp myfile.txt s3://$BUCKET_NAME/

# List objects
aws s3 ls s3://$BUCKET_NAME/

# Download a file
aws s3 cp s3://$BUCKET_NAME/myfile.txt ./
```

## Outputs

- **BucketName**: Name of the created bucket
- **BucketArn**: ARN of the bucket
- **BucketDomainName**: Domain name of the bucket

## Cost Optimization

- Use lifecycle policies to transition data to cheaper storage classes
- Delete incomplete multipart uploads
- Enable S3 Intelligent-Tiering for unpredictable access patterns
- Use S3 Storage Lens to analyze usage

## Monitoring

Set up CloudWatch alarms for:

- Bucket size
- Number of objects
- Request metrics
- Data transfer

## Related Patterns

- [EFS File System](efs.md) - For shared file storage
- [RDS Instance](rds-instance.md) - For structured data
