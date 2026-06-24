# ============================================================================
# PHASE 1 — variabel input
# ============================================================================

variable "region" {
  description = "Region AWS untuk bucket S3 (mengikuti fondasi: ap-southeast-1)."
  type        = string
  default     = "ap-southeast-1"
}

variable "project" {
  description = "Nama proyek (untuk penamaan resource & tag)."
  type        = string
  default     = "portfolio"
}

variable "environment" {
  description = "Nama environment."
  type        = string
  default     = "prod"
}

variable "bucket_name" {
  description = "Override nama bucket S3. Kosong = otomatis '<project>-<environment>-site-<account_id>'."
  type        = string
  default     = ""
}

variable "price_class" {
  description = "Kelas harga CloudFront."
  type        = string
  default     = "PriceClass_100"
}

# --- Domain kustom (OPSIONAL) ----------------------------------------------
# Kosongkan keduanya untuk memakai domain default CloudFront (gratis, tanpa Route53/ACM).
variable "domain_name" {
  description = "Domain lengkap situs, mis. 'portfolio.namaanda.com'. Kosong = pakai domain default CloudFront."
  type        = string
  default     = ""
}

variable "hosted_zone_name" {
  description = "Nama hosted zone Route53 yang sudah ada, mis. 'namaanda.com'. Wajib jika domain_name diisi."
  type        = string
  default     = ""
}

# --- CI/CD: GitHub Actions OIDC (OPSIONAL) ---------------------------------
# Isi setelah repo GitHub dibuat untuk membuat IAM role deploy (tanpa access key).
variable "github_repo" {
  description = "Repo GitHub 'owner/nama' untuk OIDC deploy role. Kosong = lewati (tidak buat role)."
  type        = string
  default     = ""
}

variable "create_github_oidc_provider" {
  description = "Buat OIDC provider GitHub. Set false jika akun sudah memilikinya."
  type        = bool
  default     = true
}

variable "github_oidc_provider_arn" {
  description = "ARN OIDC provider GitHub yang sudah ada (jika create_github_oidc_provider = false)."
  type        = string
  default     = ""
}
