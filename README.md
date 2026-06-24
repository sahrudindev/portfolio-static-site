# Phase 1 — Static Website Hosting (Junior) 🟢

> **Proyek portofolio pertama Anda.** Hosting website statis (portofolio pribadi/landing
> page) di AWS dengan HTTPS, CDN global, dan deploy otomatis. Sederhana tapi menyentuh
> banyak konsep inti — fondasi wajib seorang cloud architect.

## 🚦 Status Implementasi — 🚧 Terdeploy sebagian (menunggu verifikasi CloudFront)

Kode Terraform **sudah jadi & tervalidasi** (`fmt`, `validate`, `tflint`-ready) dan
sebagian infrastruktur **sudah dibuat** di akun AWS (S3 + OAC + security headers).
Website juga **sudah di-upload** ke bucket.

⚠️ **Blocker:** CloudFront menolak pembuatan distribution dengan pesan
*"Your account must be verified before you can add new CloudFront resources."* — ini
gerbang verifikasi satu kali untuk akun AWS baru.

**Langkah menyelesaikan (oleh Anda):**
1. Buka **AWS Support** → buat case "Account verification for CloudFront" (biasanya
   selesai beberapa jam).
2. Setelah disetujui, jalankan lagi: `terraform apply` (hanya CloudFront + bucket
   policy yang tersisa dibuat).
3. Ambil URL: `terraform output site_url` → situs live HTTPS.
4. (Opsional) sudah otomatis tersinkron; untuk update konten: `aws s3 sync site/ ...`
   atau lewat GitHub Actions setelah repo dibuat.

