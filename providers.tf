locals {
  default_tags = {
    Project     = var.project
    Environment = var.environment
    ManagedBy   = "Terraform"
    Phase       = "1-static-site"
  }
}

# Provider utama — region penyimpanan bucket S3.
provider "aws" {
  region = var.region
  default_tags {
    tags = local.default_tags
  }
}

# Provider us-east-1 — WAJIB untuk sertifikat ACM yang dipakai CloudFront.
# CloudFront hanya menerima sertifikat dari region us-east-1, apa pun region bucket-nya.
provider "aws" {
  alias  = "us_east_1"
  region = "us-east-1"
  default_tags {
    tags = local.default_tags
  }
}
