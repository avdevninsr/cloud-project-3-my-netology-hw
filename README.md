# Домашнее задание к занятию «Безопасность в облачных провайдерах»
Для создания защищённого ключом KMS бакета изменим файл [storage.tf](project/storage.tf) из прошлого домашнего задания после чего выполняем команду
```
terraform apply -replace="yandex_storage_object.lamp_image" -auto-approve
```
То, что ключ шифрования сформировался продемонстрировано на рисунке 1:

<img src="img/1/%D0%9A%D0%BB%D1%8E%D1%87%20%D1%88%D0%B8%D1%84%D1%80%D0%BE%D0%B2%D0%B0%D0%BD%D0%B8%D1%8F.png" alt="Рисунок 1" width="auto" height="auto"></br>
Рисунок 1. Ключ шифрования KMS.</br>
Содержимое зашифрованного бакета представлено на рисунке 2:

<img src="img/1/%D0%97%D0%B0%D1%88%D0%B8%D1%84%D1%80%D0%BE%D0%B2%D0%B0%D0%BD%D0%BD%D0%BE.png" alt="Рисунок 2" width="auto" height="auto"></br>
Рисунок 2. Содержимое зашифрованного бакета.</br>
Создаём домен на любой бесплатной площадке, я выбрал ClouDNS. Далее создаём отдельный бакет с правами на чтение и запись командой в консоли Yandex CLI, в моём случае через терминал Линукс:
```
tankist@ubuntu:~$ yc storage bucket create --name tankist-netology.cloud-ip.cc --acl public-read-write
name: tankist-netology.cloud-ip.cc
folder_id: b1gh9ost4os6969r8nke
anonymous_access_flags: {}
default_storage_class: STANDARD
versioning: VERSIONING_DISABLED
acl:
  grants:
    - permission: PERMISSION_READ
      grant_type: GRANT_TYPE_ALL_USERS
    - permission: PERMISSION_READ
      grant_type: GRANT_TYPE_ALL_USERS
created_at: "2026-12-21T03:51:47.432269Z"
resource_id: e3e24va5f7novauv2ibg
```
Далее вкладываем в него содержимое бакета из предыдущей домашней работы, который мы ранее зашифровали:
```
tankist@ubuntu:~$ HOST="storage.yandexcloud.net"
tankist@ubuntu:~$ cat << EOF > index.html
<!DOCTYPE html>
<html lang="ru">
<head><meta charset="UTF-8"><title>Tankist HTTPS Site</title></head>
<body style="text-align: center; font-family: sans-serif; margin-top: 50px;">
  <h1>Статический сайт в Object Storage (HTTPS)</h1>
  <img src="https://${HOST}/tankist-lamp-bucket-2026-12-20/image.jpg" alt="Танк из зашифрованного бакета" style="max-width: 600px;">
</body>
</html>
EOF
tankist@ubuntu:~$ yc storage s3api put-object --bucket tankist-netology.cloud-ip.cc --key index.html --body index.html --content-type "text/html; charset=utf-8"
etag: '"11ab97d310423e3213e5f85f1f72b3db"'
request_id: 0e264f9d0e7aa24c
tankist@ubuntu:~$ yc storage bucket update --name tankist-netology.cloud-ip.cc --public-read --website-settings '{"index": "index.html"}'
name: tankist-netology.cloud-ip.cc
folder_id: b1gh9ost4os6969r8nke
anonymous_access_flags:
  read: true
default_storage_class: STANDARD
versioning: VERSIONING_DISABLED
acl: {}
created_at: "2026-12-21T03:51:47.432269Z"
website_settings:
  index: index.html
  redirect_all_requests: {}
resource_id: e3e24va5f7novauv2ibg
```
Далее создаём сертификат:
```
tankist@ubuntu:~$ yc certificate-manager certificate request --name tankist-site-cert --domains tankist-netology.cloud-ip.cc --challenge dns
id: fpq17446eim61bq77oiq
name: tankist-site-cert
folder_id: b1gh9ost4os6969r8nke
created_at: "2026-12-21T04:05:06.759667340Z"
updated_at: "2026-12-21T04:05:06.759667340Z"
type: MANAGED
domains:
  - tankist-netology.cloud-ip.cc
status: VALIDATING
provider: LETS_ENCRYPT
tankist@ubuntu:~$ yc certificate-manager certificate get --name tankist-site-cert
id: fpq17446eim61bq77oiq
name: tankist-site-cert
folder_id: b1gh9ost4os6969r8nke
created_at: "2026-12-21T04:05:06.759Z"
updated_at: "2026-12-21T04:05:06.759Z"
type: MANAGED
domains:
  - tankist-netology.cloud-ip.cc
status: VALIDATING
provider: LETS_ENCRYPT
```
Сертификат готов
```
tankist@ubuntu:~$ yc certificate-manager certificate get --name tankist-site-cert
id: fpq82or95ta66dgn3a2e
name: tankist-site-cert
folder_id: b1gh9ost4os6969r8nke
created_at: "2026-12-21T04:31:24.497Z"
updated_at: "2026-12-21T04:47:24.794Z"
type: MANAGED
domains:
  - tankist-netology.cloud-ip.cc
issuer: CN=YR1,O=Let's Encrypt,C=US
issued_at: "2026-12-21T04:47:24.794Z"
not_after: "2027-03-21T03:48:49Z"
not_before: "2026-12-21T03:48:50Z"
serial: 59922334fbcfe53d33eba315d561f90e955
status: ISSUED
provider: LETS_ENCRYPT
subject: CN=tankist-netology.cloud-ip.cc
```

