
<div align="center">

## Network Problems

</div>

**Problem Adımları**

* Sorunu tanımlama : Hata tanımlama, Kim etkilendi kaç kişi etkilendi. 

    * Olası çözümler : Hatanın olası çözüm yolları. 

        * Çözümün testi : Çözüm yollarının test edilmesi. 

            * Doğrulama ve Kayıt : Hatanın giderilme onayı ve kayıt edilmesi. 

### Sorun Yaklaşımları

![Ekran görüntüsü](<../Assets/ScreenShots/Ekran Resmi 2026-12-03 17.10.17.png>)

### OSI Katmanlarına Göre Komut Basamakları

* OSI katmanına göre alt katmandan üste doğru hataya yönelik ilerlenir. 

![Ekran görüntüsü](<../Assets/ScreenShots/Ekran Resmi 2026-12-03 17.10.36.png>)

### Hata Mesajlarının Kontrolü

![Ekran görüntüsü](<../Assets/ScreenShots/Ekran Resmi 2026-12-03 17.10.52.png>)

### Semptomların yorumu

![Ekran görüntüsü](<../Assets/ScreenShots/Ekran Resmi 2026-12-03 17.11.08.png>)

### Denetim ve Operasyon Akışı

* Olay (incident) kaydı: Her arıza bir ticket olarak açılır: ne zaman, kim bildirdi, etki, aciliyet.
* Kök neden analizi (RCA): "Neden oldu?" sorusu birkaç kez sorulur ("5 neden"). Belirti değil, neden çözülür.
* Runbook: Sık görülen arızaların adım adım çözüm kılavuzu. Bu dersteki komut merdiveni küçük bir runbook'tur.
* Değişiklik yönetimi: İlk sorun "ne değişti?" olduğundan, yapılan değişikliklerin kaydı çok değerlidir.
* Çözümü doğrula, sonra kapat: Kullanıcıyla teyit et.

## Bu aşamanın notları

* 5 adım: tanımla (ne değişti?) → hipotez → test (tek değişiklik) → çöz ve doğrula → belgele.
* Komut merdiveni: arabirim → IP → gateway → internet (IP) → DNS → port → uygulama. Başarısız basamakta dur.
* Ping hata mesajları: Unknown host = DNS; No route to host = rota yok; Request timeout = cevap gelmedi; Connection refused = servis yok.
* Ping başarısız = hedef kapalı değildir (ICMP engelli olabilir).
* İpuçları: 169.254 → DHCP; IP ile çalışıp isimle çalışmıyorsa DNS; gateway tamam ama internet yok → ISP/NAT/yönlendirme.
* Denetim: ticket, kök neden analizi, runbook, değişiklik kaydı, doğrulama ve belgeli kanıt.
* Kendi teşhis scriptin gerçek bir portföy lab çıktısıdır.

## Lab-Raporu
-   Hata kontrol basamak adımları
```bash
ifconfig en0 | grep status
ipconfig getifaddr en0
ping -c 2 $(route -n get default | awk '/gateway:/{print $2}')
ping -c 2 1.1.1.1
dig example.com +short
nc -zv -w 3 example.com 443
curl -sI https://example.com | head -1
```
```bash
        status: active
192.168.1.178
PING 192.168.1.1 (192.168.1.1): 56 data bytes
64 bytes from 192.168.1.1: icmp_seq=0 ttl=64 time=0.902 ms
64 bytes from 192.168.1.1: icmp_seq=1 ttl=64 time=0.963 ms

--- 192.168.1.1 ping statistics ---
2 packets transmitted, 2 packets received, 0.0% packet loss
round-trip min/avg/max/stddev = 0.902/0.932/0.963/0.030 ms
PING 1.1.1.1 (1.1.1.1): 56 data bytes
64 bytes from 1.1.1.1: icmp_seq=0 ttl=46 time=81.710 ms
64 bytes from 1.1.1.1: icmp_seq=1 ttl=46 time=79.505 ms

--- 1.1.1.1 ping statistics ---
2 packets transmitted, 2 packets received, 0.0% packet loss
round-trip min/avg/max/stddev = 79.505/80.607/81.710/1.103 ms
104.20.23.154
172.66.147.243
Connection to example.com port 443 [tcp/https] succeeded!
HTTP/2 200
```
---
---
-   Katman 1'de Hata örneği
```bash
networksetup -setairportpower en0 off
ifconfig en0 | grep status
ping -c 1 1.1.1.1
networksetup -setairportpower en0 on
```
```bash
Turning off the only airport interface found: en1
        status: inactive
PING 1.1.1.1 (1.1.1.1): 56 data bytes
ping: sendto: No route to host

--- 1.1.1.1 ping statistics ---
1 packets transmitted, 0 packets received, 100.0% packet loss
en0 is not a Wi-Fi interface.
Turning on the only airport interface found: en1
```
---
---
-    DNS sunucusu ve isim arızası farkı
dig @192.0.2.1 example.com +time=2 +tries=1
dig @1.1.1.1 example.com +short
dig @1.1.1.1 yok-boyle-bir-site-12345.com | grep status
```
```bash
; <<>> DiG 9.10.6 <<>> @192.0.2.1 example.com +time=2 +tries=1
; (1 server found)
;; global options: +cmd
;; connection timed out; no servers could be reached
172.66.147.243
104.20.23.154
;; ->>HEADER<<- opcode: QUERY, status: NXDOMAIN, id: 9793
```
---
---
- Ağ Teşhis Programının çalışması   
```bash
 chmod +x AgTeshis.sh

 ./AgTeshis.sh
```
```bash
1) Katman 1-2: arabirim
  [OK]   en0 aktif
2) Katman 3: IP adresi
  [OK]   IP: 192.168.1.178
3) Gateway
  [OK]   gateway 192.168.1.1 erisilebilir
4) Internet (IP ile)
  [OK]   1.1.1.1 erisilebilir
5) DNS
  [OK]   example.com cozuldu
6) Uygulama (HTTPS)
  [OK]   HTTPS 443 calisiyor
```
---
---
