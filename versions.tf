terraform {
  required_version = ">= 1.9"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # State default = lokal (agar repo bisa langsung di-apply tanpa setup).
  # Untuk produksi/tim, aktifkan remote state S3 → lihat backend.tf.example
}
