# ===== Пункт 3: Сетевой балансировщик (Network Load Balancer) =====
resource "yandex_lb_network_load_balancer" "lamp_nlb" {
  name = "lamp-network-load-balancer"

  listener {
    name = "nlb-http-listener"
    port = 80
    external_address_spec {
      ip_version = "ipv4"
    }
  }

  attached_target_group {
    target_group_id = yandex_compute_instance_group.lamp_ig.load_balancer[0].target_group_id

    healthcheck {
      name                = "nlb-http-healthcheck"
      interval            = 5
      timeout             = 2
      unhealthy_threshold = 2
      healthy_threshold   = 2

      http_options {
        port = 80
        path = "/"
      }
    }
  }
}

# ===== Пункт 4 (дополнительно): Application Load Balancer (L7) в отдельной целевой группе =====
resource "yandex_alb_target_group" "lamp_alb_tg" {
  name = "lamp-alb-target-group"

  dynamic "target" {
    for_each = yandex_compute_instance_group.lamp_ig.instances
    content {
      subnet_id  = yandex_vpc_subnet.public.id
      ip_address = target.value.network_interface[0].ip_address
    }
  }
}

resource "yandex_alb_backend_group" "lamp_alb_bg" {
  name = "lamp-alb-backend-group"

  http_backend {
    name             = "lamp-http-backend"
    weight           = 1
    port             = 80
    target_group_ids = [yandex_alb_target_group.lamp_alb_tg.id]

    healthcheck {
      timeout             = "2s"
      interval            = "5s"
      healthy_threshold   = 2
      unhealthy_threshold = 2
      http_healthcheck {
        path = "/"
      }
    }
  }
}

resource "yandex_alb_http_router" "lamp_alb_router" {
  name = "lamp-alb-http-router"
}

resource "yandex_alb_virtual_host" "lamp_alb_vhost" {
  name           = "lamp-alb-virtual-host"
  http_router_id = yandex_alb_http_router.lamp_alb_router.id

  route {
    name = "root-route"
    http_route {
      http_route_action {
        backend_group_id = yandex_alb_backend_group.lamp_alb_bg.id
      }
    }
  }
}

resource "yandex_alb_load_balancer" "lamp_alb" {
  name               = "lamp-application-load-balancer"
  network_id         = yandex_vpc_network.vpc_lamp.id
  security_group_ids = [yandex_vpc_security_group.lamp_sg.id]

  allocation_policy {
    location {
      zone_id   = var.default_zone
      subnet_id = yandex_vpc_subnet.public.id
    }
  }

  listener {
    name = "alb-http-listener"
    endpoint {
      address {
        external_ipv4_address {}
      }
      ports = [80]
    }
    http {
      handler {
        http_router_id = yandex_alb_http_router.lamp_alb_router.id
      }
    }
  }
}