> 🧹 **Pengingat teardown:** resource yang sudah dibuat (S3 kosong) ~\$0, tapi setelah
> demo/screenshot jalankan **`terraform destroy`** agar bersih. Lihat bagian
> [Teardown](#-teardown-penting) di bawah.

## 🏗️ Cara Deploy (ringkas)

```bash
cd belajar/phase1
terraform init
terraform apply                 # tanpa domain = pakai domain default CloudFront (gratis)
terraform output site_url       # URL live

# Update konten website kapan saja:
aws s3 sync site/ "s3://$(terraform output -raw bucket_name)/" --delete
aws cloudfront create-invalidation \
  --distribution-id "$(terraform output -raw cloudfront_distribution_id)" --paths "/*"
```

**Pakai domain kustom?** Isi `domain_name` + `hosted_zone_name` di `terraform.tfvars`
(salin dari `terraform.tfvars.example`). Sertifikat ACM otomatis dibuat di **`us-east-1`**
(CloudFront hanya menerima sertifikat dari region itu) lalu divalidasi via Route53.

**Aktifkan CI/CD GitHub Actions?** Isi `github_repo = "owner/repo"`, `terraform apply`,
lalu set di repo GitHub: secret `AWS_DEPLOY_ROLE_ARN` (= `terraform output
github_deploy_role_arn`) dan variables `AWS_REGION`, `SITE_BUCKET`,
`CLOUDFRONT_DISTRIBUTION_ID`.

## 🧹 Teardown (PENTING)

```bash
cd belajar/phase1
aws s3 rm "s3://$(terraform output -raw bucket_name)" --recursive   # kosongkan bucket dulu
terraform destroy
```

## 📋 Prasyarat
- Toolchain siap (aws, terraform) — sudah ada dari setup awal.
- Akun GitHub (untuk repo + CI/CD).
- (Opsional) Domain sendiri — bisa pakai subdomain gratis atau beli ~$12/thn.

## 🎯 Tujuan Belajar
- Memahami S3 sebagai object storage & static hosting.
- Memakai CDN (CloudFront) untuk kecepatan global + HTTPS.
- Mengelola domain (Route53) & sertifikat TLS gratis (ACM).
- Otomatisasi deploy dengan CI/CD (GitHub Actions).

## 🧩 Proyek
Website statis (HTML/CSS/JS, atau hasil build React/Hugo/Astro) yang:
- Disimpan di **S3** (privat, tidak diakses langsung).
- Disajikan lewat **CloudFront** dengan HTTPS & cache global.
- Beralamat domain sendiri (mis. `portfolio.namaanda.com`) via **Route53**.
- Setiap `git push` → otomatis ter-deploy via **GitHub Actions**.

## 🏗️ Arsitektur

```
  User (browser)
       │  HTTPS
       ▼
  ┌─────────────┐     ┌──────────────┐
  │  Route53    │────▶│  CloudFront   │  (CDN global + cache + TLS dari ACM)
  │  (DNS)      │     │  distribution │
  └─────────────┘     └──────┬───────┘
                             │ OAC (Origin Access Control)
                             ▼
                      ┌──────────────┐
                      │  S3 bucket    │  (privat — hanya CloudFront yang boleh baca)
                      │  (file web)   │
                      └──────────────┘

  GitHub push ──▶ GitHub Actions ──▶ sync ke S3 + invalidate cache CloudFront
```

## 🛠️ Layanan AWS
`S3` · `CloudFront` · `Route53` · `ACM (Certificate Manager)` · `IAM (OIDC untuk GitHub)`

## 📚 Skill yang Dikuasai
- S3 bucket policy & Origin Access Control (akses aman tanpa bucket publik).
- CloudFront: distribution, cache behavior, custom domain.
- ACM: sertifikat TLS gratis (catatan: untuk CloudFront, ACM **harus** di `us-east-1`).
- Route53: hosted zone, record A/ALIAS.
- CI/CD via OIDC (GitHub Actions assume role tanpa menyimpan access key — praktik aman).

## ✅ Milestone / Checklist
- [ ] Buat module Terraform `static-site` (S3 + CloudFront + OAC).
- [ ] Tambah ACM certificate (di `us-east-1`) + validasi via Route53.
- [ ] Hubungkan domain Route53 → CloudFront.
- [ ] Upload konten web pertama, akses via HTTPS.
- [ ] Setup IAM OIDC role untuk GitHub Actions.
- [ ] Buat workflow `.github/workflows/deploy.yml` (sync S3 + invalidate).
- [ ] Uji: edit halaman → push → live otomatis.

## 🧭 Keputusan Desain & Trade-off
*(Inilah cara berpikir architect — recruiter menilai keputusan, bukan sekadar hasil.)*

| Keputusan | Pilihan | Alternatif | Alasan |
|---|---|---|---|
| Hosting | S3 + CloudFront | S3 static website endpoint | CloudFront beri HTTPS, CDN global, & bucket bisa **privat** (via OAC) |
| Akses bucket | Origin Access Control (OAC) | Bucket publik | Bucket tertutup total; hanya CloudFront yang boleh baca → lebih aman |
| Auth CI/CD | GitHub OIDC | Simpan access key di secret | OIDC = kredensial sesaat, **tanpa** menyimpan key statis → tak bisa bocor |
| TLS | ACM (gratis) | Beli sertifikat | Gratis & auto-renew; catatan: untuk CloudFront harus di `us-east-1` |

## 🏛️ Selaras Well-Architected
- **Security:** bucket privat (OAC), HTTPS wajib, CI/CD tanpa key statis (OIDC).
- **Performance:** CloudFront cache di edge global → latensi rendah ke pengunjung.
- **Cost:** serverless penuh, ~$1/bln; tidak ada server menyala.
- **Operational Excellence:** deploy otomatis + bisa rollback via versioning S3.
- **Reliability:** S3 durability 99.999999999%, CloudFront multi-edge.

## ✅ Definition of Done
- [ ] Situs dapat diakses via **HTTPS** dengan domain kustom.
- [ ] Bucket **tidak** bisa diakses publik langsung (hanya lewat CloudFront).
- [ ] `git push` memicu deploy + **cache invalidation** otomatis.
- [ ] Skor **Lighthouse** ≥ 90 (performance/best-practices).
- [ ] `terraform fmt/validate/tflint` lulus; diagram & README ada.

## 🎤 Siap Pertanyaan Interview
- "Kenapa CloudFront, bukan langsung S3 website endpoint?"
- "Bagaimana Anda mengamankan bucket agar tidak publik tapi tetap tersaji?" (→ OAC)
- "Apa itu OIDC dan kenapa lebih aman dari menyimpan access key?"
- "Bagaimana cache invalidation bekerja & kapan diperlukan?"
- "Bagaimana strategi rollback jika deploy salah?"

## 🚀 Stretch Goals (agar menonjol)
- Tambahkan **security headers** via CloudFront Response Headers Policy (HSTS, CSP).
- **Custom error pages** (404/403) yang rapi.
- **AWS WAF** di depan CloudFront (proteksi dasar).
- **Lighthouse CI** dalam pipeline (gagalkan deploy jika skor turun).
- Multi-environment (preview untuk tiap PR).

## 💼 Nilai untuk CV
> *Membangun & men-deploy website statis di AWS dengan CloudFront (CDN), HTTPS via
> ACM, dan domain kustom Route53 — diotomatisasi penuh lewat Terraform dan CI/CD
> (GitHub Actions OIDC, tanpa kredensial statis).*

**Artefak:** repo GitHub, diagram, URL live, artikel "cara hosting web modern di AWS".

## 💰 Estimasi Biaya
~$0.50–1/bln (Route53 hosted zone $0.50 + S3/CloudFront free tier). Domain ~$12/thn (opsional, bisa pakai subdomain gratis).

## ⏱️ Estimasi Waktu
1–2 minggu santai.

## 🔗 Lanjut
Setelah ini Anda paham storage, CDN, DNS, TLS, CI/CD → **[Phase 2 →](../phase2/README.md)**
