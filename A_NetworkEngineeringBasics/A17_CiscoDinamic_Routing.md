<div align="center">

## Cisco OSPF ile Dinamik Yönlendirme

</div>

**OSPF** : Temelde ağdaki routerların birbirlerini tanımasını sağlayan tanımlama kurallarıdır.  

* **Link-state**: her router, ağın haritasını (bağlantı durumlarını) komşularına anlatır. Herkes aynı haritaya sahip olunca her router kendi başına en kısa yolu hesaplar (SPF algoritması).
* **Cost (maliyet)**: yol seçimi ölçüsü. Cisco'da arabirim bant genişliğine bağlıdır: cost = referans bant / arabirim bant, varsayılan referans 100 Mbps. Düşük cost daha iyi.
* **AD 110** (Ders 10). Statik rota (1) OSPF'den (110) önce gelir.
* **Hello** paketleri multicast 224.0.0.5 adresine gider; komşuları bulur ve canlı tutar. Varsayılan hello 10 sn, dead 40 sn (broadcast ve point-to-point ağlarda).
* **Alan (area)**: büyük ağı bölmek için. Bu derste tek alan, area 0 (backbone).

## Ayar Senaryoları
* Routerların birbirlerini otomatik olarak tanıması ve en kısa rotayı bulmasıdır. 

![Ekran görüntüsü](<../Assets/ScreenShots/Ekran Resmi 2026-12-12 19.30.26.png>)

## 1. Gerekli cihazlar


| # | Cihaz | Packet Tracer'da nerede | Adet | Ad | Görevi |
|---|---|---|---|---|---|
| 1 | **2911** router | Network Devices > Routers | 2 | `R1`, `R2` | Statik rota burada yazılır. |
| 2 | **PC-PT** | End Devices > PC | 2 | `PC1`, `PC2` | Her LAN'dan bir test cihazı. |
| 3 | **2960-24TT** switch | Network Devices > Switches | 2 | `SW1`, `SW2` | Her LAN için bir switch. |

### Adres tablosu
 
| Cihaz | Arabirim | IP | Maske |
|---|---|---|---|
| R1 | g0/0 | `192.168.1.1` | `255.255.255.0` |
| R1 | g0/1 | `10.0.0.1` | `255.255.255.252` |
| R2 | g0/1 | `10.0.0.2` | `255.255.255.252` |
| R2 | g0/0 | `192.168.2.1` | `255.255.255.0` |
| PC1 | Fa0 | `192.168.1.10` | gateway `192.168.1.1` |
| PC2 | Fa0 | `192.168.2.10` | gateway `192.168.2.1` |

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
---
* R1'e OSPF'ı ayarlamak
```bash
R1(config)# router ospf 1
R1(config-router)# router-id 1.1.1.1
R1(config-router)# network 192.168.1.0 0.0.0.255 area 0
R1(config-router)# network 10.0.0.0 0.0.0.3 area 0
R1(config-router)# passive-interface gigabitEthernet 0/0
R1(config-router)# end
R1# show ip ospf neighbor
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
---
* R2'e statik rota tanımlamak
```bash
R2# configure terminal
R2(config)# router ospf 1
R2(config-router)# router-id 2.2.2.2
R2(config-router)# network 192.168.2.0 0.0.0.255 area 0
R2(config-router)# network 10.0.0.0 0.0.0.3 area 0
R2(config-router)# passive-interface gigabitEthernet 0/0
R2(config-router)# end
R2# show ip ospf neighbor
```
---
* R2 Ayarları kaydetme
```bash
R2# copy running-config startup-config
```