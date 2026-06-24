# ============================================================================
# MODULE static-site — variabel input
# ============================================================================

variable "project" {
  description = "Nama proyek (untuk penamaan & tag)."
  type        = string
}

variable "environment" {
  description = "Nama environment (mis. prod)."
  type        = string
}

variable "bucket_name" {
  description = "Nama unik global bucket S3 untuk file website."
  type        = string
}

variable "aliases" {
  description = "Domain kustom (CNAME) untuk CloudFront. Kosongkan jika memakai domain default CloudFront."
  type        = list(string)
  default     = []
}

variable "acm_certificate_arn" {
  description = "ARN sertifikat ACM (di us-east-1). Kosong = pakai sertifikat default CloudFront."
  type        = string
  default     = ""
}

variable "price_class" {
  description = "Kelas harga CloudFront (PriceClass_100 = termurah, edge AS/Eropa)."
  type        = string
  default     = "PriceClass_100"
}

variable "default_root_object" {
  description = "Objek default saat mengakses root ('/')."
  type        = string
  default     = "index.html"
}

variable "custom_error_responses" {
  description = "Pemetaan error CloudFront → halaman ramah (mis. 403/404 → /error.html)."
  type = list(object({
    error_code         = number
    response_code      = number
    response_page_path = string
  }))
  default = [
    { error_code = 403, response_code = 404, response_page_path = "/error.html" },
    { error_code = 404, response_code = 404, response_page_path = "/error.html" },
  ]
}
