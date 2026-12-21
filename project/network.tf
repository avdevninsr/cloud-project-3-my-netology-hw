# ===== Сеть VPC =====
resource "yandex_vpc_network" "vpc_lamp" {
  name = var.vpc_name
}

# ===== Группа безопасности =====
resource "yandex_vpc_security_group" "lamp_sg" {
  name        = "lamp-security-group"
  network_id  = yandex_vpc_network.vpc_lamp.id
  description = "Security group for LAMP Instance Group, NLB and ALB"

  ingress {
    protocol       = "TCP"
    description    = "SSH"
    v4_cidr_blocks = ["0.0.0.0/0"]
    port           = 22
  }

  ingress {
    protocol       = "TCP"
    description    = "HTTP"
    v4_cidr_blocks = ["0.0.0.0/0"]
    port           = 80
  }

  ingress {
    protocol       = "TCP"
    description    = "HTTPS"
    v4_cidr_blocks = ["0.0.0.0/0"]
    port           = 443
  }

  ingress {
    protocol       = "ICMP"
    description    = "Ping"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }

  # Обязательное правило для проверок здоровья (Health Check) балансировщиков NLB и ALB
  ingress {
    protocol          = "TCP"
    description       = "Load Balancer Health Checks"
    predefined_target = "loadbalancer_healthchecks"
    from_port         = 0
    to_port           = 65535
  }

  ingress {
    protocol       = "TCP"
    description    = "Internal network"
    v4_cidr_blocks = var.public_subnet_cidr
    from_port      = 0
    to_port        = 65535
  }

  egress {
    protocol       = "ANY"
    description    = "Allow all outgoing traffic"
    v4_cidr_blocks = ["0.0.0.0/0"]
    from_port      = 0
    to_port        = 65535
  }
}

# ===== Публичная подсеть =====
resource "yandex_vpc_subnet" "public" {
  name           = var.public_subnet_name
  zone           = var.default_zone
  network_id     = yandex_vpc_network.vpc_lamp.id
  v4_cidr_blocks = var.public_subnet_cidr
  description    = "Public subnet - 192.168.10.0/24"
}
