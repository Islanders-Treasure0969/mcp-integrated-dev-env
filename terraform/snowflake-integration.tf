# Snowflake用のAWSリソース

# S3 Bucket for Snowflake data
resource "aws_s3_bucket" "snowflake_data" {
  bucket = "${var.project_name}-snowflake-data-${var.environment}"
}

resource "aws_s3_bucket_versioning" "snowflake_data" {
  bucket = aws_s3_bucket.snowflake_data.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "snowflake_data" {
  bucket = aws_s3_bucket.snowflake_data.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "snowflake_data" {
  bucket = aws_s3_bucket.snowflake_data.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# IAM Role for Snowflake External Access
resource "aws_iam_role" "snowflake_access_role" {
  name = "${var.project_name}-snowflake-access-role-${var.environment}"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::${var.snowflake_aws_account_id}:user/snowflake"
        }
        Action = "sts:AssumeRole"
        Condition = {
          StringEquals = {
            "sts:ExternalId" = var.snowflake_external_id
          }
        }
      }
    ]
  })

  tags = {
    Name = "${var.project_name}-snowflake-access-role-${var.environment}"
  }
}

# IAM Policy for Snowflake S3 Access
resource "aws_iam_policy" "snowflake_s3_policy" {
  name        = "${var.project_name}-snowflake-s3-policy-${var.environment}"
  description = "Policy for Snowflake to access S3 resources"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:PutObject",
          "s3:GetObject",
          "s3:GetObjectVersion",
          "s3:DeleteObject",
          "s3:DeleteObjectVersion"
        ]
        Resource = [
          "${aws_s3_bucket.snowflake_data.arn}/*"
        ]
      },
      {
        Effect = "Allow"
        Action = [
          "s3:ListBucket"
        ]
        Resource = [
          aws_s3_bucket.snowflake_data.arn
        ]
        Condition = {
          StringLike = {
            "s3:prefix" = [
              "*"
            ]
          }
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "snowflake_s3_policy_attachment" {
  role       = aws_iam_role.snowflake_access_role.name
  policy_arn = aws_iam_policy.snowflake_s3_policy.arn
}

# Variables for Snowflake integration
variable "snowflake_aws_account_id" {
  description = "Snowflake AWS Account ID for cross-account access"
  type        = string
  default     = "066084966145" # Snowflakeの標準AWSアカウントID
}

variable "snowflake_external_id" {
  description = "External ID for Snowflake role assumption"
  type        = string
  default     = "your-snowflake-external-id"
}

# Outputs for Snowflake configuration
output "snowflake_data_bucket_name" {
  description = "Name of the S3 bucket for Snowflake data"
  value       = aws_s3_bucket.snowflake_data.id
}

output "snowflake_access_role_arn" {
  description = "ARN of the IAM role for Snowflake access"
  value       = aws_iam_role.snowflake_access_role.arn
}

output "snowflake_data_bucket_arn" {
  description = "ARN of the S3 bucket for Snowflake data"
  value       = aws_s3_bucket.snowflake_data.arn
}