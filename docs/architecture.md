# Arsitektur — Phase 1: Static Website Hosting

> Diagram sumber (ASCII) di bawah. Untuk repo CV, ekspor versi PNG/SVG
> (draw.io / Excalidraw) dan simpan sebagai `docs/architecture.png`, lalu sematkan
> di README utama.

```
            ┌──────────────────────────────────────────────┐
   User ───▶│  CloudFront (CDN global + TLS + security      │
  (HTTPS)   │  headers + custom error pages)                │
            └───────────────┬──────────────────────────────┘
                            │ Origin Access Control (OAC, SigV4)
                            ▼
                   ┌──────────────────┐
                   │   S3 bucket      │  privat penuh:
                   │  (file website)  │  public access block ON,
                   └──────────────────┘  versioning + enkripsi AES256

   (opsional domain kustom)
   Route53 (A/AAAA alias) ──▶ CloudFront        ACM cert (us-east-1, DNS-validated)

   CI/CD:
   git push ─▶ GitHub Actions ─(OIDC assume role, tanpa key)─▶
              aws s3 sync site/  +  cloudfront create-invalidation
```

## Keputusan kunci

| Aspek | Pilihan | Alasan |
|---|---|---|
| Akses bucket | OAC (bukan bucket publik) | Bucket tertutup total; hanya CloudFront yang boleh baca |
| Sertifikat TLS | ACM **di us-east-1** | CloudFront hanya menerima sertifikat dari us-east-1 |
| Region bucket | ap-southeast-1 | Mengikuti fondasi; CDN tetap global lewat CloudFront |
| Auth CI/CD | GitHub OIDC | Kredensial sesaat; tidak ada access key statis yang bisa bocor |
| Security headers | Response Headers Policy | HSTS, X-Frame-Options, X-Content-Type-Options, Referrer-Policy |

## Estimasi biaya

~$0/bln tanpa domain kustom (S3 + CloudFront free tier). Dengan domain kustom:
+$0.50/bln untuk Route53 hosted zone (ACM gratis). Domain ~$12/thn (opsional).
