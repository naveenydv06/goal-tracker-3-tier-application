terraform {
  required_version = ">= 1.13"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0" # Latest major version (6.28.0 as of Jan 2026)
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.7" # Latest stable version (3.7.2)
    }
  }

  #S3 backend for remote state
  backend "s3" {
    bucket       = "goal-tracker-terraform-state-410247952638-us-east-1"
    key          = "goal-tracker/dev/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
   }
}

provider "aws" {
  region = var.region

  default_tags {
    tags = var.tags
  }
}
