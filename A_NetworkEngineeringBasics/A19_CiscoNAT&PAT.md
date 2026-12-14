<div align="center">

## Cisco NAT ve PAT Komutları

</div>

* özel adresli cihazlar internete tek (veya birkaç) genel adresle çıkar. 
* **ip nat inside / outside**: bu işaret yoksa router hangi trafiği çevireceğini bilmez. En sık unutulan adımdır.
* **access-list 1**: "hangi iç adresler çevrilsin" listesidir; filtre değil. Wildcard maske kullanılır (Ders 18).
* **Dinamik NAT**: havuz bitince yeni cihaz çeviri alamaz; eski girişler zaman aşımıyla düşünce yer açılır.
* **PAT**: sondaki overload anahtar sözcüğü farkı yaratır. Ev ve ofis ağlarında standart olan budur.
* **Statik NAT** dışarıdan gelen bağlantıya da izin verir (**sunucu yayınlama**); dinamik NAT ve PAT'ta çeviri içeriden başlayan bağlantıyla oluşur.
NAT bir güvenlik duvarı değildir; güvenlik için ACL ve firewall kuralları ayrıca gerekir.

Terim	Anlamı	Örnek
Inside local	İçerideki cihazın iç adresi	192.168.1.10
Inside global	Aynı cihazın internette görünen adresi	203.0.113.2
Outside local	Dıştaki hedefin içeriden görünen adresi	198.51.100.7
Outside global	Dıştaki hedefin gerçek adresi

| # | Terim | Anlamı| Örnek |
|---|---|---|---|
| 1 | Inside | local | İçerideki cihazın iç adresi	192.168.1.10 |
| 2 | Inside| global | Aynı cihazın internette görünen adresi	203.0.113.2 |
| 3 | Outside | local | Dıştaki hedefin içeriden görünen adresi	198.51.100.7 |
| 4 | Outside | global | Dıştaki hedefin gerçek adresi |

## Ayar Senaryoları
* NAT İç ve dış adres değişimleri 

![Ekran görüntüsü](<../Assets/ScreenShots/Ekran Resmi 2026-12-14 08.28.50.png>)

## Gerekli cihazlar ve topoloji
 
| Cihaz | Ad | Görevi |
|---|---|---|
| 2911 router | `R1` | İç LAN'ın çıkış kapısı. NAT burada yapılır. |
| 2911 router | `R2` | "İnternet" rolünde. Genel adresli bir hedef barındırır. |
| 2960 switch | `SW1` | LAN 1 için. |
| PC-PT × 2 | `PC1`, `PC2` | İç ağdaki cihazlar. |
| Loopback | R2 üzerinde | Simüle edilmiş internet sunucusu: `198.51.100.7`. |

### Adresleme
 
| Cihaz | Arabirim | IP | Maske | Rol |
|---|---|---|---|---|
| PC1 | Fa0 | `192.168.1.10` | `255.255.255.0` | iç, gateway `192.168.1.1` |
| PC2 | Fa0 | `192.168.1.11` | `255.255.255.0` | iç, gateway `192.168.1.1` |
| R1 | g0/0 | `192.168.1.1` | `255.255.255.0` | iç (inside) |
| R1 | g0/1 | `10.0.0.1` | `255.255.255.252` | dış (outside) |
| R2 | g0/1 | `10.0.0.2` | `255.255.255.252` | "internet" tarafı |
| R2 | Loopback0 | `198.51.100.7` | `255.255.255.255` | "internet" sunucusu |

### Cihaz Ayarlamaları
* Port IP'lendirmeleri daha önce yapılanlarla aynı olduğu için tekrar yazılmadı. 
---
* R1 - OSPF'yi kaldır ve statik rotaları kur
```bash
R1> enable
R1# configure terminal
R1(config)# no router ospf 1
R1(config)# ip route 0.0.0.0 0.0.0.0 10.0.0.2
R1(config)# end
R1# show ip route
```
---
* R2 - OSPF'yi kaldır ve Loopback'i kur
```bash
R2> enable
R2# configure terminal
R2(config)# no router ospf 1
R2(config)# interface loopback 0
R2(config-if)# ip address 198.51.100.7 255.255.255.255
R2(config-if)# exit
R2(config)# ip route 203.0.113.8 255.255.255.248 10.0.0.1
R2(config)# end
R2# show ip route
```
| Satır | Ne yapar? |
|---|---|
| `ip route 0.0.0.0 0.0.0.0 10.0.0.2` | R1, bilmediği her şeyi "internet"e (R2) gönderir. |
| `interface loopback 0` | R2'de sanal bir arabirim. İnternet sunucusunu temsil eder. |
| `ip route 203.0.113.8 255.255.255.248 10.0.0.1` | NAT havuzuna dönüş rotası. R2 bu genel adreslere cevabı R1'e yollar. |
---
* R1 - NAT kurulumu
```bash
R1(config)# interface gigabitEthernet 0/0
R1(config-if)# ip nat inside
R1(config-if)# exit
R1(config)# interface gigabitEthernet 0/1
R1(config-if)# ip nat outside
R1(config-if)# exit
R1(config)# access-list 1 permit 192.168.1.0 0.0.0.255
R1(config)# ip nat inside source list 1 interface gigabitEthernet 0/1 overload
R1(config)# end
```
| Komut | Ne yapar? |
|---|---|
| `ip nat inside` | İç arabirimi işaretler. Router hangi tarafın iç olduğunu bu sayede bilir. |
| `ip nat outside` | Dış arabirimi işaretler. |
| `access-list 1 permit 192.168.1.0 0.0.0.255` | Hangi iç adreslerin çevrileceğini söyler. Filtre değil, seçim listesidir (Ders 18). |
| `ip nat inside source list 1 interface g0/1 overload` | ACL 1'e uyan iç adresleri, R1'in g0/1 genel adresiyle çevirir. `overload` = PAT. |
---

* R1 - Dış IP'den direk bilgisayara ulaşmak (**Sunucu tipi**)
```bash
R1(config)# ip nat inside source static 192.168.1.10 203.0.113.10
R1(config)# end
R1# show ip nat translations
```
| Komut | Ne yapar? |
|---|---|
| `ip nat inside` | İç arabirimi işaretler. Router hangi tarafın iç olduğunu bu sayede bilir. |
| `ip nat outside` | Dış arabirimi işaretler. |
| `access-list 1 permit 192.168.1.0 0.0.0.255` | Hangi iç adreslerin çevrileceğini söyler. Filtre değil, seçim listesidir (Ders 18). |
| `ip nat inside source list 1 interface g0/1 overload` | ACL 1'e uyan iç adresleri, R1'in g0/1 genel adresiyle çevirir. `overload` = PAT. |
---
