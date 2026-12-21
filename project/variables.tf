# ===== Секретные переменные (подтягиваются из terraform.tfvars) =====
variable "sa_key_file" {
  type        = string
  description = "Путь к файлу авторизованного ключа сервисного аккаунта"
}

variable "cloud_id" {
  type        = string
  description = "ID облака Yandex Cloud"
}

variable "folder_id" {
  type        = string
  description = "ID каталога Yandex Cloud"
}

variable "sa_id" {
  type        = string
  description = "ID сервисного аккаунта tankist2"
}

variable "s3_access_key" {
  type        = string
  sensitive   = true
  description = "Access Key ID статического ключа Object Storage"
}

variable "s3_secret_key" {
  type        = string
  sensitive   = true
  description = "Secret Access Key статического ключа Object Storage"
}

variable "ssh_public_key" {
  type        = string
  description = "Публичный SSH-ключ для доступа к ВМ"
}

# ===== Общие и сетевые параметры =====
variable "default_zone" {
  type        = string
  default     = "ru-central1-d"
  description = "Зона доступности по умолчанию"
}

variable "vpc_name" {
  type    = string
  default = "vpc-lamp"
}

variable "public_subnet_name" {
  type    = string
  default = "public"
}

variable "public_subnet_cidr" {
  type    = list(string)
  default = ["192.168.10.0/24"]
}

# ===== Параметры Object Storage =====
variable "bucket_name" {
  type        = string
  default     = "tankist-lamp-bucket-2026-12-20"
  description = "Глобально уникальное имя бакета Object Storage"
}

variable "image_filename" {
  type        = string
  default     = "image.jpg"
  description = "Имя файла с картинкой в папке проекта и в бакете"
}

# ===== Параметры ВМ и образов =====
variable "lamp_image_id" {
  type        = string
  default     = "fd827b91d99psvq5fjit"
  description = "ID образа LAMP из задания для Instance Group"
}

variable "ubuntu_image_id" {
  type        = string
  default     = "fd82uu29gi6lqjrrial8"
  description = "Актуальный образ Ubuntu 22.04 LTS Server (без графики) для остальных ВМ"
}

variable "vm_user" {
  type        = string
  default     = "tankist"
  description = "Единое имя пользователя на всех ВМ"
}

variable "instance_group_size" {
  type        = number
  default     = 3
  description = "Количество ВМ в Instance Group"
}
