<div align="center">

## Cisco VLAN ROUTING

</div>

* Switch'in router'a giden portu trunk olur (iki VLAN'ın trafiği aynı kabloda, etiketli).
* Router'ın fiziksel arabirimi (g0/0) alt arabirimlere bölünür: g0/0.10 VLAN 10, g0/0.20 VLAN 20.
* Her alt arabirim, o VLAN'ın gateway'idir: PC'lerin varsayılan ağ geçidi o IP olur.
* PC10 → PC20: paket gateway'e (g0/0.10) gelir, router rota tablosuna bakar, g0/0.20'den VLAN 20 etiketiyle geri çıkar. Aynı kabloyu iki kez kullanır; "çubuk üzerinde" benzetmesi buradan.
* Sıra önemli: önce encapsulation dot1q <vlan>, sonra ip address. Tersini yaparsan IOS hata verir.
* Fiziksel arabirimde IP olmaz; yalnızca no shutdown yazılır.
* Native VLAN kullanıyorsan alt arabirimde encapsulation dot1q 99 native yazılır.


## Ayar Senaryoları
* Router tekport üzerinden VLAN'ları yönlendirme

![Ekran görüntüsü](<../Assets/ScreenShots/Ekran Resmi 2026-12-09 15.09.56.png>)

## Gerekli cihazlar
 
| # | Cihaz | Packet Tracer'da nerede | Adet | Ad | Görevi |
|---|---|---|---|---|---|
| 1 | **2960-24TT** switch | Network Devices > Switches | 1 | `SW1` | VLAN ve trunk burada. |
| 2 | **2911** router | Network Devices > Routers | 1 | `R1` | VLAN'lar arası yönlendirme. |
| 3 | **PC-PT** | End Devices > PC | 2 | `PC1`, `PC2` | Test cihazları. |


### Adres tablosu
 
| Cihaz | Arabirim | VLAN | IP adresi | Subnet mask | Gateway |
|---|---|---|---|---|---|
| PC1 | Fa0 | 10 | `192.168.10.10` | `255.255.255.0` | `192.168.10.1` |
| PC2 | Fa0 | 20 | `192.168.20.10` | `255.255.255.0` | `192.168.20.1` |
| R1 | Gi0/0.10 | 10 | `192.168.10.1` | `255.255.255.0` | (yok) |
| R1 | Gi0/0.20 | 20 | `192.168.20.1` | `255.255.255.0` | (yok) |

### Cihaz Ayarlamaları
---
* SW1 Isım verme
```bash
Switch> enable
Switch# configure terminal
Switch(config)# hostname SW1
```
---
* SW1 VLAN Tanımlamaları
```bash
SW1(config)# vlan 10
SW1(config-vlan)# name SALES
SW1(config-vlan)# exit
SW1(config)# vlan 20
SW1(config-vlan)# name SERVERS
SW1(config-vlan)# exit
```
---
* SW1 Interface erişimlerinin ayarlanması
```bash
SW1(config)# interface fastEthernet 0/1
SW1(config-if)# switchport mode access
SW1(config-if)# switchport access vlan 10
SW1(config-if)# exit
SW1(config)# interface fastEthernet 0/2
SW1(config-if)# switchport mode access
SW1(config-if)# switchport access vlan 20
SW1(config-if)# exit
SW1(config)# interface gigabitEthernet 0/1
SW1(config-if)# switchport mode trunk
SW1(config-if)# switchport trunk allowed vlan 10,20
SW1(config-if)# end
```
---
* SW1 Raporlamaları
```bash
SW1# show vlan brief
SW1# show interfaces trunk
```
---
* Router adlandırması 
```bash
Router> enable
Router# configure terminal
Router(config)# hostname R1
```
---
* R1 Portun erişime açılması
```bash
R1(config)# interface gigabitEthernet 0/0
R1(config-if)# no shutdown
R1(config-if)# exit
```
---
* R1 Port Alt VLAN'ların oluşturulması
```bash
R1(config)# interface gigabitEthernet 0/0.10
R1(config-subif)# encapsulation dot1q 10
R1(config-subif)# ip address 192.168.10.1 255.255.255.0
R1(config-subif)# exit
R1(config)# interface gigabitEthernet 0/0.20
R1(config-subif)# encapsulation dot1q 20
R1(config-subif)# ip address 192.168.20.1 255.255.255.0
R1(config-subif)# exit
R1(config)# end
```
---
* R1 Raporlamaları 
```bash
R1# show ip interface brief
R1# show ip route
```
