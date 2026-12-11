<div align="center">

## Cisco Statik ve Default Rota

</div>

* Biçim: ip route <hedef ağ> <maske> <next hop IP>
* Next hop doğrudan bağlı bir ağdaki komşu router'ın IP'si olmalı (R1 için 10.0.0.2). Ulaşamıyorsa rota tabloya girmez.
* Statik rotanın varsayılan administrative distance (AD) değeri 1'dir (Ders 10).
* Floating static: sonuna AD yazarsan (örn. 200) rota yedek olur; asıl rota düşünce devreye girer.
* Dönüş rotası: trafik iki yönlüdür. R2 de 192.168.1.0/24'ü bilmiyorsa cevap dönemez ve ping başarısız olur.

## Ayar Senaryoları
* Next hop'a statik olarak ip yönlendirme yapılması.

![Ekran görüntüsü](<../Assets/ScreenShots/Ekran Resmi 2026-12-10 22.27.22.png>)

## 1. Gerekli cihazlar
 
| # | Cihaz | Packet Tracer'da nerede | Adet | Ad | Görevi |
|---|---|---|---|---|---|
| 1 | **2911** router | Network Devices > Routers | 2 | `R1`, `R2` | Statik rota burada yazılır. |
| 2 | **PC-PT** | End Devices > PC | 2 | `PC1`, `PC2` | Her LAN'dan bir test cihazı. |
| 3 | **2960-24TT** switch | Network Devices > Switches | 2 | `SW1`, `SW2` | Her LAN için bir switch. |

### Adres tablosu
 
| Cihaz | Arabirim | IP adresi | Subnet mask | Gateway |
|---|---|---|---|---|
| PC1 | Fa0 | `192.168.1.10` | `255.255.255.0` | `192.168.1.1` |
| PC2 | Fa0 | `192.168.2.10` | `255.255.255.0` | `192.168.2.1` |
| R1 | g0/0 | `192.168.1.1` | `255.255.255.0` | (yok) |
| R1 | g0/1 | `10.0.0.1` | `255.255.255.252` (/30) | (yok) |
| R2 | g0/1 | `10.0.0.2` | `255.255.255.252` (/30) | (yok) |
| R2 | g0/0 | `192.168.2.1` | `255.255.255.0` | (yok) |


### Cihaz Ayarlamaları
---
* Router1'e Isım verme
```bash
outer> enable
Router# configure terminal
Router(config)# hostname R1
R1(config)# 
```
---
* R1 IP ayarlamaları
```bash
R1(config)# interface gigabitEthernet 0/0
R1(config-if)# ip address 192.168.1.1 255.255.255.0
R1(config-if)# no shutdown
R1(config-if)# exit
R1(config)# interface gigabitEthernet 0/1
R1(config-if)# ip address 10.0.0.1 255.255.255.252
R1(config-if)# no shutdown
R1(config-if)# end
R1# show ip interface brief
```
**!** Eğer karşıdan sinyal alamazsa no shutdown'ın sonucu down olarak görünür. 

---
* R1'e statik rota tanımlamak
```bash
R1(config)# ip route 192.168.2.0 255.255.255.0 10.0.0.2
R1(config)# end
R1# show ip route
```
**!** kodun anlamı 192 ile baslayan adres için 10'lu adrese git demektir. <br>
**!** ip route 192.168.2.0 255.255.255.0 10.0.0.6 200 <- 200 AD dir. Yedek hattır.

---
* R1 Ayarları kaydetme
```bash
R1# copy running-config startup-config
```
---
---
* Router2'e Isım verme
```bash
outer> enable
Router# configure terminal
Router(config)# hostname R2
R1(config)# 
```
---
* R2 IP ayarlamaları
```bash
R2(config)# interface gigabitEthernet 0/0
R2(config-if)# ip address 192.168.2.1 255.255.255.0
R2(config-if)# no shutdown
R2(config-if)# exit
R2(config)# interface gigabitEthernet 0/1
R2(config-if)# ip address 10.0.0.2 255.255.255.252
R2(config-if)# no shutdown
R2(config-if)# end
R2# show ip interface brief
```
**!** Eğer karşıdan sinyal alamazsa no shutdown'ın sonucu down olarak görünür. 

---
* R2'e statik rota tanımlamak
```bash
R2(config)# ip route 192.168.1.0 255.255.255.0 10.0.0.1
R2(config)# end
R2# show ip route
```
**!** kodun anlamı 192 ile baslayan adres için 10'lu adrese git demektir. <br>
**!** ip route 192.168.2.0 255.255.255.0 10.0.0.6 200 <- 200 AD dir. Yedek hattır.

---
* R2 Ayarları kaydetme
```bash
R2# copy running-config startup-config
```