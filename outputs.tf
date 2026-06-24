# ============================================================================
# PHASE 1 — output (dipakai untuk konfigurasi CI/CD & demo)
# ============================================================================

output "site_url" {
  description = "URL situs (domain kustom jika ada, atau domain default CloudFront)."
  value       = local.use_custom_domain ? "https://${var.domain_name}" : "https://${module.static_site.cloudfront_domain_name}"
}

output "cloudfront_domain_name" {
  description = "Domain default CloudFront."
  value       = module.static_site.cloudfront_domain_name
}

output "bucket_name" {
  description = "Nama bucket S3 — set sebagai repo variable SITE_BUCKET di GitHub."
  value       = module.static_site.bucket_name
}

output "cloudfront_distribution_id" {
  description = "ID distribution — set sebagai repo variable CLOUDFRONT_DISTRIBUTION_ID di GitHub."
  value       = module.static_site.cloudfront_distribution_id
}

output "github_deploy_role_arn" {
  description = "ARN role OIDC — set sebagai secret AWS_DEPLOY_ROLE_ARN di GitHub (kosong jika github_repo tidak diisi)."
  value       = var.github_repo != "" ? aws_iam_role.github_deploy[0].arn : ""
}
