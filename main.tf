# ============================================================================
# PHASE 1 — Static Website Hosting
# Merangkai: ACM (us-east-1) + Route53 (opsional) + module static-site +
# IAM OIDC role untuk GitHub Actions (opsional).
# ============================================================================

data "aws_caller_identity" "current" {}

locals {
  name              = "${var.project}-${var.environment}"
  use_custom_domain = var.domain_name != ""
  bucket_name       = var.bucket_name != "" ? var.bucket_name : "${local.name}-site-${data.aws_caller_identity.current.account_id}"
}

# ----------------------------------------------------------------------------
# SERTIFIKAT TLS (ACM) — hanya jika memakai domain kustom. WAJIB di us-east-1.
# ----------------------------------------------------------------------------
resource "aws_acm_certificate" "site" {
  count             = local.use_custom_domain ? 1 : 0
  provider          = aws.us_east_1
  domain_name       = var.domain_name
  validation_method = "DNS"

  lifecycle {
    create_before_destroy = true
  }
}

data "aws_route53_zone" "this" {
  count        = local.use_custom_domain ? 1 : 0
  name         = var.hosted_zone_name
  private_zone = false
}

resource "aws_route53_record" "cert_validation" {
  for_each = local.use_custom_domain ? {
    for dvo in aws_acm_certificate.site[0].domain_validation_options : dvo.domain_name => {
      name   = dvo.resource_record_name
      type   = dvo.resource_record_type
      record = dvo.resource_record_value
    }
  } : {}

  zone_id         = data.aws_route53_zone.this[0].zone_id
  name            = each.value.name
  type            = each.value.type
  records         = [each.value.record]
  ttl             = 60
  allow_overwrite = true
}

resource "aws_acm_certificate_validation" "site" {
  count                   = local.use_custom_domain ? 1 : 0
  provider                = aws.us_east_1
  certificate_arn         = aws_acm_certificate.site[0].arn
  validation_record_fqdns = [for r in aws_route53_record.cert_validation : r.fqdn]
}

# ----------------------------------------------------------------------------
# WEBSITE (S3 + CloudFront + OAC)
# ----------------------------------------------------------------------------
module "static_site" {
  source = "./modules/static-site"

  project             = var.project
  environment         = var.environment
  bucket_name         = local.bucket_name
  price_class         = var.price_class
  aliases             = local.use_custom_domain ? [var.domain_name] : []
  acm_certificate_arn = local.use_custom_domain ? aws_acm_certificate_validation.site[0].certificate_arn : ""
}

# --- Route53: arahkan domain → CloudFront (alias A & AAAA) ------------------
resource "aws_route53_record" "alias_a" {
  count   = local.use_custom_domain ? 1 : 0
  zone_id = data.aws_route53_zone.this[0].zone_id
  name    = var.domain_name
  type    = "A"

  alias {
    name                   = module.static_site.cloudfront_domain_name
    zone_id                = module.static_site.cloudfront_hosted_zone_id
    evaluate_target_health = false
  }
}

resource "aws_route53_record" "alias_aaaa" {
  count   = local.use_custom_domain ? 1 : 0
  zone_id = data.aws_route53_zone.this[0].zone_id
  name    = var.domain_name
  type    = "AAAA"

  alias {
    name                   = module.static_site.cloudfront_domain_name
    zone_id                = module.static_site.cloudfront_hosted_zone_id
    evaluate_target_health = false
  }
}

# ----------------------------------------------------------------------------
# CI/CD — IAM OIDC role untuk GitHub Actions (deploy tanpa access key statis)
# ----------------------------------------------------------------------------
locals {
  oidc_provider_arn = var.github_repo == "" ? "" : (
    var.create_github_oidc_provider ? aws_iam_openid_connect_provider.github[0].arn : var.github_oidc_provider_arn
  )
}

resource "aws_iam_openid_connect_provider" "github" {
  count           = var.github_repo != "" && var.create_github_oidc_provider ? 1 : 0
  url             = "https://token.actions.githubusercontent.com"
  client_id_list  = ["sts.amazonaws.com"]
  thumbprint_list = ["6938fd4d98bab03faadb97b34396831e3780aea1"]
}

data "aws_iam_policy_document" "github_assume" {
  count = var.github_repo != "" ? 1 : 0
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]
    effect  = "Allow"
    principals {
      type        = "Federated"
      identifiers = [local.oidc_provider_arn]
    }
    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }
    condition {
      test     = "StringLike"
      variable = "token.actions.githubusercontent.com:sub"
      values   = ["repo:${var.github_repo}:*"]
    }
  }
}

resource "aws_iam_role" "github_deploy" {
  count              = var.github_repo != "" ? 1 : 0
  name               = "${local.name}-github-deploy"
  assume_role_policy = data.aws_iam_policy_document.github_assume[0].json
}

data "aws_iam_policy_document" "github_deploy" {
  count = var.github_repo != "" ? 1 : 0

  statement {
    sid     = "SyncSiteToS3"
    actions = ["s3:ListBucket", "s3:GetObject", "s3:PutObject", "s3:DeleteObject"]
    resources = [
      module.static_site.bucket_arn,
      "${module.static_site.bucket_arn}/*",
    ]
  }

  statement {
    sid       = "InvalidateCache"
    actions   = ["cloudfront:CreateInvalidation", "cloudfront:GetInvalidation", "cloudfront:ListInvalidations"]
    resources = [module.static_site.cloudfront_arn]
  }
}

resource "aws_iam_role_policy" "github_deploy" {
  count  = var.github_repo != "" ? 1 : 0
  name   = "deploy"
  role   = aws_iam_role.github_deploy[0].id
  policy = data.aws_iam_policy_document.github_deploy[0].json
}
