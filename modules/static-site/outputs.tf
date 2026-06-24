# ============================================================================
# MODULE static-site — output
# ============================================================================

output "bucket_name" {
  description = "Nama bucket S3 berisi file website."
  value       = aws_s3_bucket.site.id
}

output "bucket_arn" {
  description = "ARN bucket S3."
  value       = aws_s3_bucket.site.arn
}

output "cloudfront_distribution_id" {
  description = "ID distribution CloudFront (untuk invalidation)."
  value       = aws_cloudfront_distribution.site.id
}

output "cloudfront_arn" {
  description = "ARN distribution CloudFront."
  value       = aws_cloudfront_distribution.site.arn
}

output "cloudfront_domain_name" {
  description = "Domain default CloudFront (mis. dxxxx.cloudfront.net)."
  value       = aws_cloudfront_distribution.site.domain_name
}

output "cloudfront_hosted_zone_id" {
  description = "Hosted zone ID CloudFront (untuk Route53 alias record)."
  value       = aws_cloudfront_distribution.site.hosted_zone_id
}
