<div align="center">

## Cisco NAT ve PAT Komutları

</div>

* Switch'leri yedekli (birden çok kabloyla) bağlarsan bir kablo koptuğunda ağ ayakta kalır. Ama yedeklilik Katman 2'de bir döngü (loop) yaratır ve döngü ağı çökertir. 
* STP döngüyü kapatır, EtherChannel ise birden çok kabloyu tek kablo gibi birleştirir.

| Kavram | Basit anlamı | Benzetme |
|---|---|---|
| **Döngü (loop)** | Switch'ler arasında kapalı bir yol. | Üç evi birbirine bağlayan çember. |
| **Broadcast storm** | Döngüde broadcast'in sonsuza dek çoğalması. Ağ kilitlenir. | Çemberde dönen bir haber, her turda çoğalır. |
| **STP** | Döngüyü bloklayarak ağı bir ağaç gibi çalıştıran protokol. | Trafik polisi, bazı yolları kapatır. |
| **Root bridge** | Ağacın kökü. Tüm kararlar buradan başlar. | Kasabanın merkezi meydanı. |
| **Bridge ID** | Priority + MAC. En düşük olan root olur. | Meydanı kim kazanır: önce rütbe (priority), eşitse kayıt numarası (MAC). |
| **Root port** | Root'a en ucuz yolu veren port. Her switch'te bir tane. | Meydana giden en kısa yol. |
| **Designated port** | Her bağlantıda root'a daha yakın taraftaki port. | Bağlantının açık tarafı. |
| **Blocked (ALT)** | Ne root ne designated olan, kapalı port. | Kapalı tabela. |
| **EtherChannel** | Birden çok kabloyu tek mantıksal bağlantı gibi birleştirme. | Aynı yola üç şerit açmak, tek yol gibi görünür. |

### **Root Port Maliyeti**
|Hız| STP Maliyeti|
|---|---|
|10 Mbps|100|
|100 Mbps|19|
|1 Gbps|4|
|10 Gbps|2|

## Ayar Senaryoları
* Üçgen switch döngüsünde sistemi ayakta tutmak.

![Ekran görüntüsü](<../Assets/ScreenShots/Ekran Resmi 2026-12-14 19.49.03.png>)

## 1. Gerekli cihazlar ve topoloji
 
| Cihaz | Ad | Görevi |
|---|---|---|
| 2960-24TT | `SW1` | Çekirdek, root olacak |
| 2960-24TT | `SW2` | Dağıtım |
| 2960-24TT | `SW3` | Dağıtım |
| PC-PT × 2 | `PC1`, `PC2` | Test cihazları |

 
| Cihaz | IP | Maske | Gateway |
|---|---|---|---|
| PC1 | `192.168.1.10` | `255.255.255.0` | boş |
| PC2 | `192.168.1.11` | `255.255.255.0` | boş |

### Cihaz Ayarlamaları
---
* Üç Switch - İsim ve trunk ayarlaması
```bash
Switch> enable
Switch# configure terminal
Switch(config)# hostname SW1
SW1(config)# interface range gigabitEthernet 0/1 - 2
SW1(config-if-range)# switchport mode trunk
SW1(config-if-range)# exit
SW1(config)# end
```
* SW2 ve SW3 için aynı komutları, hostname'leri değiştirilecek.
 
| Komut | Ne yapar? |
|---|---|
| `interface range gigabitEthernet 0/1 - 2` | İki portu tek seferde seçer. Arada boşluk olmalı. |
| `switchport mode trunk` | Portları çoklu VLAN taşıyan trunk yapar. |

---
* Üç Switch - Ayarların kontrol edilmesi
```bash
SW1# show interfaces trunk
```
---
* STP'nin kontrol edilmesi (Root olan switch bulunur.)

```bash
SW1# show spanning-tree vlan 1
```
 
**Beklenen çıktı**
 
```
VLAN0001
  Spanning tree enabled protocol ieee
  Root ID    Priority    32769
             Address     <en düşük MAC'li switch>
             This bridge is the root   (yalnızca root'ta)
```
 
| Alan | Anlamı |
|---|---|
| `Priority 32769` | Varsayılan 32768 + VLAN ID 1. |
| `Address` | Root'un MAC adresi. Bu, root'u belirleyen son hakemdir. |
| `This bridge is the root` | Bu switch root ise bu satır görünür. |
---
* Belirli bir switch'in root seçilmesi (Belirsizliği engellemek ve kolaylık sağlamak için)
```bash
SW1(config)# spanning-tree vlan 1 root primary
SW1(config)# end
```
---
* PortFast ve BPGuard uygulaması
```bash
SW2(config)# interface fastEthernet 0/1
SW2(config-if)# spanning-tree portfast
SW2(config-if)# spanning-tree bpduguard enable
SW2(config-if)# end
```
| Komut | Ne yapar? |
|---|---|
| `spanning-tree portfast` | Port hemen açılır, listening/learning beklenmez. Sadece uç cihaza bağlı portta kullanılır. |
| `spanning-tree bpduguard enable` | PC için ayrılmış bir port'a switch takılmasını engeller. |

## EtherChannel kur (SW1 ↔ SW2)
* **Amaç**: SW1 ile SW2 arasında iki kabloyu tek mantıksal bağlantıya çevirmek. STP bunu tek bağlantı gibi görecek.
* Kablonunun birisi kopsa bile sorun olmayacak. 
* STP maliyetine göre blocklu portlar değişebilir. Port hız maliyeti önemli.

![Ekran görüntüsü](<../Assets/ScreenShots/Ekran Resmi 2026-12-16 11.02.30.png>)

---
* Switch 1 in portlarının tek gruba alınması.
```bash
SW1(config)# interface range fastEthernet 0/23 - 24
SW1(config-if-range)# channel-group 1 mode active
SW1(config-if-range)# exit
SW1(config)# interface port-channel 1
SW1(config-if)# switchport mode trunk
SW1(config-if)# end
```
---
* Switch 2 nin portlarının tek gruba alınması.
```bash
SW2(config)# interface range fastEthernet 0/23 - 24
SW2(config-if-range)# channel-group 1 mode active
SW2(config-if-range)# exit
SW2(config)# interface port-channel 1
SW2(config-if)# switchport mode trunk
SW2(config-if)# end
```
| Komut | Ne yapar? |
|---|---|
| `channel-group 1 mode active` | Portları Port-channel 1'e katar. `active`: LACP müzakeresini başlatır. |
| `interface port-channel 1` | Mantıksal bağlantıyı düzenlemeye açar. Trunk ayarı burada yapılır. |
---
* Ether çhannel rapor kodları. 
```bash
SW1# show etherchannel summary
SW1# show spanning-tree vlan 1
```