<img src="img/2/%D0%A1%D0%B5%D1%80%D1%82%D0%B8%D1%84%D0%B8%D0%BA%D0%B0%D1%82%20%D0%B1%D0%B0%D0%BA%D0%B5%D1%82%D0%B0.png" alt="Рисунок 3" width="auto" height="auto"></br>
Рисунок 3. Сертификат.</br>
Далее заполняем бакет для сайта контентом:
```
tankist@ubuntu:~$ yc storage s3api get-object --bucket tankist-lamp-bucket-2026-12-20 --key image.jpg image.jpg && yc storage s3api put-object --bucket tankist-netology.cloud-ip.cc --key image.jpg --body image.jpg --content-type "image/jpeg"
etag: '"bcf01480801c414b036ae35a1e3d376f"'
request_id: 7c36f8ab4e561fc5
accept_ranges: bytes
content_length: "190675"
content_type: application/octet-stream
last_modified_at: "2026-12-21T02:14:40Z"
server_side_encryption: aws:kms
sse_kms_key_id: abjviva0bpqjmvkmo66o
etag: '"bcf01480801c414b036ae35a1e3d376f"'
request_id: b4659be7d61b22d5
tankist@ubuntu:~$ printf '<!DOCTYPE html><html lang="ru"><head><meta charset="UTF-8"><title>Tankist HTTPS Site</title></head><body style="text-align: center; font-family: sans-serif; margin-top: 50px;"><h1>Статический сайт в Object Storage (HTTPS)</h1><img src="image.jpg" alt="Танк" style="max-width: 600px;"></body></html>\n' > index.html && yc storage s3api put-object --bucket tankist-netology.cloud-ip.cc --key index.html --body index.html --content-type "text/html; charset=utf-8"
etag: '"63f0e7a46ccdf9b7597802253150796b"'
request_id: bd8a0bc93855b845
```
Содержимое бакета для сайта представлено на рисунке 4:

<img src="img/2/%D0%A1%D0%BE%D0%B4%D0%B5%D1%80%D0%B6%D0%B8%D0%BC%D0%BE%D0%B5%20%D0%B1%D0%B0%D0%BA%D0%B5%D1%82%D0%B0.png" alt="Рисунок 4" width="auto" height="auto"></br>
Рисунок 4. Содержимое бакета для сайта.</br>
На рисунке 5 видно, что замочек закрыт:

<img src="img/2/%D0%A1%D0%B0%D0%B9%D1%82.PNG" alt="Рисунок 5" width="auto" height="auto"></br>
Рисунок 5. Защищённый сайт.</br>
Более подробное описание защиты (кликнуть на замок) представлено на рисунке 6:

<img src="img/2/%D0%97%D0%B0%D1%89%D0%B8%D1%82%D0%B0%20%D1%81%D0%B0%D0%B9%D1%82%D0%B0.png" alt="Рисунок 6" width="auto" height="auto"></br>
Рисунок 6. Соединение защищено.</br>