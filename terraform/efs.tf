# EFS File System with Mount Targets
# Converted from CloudFormation template

terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

variable "vpc_id" {
  description = "VPC ID"
  type        = string
}

variable "subnet_ids" {
  description = "Subnet IDs for mount targets"
  type        = list(string)
}

variable "performance_mode" {
  description = "Performance mode"
  type        = string
  default     = "generalPurpose"
  validation {
    condition     = contains(["generalPurpose", "maxIO"], var.performance_mode)
    error_message = "Performance mode must be generalPurpose or maxIO."
  }
}

variable "throughput_mode" {
  description = "Throughput mode"
  type        = string
  default     = "bursting"
  validation {
    condition     = contains(["bursting", "provisioned"], var.throughput_mode)
    error_message = "Throughput mode must be bursting or provisioned."
  }
}

# EFS File System
resource "aws_efs_file_system" "main" {
  encrypted        = true
  performance_mode = var.performance_mode
  throughput_mode  = var.throughput_mode

  lifecycle_policy {
    transition_to_ia = "AFTER_30_DAYS"
  }

  lifecycle_policy {
    transition_to_primary_storage_class = "AFTER_1_ACCESS"
  }

  tags = {
    Name = "efs-file-system"
  }
}

# Security Group for Mount Targets
resource "aws_security_group" "mount_target" {
  name_prefix = "efs-mount-target-sg-"
  description = "Security group for EFS mount targets"
  vpc_id      = var.vpc_id

  ingress {
    description = "NFS from VPC"
    from_port   = 2049
    to_port     = 2049
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/8"]
  }

  tags = {
    Name = "efs-mount-target-sg"
  }
}

# Mount Targets
resource "aws_efs_mount_target" "main" {
  count           = length(var.subnet_ids)
  file_system_id  = aws_efs_file_system.main.id
  subnet_id       = var.subnet_ids[count.index]
  security_groups = [aws_security_group.mount_target.id]
}

# Outputs
output "file_system_id" {
  description = "EFS File System ID"
  value       = aws_efs_file_system.main.id
}

output "file_system_arn" {
  description = "EFS File System ARN"
  value       = aws_efs_file_system.main.arn
}

output "mount_target_security_group_id" {
  description = "Security Group ID for mount targets"
  value       = aws_security_group.mount_target.id
}
