
<div align="center">

## Neden CLI ve Packet Tracer?

</div>

* **IOS**: Cisco router ve switch'lerin işletim sistemi. Ona komut satırından (CLI) komut yazarsın.
* **Packet Tracer**: Cisco'nun ücretsiz ağ simülatörü. Sanal router, switch ve PC'leri sürükleyip bağlarsın; gerçek cihaz almadan CLI çalışırsın.
* Sunucu odasında da aynı mantık: **konsol kablosu** veya **SSH** ile cihaza girip komutla yönetirsin.

**Komut Terminali Modları** : Komut satırının sonundaki işaret hangi modda olduğunu söyler. Mod değiştirmeden her komutu yazamazsın.

* **Terminal Mod Navigasyonu**

![Ekran görüntüsü](<../Assets/ScreenShots/Ekran Resmi 2026-12-07 17.04.05.png>)

## Ayar Senaryoları
**Gerekli cihazlar**
 
| # | Cihaz | Packet Tracer'da nerede | Adet | Adı (hostname) | Neden gerekli |
|---|---|---|---|---|---|
| 1 | **2960-24TT** switch | Network Devices > Switches | 1 | `SW1` | Lab switch'i. Konsol ayarı burada yapılacak. |
| 2 | **2911** router | Network Devices > Routers | 1 | `R1` | Port IP'si verme alıştırması için. Switch portlarına IP verilmez, router portlarına verilir. |
| 3 | **PC-PT** | End Devices > PC | 2 | `PC1`, `PC2` | Ağın istemci cihazları. |

![Ekran görüntüsü](<../Assets/ScreenShots/Ekran Resmi 2026-12-07 17.22.04.png>)


### Adres tablosu
 
| Cihaz | Arabirim | IP adresi | Subnet mask | Gateway |
|---|---|---|---|---|
| PC1 | Fa0 | `192.168.10.10` | `255.255.255.0` | `192.168.10.1` |
| PC2 | Fa0 | `192.168.10.11` | `255.255.255.0` | `192.168.10.1` |
| SW1 | VLAN 1 (yönetim) | `192.168.10.2` | `255.255.255.0` | `192.168.10.1` |
| R1 | Gi0/0 | `192.168.10.1` | `255.255.255.0` | (yok, R1 gateway'in kendisi) |

### Cihaz Ayarlamaları
* Switch İsim yapılandırması
```bash
Switch> enable
Switch# configure terminal
Switch(config)# hostname SW1
```
---
* Switch IP Yapılandırması
```bash
SW1(config)# interface vlan 1
SW1(config-if)# ip address 192.168.10.2 255.255.255.0
SW1(config-if)# no shutdown
SW1(config-if)# exit
```
---
* Switch Gateway Yapılandırması
```bash
SW1(config)# ip default-gateway 192.168.10.1
SW1(config)# end
```
---
* Switch IP Raporlanması
```bash
SW1# show ip interface brief
```
---
* Switch Ayarların kaydedilmesi
```bash
SW1# copy running-config startup-config
```
---
* Router İsim yapılandırması
```bash
Router> enable
Router# configure terminal
Router(config)# hostname R1
```
---
* Router IP yapılandırması
```bash
R1(config)# interface gigabitEthernet 0/0
R1(config-if)# description Link to SW1
R1(config-if)# ip address 192.168.10.1 255.255.255.0
R1(config-if)# no shutdown
R1(config-if)# exit
R1(config)# end
```
---
* Router IP Raporlaması
```bash
R1# show ip interface brief
```
---
* Router Ayar Kaydedilmesi
```bash
R1# copy running-config startup-config
```