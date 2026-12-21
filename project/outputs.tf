output "nlb_public_ip" {
  value       = [for s in yandex_lb_network_load_balancer.lamp_nlb.listener : s.external_address_spec[*].address][0][0]
  description = "Внешний IP-адрес Network Load Balancer (пункт 3)"
}

output "alb_public_ip" {
  value       = yandex_alb_load_balancer.lamp_alb.listener[0].endpoint[0].address[0].external_ipv4_address[0].address
  description = "Внешний IP-адрес Application Load Balancer (пункт 4)"
}

output "image_public_url" {
  #value       = "https://yandexcloud.net{var.bucket_name}/${var.image_filename}"
   value       = format("https://%s/%s/%s", "storage.yandexcloud.net", var.bucket_name, var.image_filename)
   description = "Прямая ссылка на картинку в Object Storage (пункт 1)"
}
