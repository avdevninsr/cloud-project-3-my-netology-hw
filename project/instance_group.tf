resource "yandex_compute_instance_group" "lamp_ig" {
  name               = "lamp-instance-group"
  folder_id          = var.folder_id
  service_account_id = var.sa_id

  depends_on = [yandex_storage_object.lamp_image]

  instance_template {
    platform_id = "standard-v3"

    resources {
      cores         = 2
      memory        = 2
      core_fraction = 20
    }

    boot_disk {
      mode = "READ_WRITE"
      initialize_params {
        image_id = var.lamp_image_id # Строго fd827b91d99psvq5fjit
        size     = 6
        #type     = "network-ssd"
		type     = "network-hdd"
      }
    }

    network_interface {
      network_id         = yandex_vpc_network.vpc_lamp.id
      subnet_ids         = [yandex_vpc_subnet.public.id]
      nat                = true
      security_group_ids = [yandex_vpc_security_group.lamp_sg.id]
    }

    metadata = {
      ssh-keys  = "${var.vm_user}:${var.ssh_public_key}"
      user-data = <<-EOF
        #cloud-config
        users:
          - name: ${var.vm_user}
            groups: sudo
            shell: /bin/bash
            sudo: ['ALL=(ALL) NOPASSWD:ALL']
            ssh_authorized_keys:
              - ${var.ssh_public_key}
        write_files:
          - path: /var/www/html/index.html
            permissions: '0644'
            content: |
              <!DOCTYPE html>
              <html lang="ru">
              <head>
                <meta charset="UTF-8">
                <title>LAMP Instance Group</title>
              </head>
              <body style="text-align: center; font-family: sans-serif; margin-top: 50px;">
                <h1>LAMP Web Server</h1>
                <img src="${format("https://%s/%s/%s", "storage.yandexcloud.net", var.bucket_name, var.image_filename)}" alt="Картинка из бакета" style="max-width: 600px;">
              </body>
              </html>
      EOF
    }
  }

  scale_policy {
    fixed_scale {
      size = var.instance_group_size # 3 ВМ
    }
  }

  allocation_policy {
    zones = [var.default_zone]
  }

  deploy_policy {
    max_unavailable = 1
    max_expansion   = 0
  }

  # Проверка состояния ВМ (пункт 2 задания)
  health_check {
    interval            = 10
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 3

    http_options {
      port = 80
      path = "/"
    }
  }

  # Целевая группа для Network Load Balancer (пункт 3)
  load_balancer {
    target_group_name        = "lamp-nlb-target-group"
    target_group_description = "Target group for LAMP NLB"
  }
}
