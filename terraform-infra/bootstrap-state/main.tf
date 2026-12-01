terraform {
  required_version = ">= 1.11.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

#  backend "s3" {
#    bucket       = "goal-tracker-terraform-state-410247952638-us-east-1"
#    key          = "goal-tracker/dev/terraform.tfstate"
#    region       = "us-east-1"
#    encrypt      = true
#    use_lockfile = true
#  }

resource "aws_s3_bucket" "terraform_state" {
  bucket = "goal-tracker-terraform-state-410247952638-us-east-1"

  tags = {
    Name        = "goal-tracker-terraform-state"
    Environment = "shared"
    Project     = "goal-tracker"
  }
}

resource "aws_s3_bucket_versioning" "terraform_state" {
  bucket = aws_s3_bucket.terraform_state.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "terraform_state" {
  bucket = aws_s3_bucket.terraform_state.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "terraform_state" {
  bucket = aws_s3_bucket.terraform_state.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}