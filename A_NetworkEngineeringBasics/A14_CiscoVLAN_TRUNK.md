
<div align="center">

## Cisco VLAN & TRUNK

</div>
**VLAN**(Sanal Ağ Oluşturmak) : Fiziksel bir switch'in birden çok mantıksal ağa bölünmesidir. Oluşturulan ağlar birbirini göremezler.

* Yeni switch'te tüm portlar VLAN 1'dedir (varsayılan).
* Olmayan bir VLAN'ı porta atarsan çoğu switch VLAN'ı sessizce oluşturur; yine de önce vlan 10 ile bilerek oluştur.
* Native VLAN: trunk'ta etiketsiz (tag'siz) geçen VLAN. İki ucta aynı olmalı; uyumsuzluk sorun ve güvenlik riskidir.
* Eski bazı modellerde trunk için önce switchport trunk encapsulation dot1q gerekir; 2960 serisinde yalnızca 802.1Q olduğu için gerekmez.
* Bir VLAN'ı silersen ona bağlı portlar inaktif olur; önce portları taşı.

## Ayar Senaryoları
* Routersız iç ağ ayar kurulumu. 
### Gerekli cihazlar
 
| # | Cihaz | Packet Tracer'da nerede | Adet | Hostname | Görevi |
|---|---|---|---|---|---|
| 1 | **2960-24TT** switch | Network Devices > Switches | 2 | `SW1`, `SW2` | VLAN ve port ayarları burada yapılır. |
| 2 | **PC-PT** | End Devices > PC | 4 | `PC1`, `PC2`, `PC3`, `PC4` | Test cihazları. |

![Ekran görüntüsü](<../Assets/ScreenShots/Ekran Resmi 2026-12-09 10.39.20.png>)

### Adres tablosu
 
| Cihaz | Port | VLAN | IP adresi | Subnet mask | Gateway |
|---|---|---|---|---|---|
| PC0 | Fa0 | 10 (SALES) | `192.168.10.10` | `255.255.255.0` | boş |
| PC2 | Fa0 | 10 (SALES) | `192.168.10.11` | `255.255.255.0` | boş |
| PC1 | Fa0 | 20 (SERVERS) | `192.168.20.10` | `255.255.255.0` | boş |
| PC3 | Fa0 | 20 (SERVERS) | `192.168.20.11` | `255.255.255.0` | boş |

### Cihaz Ayarlamaları
---
* Switch 1 İsim Yapılandırması
```bash
Switch> enable
Switch# configure terminal
Switch(config)# hostname SW1
```
---
* Switch 1 VLAN Yapılandırması
```bash
SW1(config)# vlan 10
SW1(config-vlan)# name SALES
SW1(config-vlan)# exit
SW1(config)# vlan 20
SW1(config-vlan)# name SERVERS
SW1(config-vlan)# exit
SW1(config)# end
```
---
* Switch 1 VLAN Raporlanması
```bash
SW1# show vlan brief
```
---
* Switch 1 Port Erişimlerinin Yapılandırması
```bash
SW1(config)# interface Fa0/1
SW1(config-if)# switchport mode access
SW1(config-if)# switchport access vlan 10
SW1(config-if)# exit
SW1(config)# interface Fa0/2
SW1(config-if)# switchport mode access
SW1(config-if)# switchport access vlan 20
SW1(config-if)# exit
```
---
* Switch 1 <> Switch 2 Trunk Yapılandırması
```bash
SW1(config)# interface Gig0/1
SW1(config-if)# switchport mode trunk
SW1(config-if)# switchport trunk allowed vlan 10,20
SW1(config-if)# exit
SW1(config)# end
```
---
* Switch 1 Trunk Raporlanması
```bash
SW1# show interfaces trunk
```
---
* Switch 1 Ayarların Kaydedilmesi
```bash
SW1# copy running-config startup-config
```

---
* Switch 2 İsim Yapılandırması
```bash
Switch> enable
Switch# configure terminal
Switch(config)# hostname SW2
```
---
* Switch 2 VLAN Yapılandırması
```bash
SW2(config)# vlan 10
SW2(config-vlan)# name SALES
SW2(config-vlan)# exit
SW2(config)# vlan 20
SW2(config-vlan)# name SERVERS
SW2(config-vlan)# exit
SW2(config)# end
```
---
* Switch 2 VLAN Raporlanması
```bash
SW2# show vlan brief
```
---
* Switch 2 Port Erişimlerinin Yapılandırması
```bash
SW2(config)# interface Fa0/2
SW2(config-if)# switchport mode access
SW2(config-if)# switchport access vlan 10
SW2(config-if)# exit
SW2(config)# interface Fa0/3
SW2(config-if)# switchport mode access
SW2(config-if)# switchport access vlan 20
SW2(config-if)# exit
```
---
* Switch 1 <> Switch 2 Trunk Yapılandırması
```bash
SW2(config)# interface Gig0/1
SW2(config-if)# switchport mode trunk
SW2(config-if)# switchport trunk allowed vlan 10,20
SW2(config-if)# exit
SW2(config)# end
```
---
* Switch 2 Trunk Raporlanması
```bash
SW2# show interfaces trunk
```
---
* Switch 2 Ayarların Kaydedilmesi
```bash
SW2# copy running-config startup-config
```