# ===== 1. Симметричный ключ KMS для шифрования бакета =====
resource "yandex_kms_symmetric_key" "bucket_kms_key" {
  name              = "lamp-bucket-kms-key"
  description       = "KMS key for Object Storage bucket encryption"
  default_algorithm = "AES_256"
  rotation_period   = "8760h" # 1 год
}

# ===== 2. Бакет Object Storage с включённым шифрованием KMS =====
resource "yandex_storage_bucket" "lamp_bucket" {
  access_key = var.s3_access_key
  secret_key = var.s3_secret_key
  bucket     = var.bucket_name
  acl        = "public-read"

  server_side_encryption_configuration {
    rule {
      apply_server_side_encryption_by_default {
        kms_master_key_id = yandex_kms_symmetric_key.bucket_kms_key.id
        sse_algorithm     = "aws:kms"
      }
    }
  }
}

# ===== 3. Загрузка файла с картинкой (бакет зашифрует его автоматически) =====
resource "yandex_storage_object" "lamp_image" {
  access_key = var.s3_access_key
  secret_key = var.s3_secret_key
  bucket     = yandex_storage_bucket.lamp_bucket.bucket
  key        = var.image_filename
  source     = var.image_filename
  acl        = "public-read"
}
