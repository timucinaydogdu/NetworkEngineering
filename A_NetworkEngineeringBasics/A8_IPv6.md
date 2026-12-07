
<div align="center">

## IPv6

</div>

**IPv6** : IPv4 adreslemesi günümüz cihaz sayısına yetişemediği için geliştirilen protokoldür. 

* Adres yazılışı : 8 grup ve hergrup 4 hex(16bit) rakamdan oluşur. Adresleme 128 bittir. 
* Broadcast yerine, multicast kullanılır. 
* NAT gerekmez; her cihaz kendi genel adresini alabilir. 
* ARP yerine NDP (Neighbor Discovery) kullanılır. 

**Kısaltma Kuralları**

2001:0db8:0000:0000:0000:0000:0000:0001

1. Her gruptaki baştaki sıfırlar atılır. <br>
    -> 2001:db8:0:0:0:0:0:1 
2. Birbirini izleyen tamamen sıfır gruplar, bir kez :: ile değiştirilir <br>
    -> 2001:db8::1

**Önek Ağ ve Host detayları**

* 128 bitin ilk 64 adeti network, son 64 adetlik bit'i ise host kısmıdır. 

* **Öneklerin kullanım standartları.** 

![Ekran görüntüsü](<../Assets/ScreenShots/Ekran Resmi 2026-11-30 17.01.34.png>)

**Kullanım Yerleri**

![Ekran görüntüsü](<../Assets/ScreenShots/Ekran Resmi 2026-11-30 17.17.41.png>)

**Veri merkezinde IPv6**

* Çift yığın (dual stack): Cihaz aynı anda hem IPv4 hem IPv6 adresine sahiptir. Geçiş döneminin standardı.
* Her VLAN = bir /64. Daha küçük bölmeye (örneğin /120) genelde gerek duyulmaz ve SLAAC bozulur.
* Router linkleri: /127 (ya da /64 ayrılıp /127 kullanılır). Loopback: /128.
* Site planı: /48 bir veri merkezi sahasına; içindeki 16 bit, VLAN ve bölüm planlamasına: örneğin 0-ff arası sunucu, 100-1ff yönetim gibi anlamlı gruplar.
* İzleme ve kayıt: IPAM kayıtlarında IPv6 da bulunmalı; log ve firewall kuralları iki protokol için ayrı yönetilmeli.

## Bu aşamanın notları

* IPv6 = 128 bit, 8 grup × 4 hex rakam. 1 hex rakam = 4 bit.
* Kısaltma: baştaki sıfırlar atılır; ardışık sıfır gruplar bir kez :: olur (en uzun seri).
* Standart alt ağ /64: 64 bit ağ + 64 bit cihaz. Kuruma tipik /48 → 65.536 adet /64.
* Broadcast yok; multicast var. ARP yerine NDP (ICMPv6).
* 2000::/3 global · fe80::/10 link-local · fc00::/7 ULA · ::1 loopback · ff00::/8 multicast · 2001:db8::/32 dokümantasyon.
* Adres alma: SLAAC, DHCPv6 veya statik. Veri merkezinde çift yığın (dual stack) yaygın.
* Denetim: IPv6 varsayılan açık olduğundan güvenlik duvarı ve IPAM kaydı IPv6'yı da kapsamalı.

## Lab-Raporu
-   Cihazın IPv6 adresleri
```bash
ifconfig en0 | grep inet6
```
```bash
-> inet6 fe80::1057:e02:4430:68df%en0 prefixlen 64 secured scopeid 0x7
-> inet6 fde5:7eb9:d58b:4b02:416:4b1a:d36b:84c5 prefixlen 64 autoconf secured
-> inet6 2a02:4e0:2d36:379:14e0:fed0:a66f:13d6 prefixlen 64 autoconf secured
-> inet6 2a02:4e0:2d36:379:35e9:1d7c:52f:2dee prefixlen 64 autoconf temporary
```
---
---
-    Loopback ve IPv6 internet testi
```bash
ping6 -c 2 ::1
curl -s -6 https://api64.ipify.org; echo
dig AAAA example.com +short
```
```bash
PING6(56=40+8+8 bytes) ::1 --> ::1
16 bytes from ::1, icmp_seq=0 hlim=64 time=0.135 ms
16 bytes from ::1, icmp_seq=1 hlim=64 time=0.107 ms

--- ::1 ping6 statistics ---
2 packets transmitted, 2 packets received, 0.0% packet loss
round-trip min/avg/max/std-dev = 0.107/0.121/0.135/0.014 ms
2606:4700:10::xx:xx
2606:4700:10::xx:xx
```
---
---