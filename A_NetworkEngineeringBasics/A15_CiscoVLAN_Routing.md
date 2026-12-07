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

## Router & L3 Switch Farkı 

![Ekran görüntüsü](<../Assets/ScreenShots/Ekran Resmi 2026-12-07 06.56.43.png>)

**Terminal Komutları**

**Görevler**<br>
○ g0/0'ı aç (no shutdown)<br>
○ g0/0.10: dot1q 10 ve 192.168.10.1/24<br>
○ g0/0.20: dot1q 20 ve 192.168.20.1/24<br>
○ show ip route çalıştır<br>
○ Ayarı kaydet<br>

---
* g0/0 portunu açar. 
```bash
R1> enable
R1# 
R1# config terminal
R1(config)# 
R1(config)# interface g0/0
R1(config-if)# no shutdown
R1(config-if)# exit
```
* VLAN 10 Alt arabirim kurulumu
```bash
R1(config)# interface g0/0.10
R1(config-subif)# encapsulation dot1q 10
R1(config-subif)# ip address 192.168.10.1 255.255.255.0
R1(config-subif)# exit
```
* VLAN 20 Alt arabirim kurulumu
```bash
R1(config)# interface g0/0.20
R1(config-subif)# encapsulation dot1q 20
R1(config-subif)# ip address 192.168.20.1 255.255.255.0
R1(config-subif)# exit
```
* IP yönlendirmesini listeleme
```bash
R1(config)# end
R1# show ip route
```
* Ayarların kayıt edilmesi
```bash
R1# copy running-config startup-config
```
