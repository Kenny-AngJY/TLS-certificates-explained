terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.75.0"
    }
  }

  required_version = "~> 1.17"

  # backend "s3" {
  #   bucket  = "xxx"
  #   key     = "xxx.tfstate"
  #   region  = "ap-southeast-1"
  #   encrypt = true
  #   use_lockfile = true
  # }
}

provider "aws" {
  region = var.region
  default_tags {
    tags = local.default_tags
  }
}
