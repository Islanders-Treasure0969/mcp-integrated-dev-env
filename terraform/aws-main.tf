# AWS Provider設定
terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.20"
    }
  }
}

provider "aws" {
  region = var.aws_region
  
  default_tags {
    tags = {
      Environment = var.environment
      Project     = var.project_name
      ManagedBy   = "terraform"
      Owner       = var.owner
    }
  }
}

# Variables
variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "dev"
}

variable "project_name" {
  description = "Project name"
  type        = string
  default     = "mcp-integration"
}

variable "owner" {
  description = "Owner of the resources"
  type        = string
  default     = "data-team"
}

# S3 Bucket for dbt artifacts and logs
resource "aws_s3_bucket" "dbt_artifacts" {
  bucket = "${var.project_name}-dbt-artifacts-${var.environment}"
}

resource "aws_s3_bucket_versioning" "dbt_artifacts" {
  bucket = aws_s3_bucket.dbt_artifacts.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "dbt_artifacts" {
  bucket = aws_s3_bucket.dbt_artifacts.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "dbt_artifacts" {
  bucket = aws_s3_bucket.dbt_artifacts.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# IAM Role for dbt Cloud
resource "aws_iam_role" "dbt_cloud_role" {
  name = "${var.project_name}-dbt-cloud-role-${var.environment}"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"
        }
        Condition = {
          StringEquals = {
            "sts:ExternalId" = "dbt-cloud-${var.environment}"
          }
        }
      }
    ]
  })

  tags = {
    Name = "${var.project_name}-dbt-cloud-role-${var.environment}"
  }
}

# IAM Policy for dbt Cloud
resource "aws_iam_policy" "dbt_cloud_policy" {
  name        = "${var.project_name}-dbt-cloud-policy-${var.environment}"
  description = "Policy for dbt Cloud to access AWS resources"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:DeleteObject",
          "s3:ListBucket"
        ]
        Resource = [
          aws_s3_bucket.dbt_artifacts.arn,
          "${aws_s3_bucket.dbt_artifacts.arn}/*"
        ]
      },
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "arn:aws:logs:${var.aws_region}:${data.aws_caller_identity.current.account_id}:*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "dbt_cloud_policy_attachment" {
  role       = aws_iam_role.dbt_cloud_role.name
  policy_arn = aws_iam_policy.dbt_cloud_policy.arn
}

# Data sources
data "aws_caller_identity" "current" {}

# Outputs
output "dbt_artifacts_bucket_name" {
  description = "Name of the S3 bucket for dbt artifacts"
  value       = aws_s3_bucket.dbt_artifacts.id
}

output "dbt_cloud_role_arn" {
  description = "ARN of the IAM role for dbt Cloud"
  value       = aws_iam_role.dbt_cloud_role.arn
}

output "aws_account_id" {
  description = "AWS Account ID"
  value       = data.aws_caller_identity.current.account_id
}