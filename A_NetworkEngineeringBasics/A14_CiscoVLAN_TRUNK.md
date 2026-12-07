
<div align="center">

## Cisco VLAN & TRUNK

</div>
**VLAN**(Sanal Ağ Oluşturmak) : Fiziksel bir switch'in birden çok mantıksal ağa bölünmesidir. Oluşturulan ağlar birbirini göremezler.

* Yeni switch'te tüm portlar VLAN 1'dedir (varsayılan).
* Olmayan bir VLAN'ı porta atarsan çoğu switch VLAN'ı sessizce oluşturur; yine de önce vlan 10 ile bilerek oluştur.
* Native VLAN: trunk'ta etiketsiz (tag'siz) geçen VLAN. İki ucta aynı olmalı; uyumsuzluk sorun ve güvenlik riskidir.
* Eski bazı modellerde trunk için önce switchport trunk encapsulation dot1q gerekir; 2960 serisinde yalnızca 802.1Q olduğu için gerekmez.
* Bir VLAN'ı silersen ona bağlı portlar inaktif olur; önce portları taşı.

**Terminal Komutları**

![Ekran görüntüsü](<../Assets/ScreenShots/Ekran Resmi 2026-12-05 08.48.10.png>)

**Görevler**<br>
○ VLAN 10'u SALES adıyla oluştur<br>
○ VLAN 20'yi SERVERS adıyla oluştur<br>
○ f0/1'i access yapıp VLAN 10'a ata<br>
○ f0/2'yi access yapıp VLAN 20'ye ata<br>
○ g0/1'i trunk yap<br>
○ show vlan brief veya show interfaces trunk çalıştır<br>
○ Ayarı kaydet<br>

---
* ○ VLAN 10'u SALES adıyla oluştur<br>
```bash
SW1> enable
SW1# configure terminal
SW1(config)# vlan 10
SW1(config-vlan)# name SALES
SW1(config-vlan)# exit
```
---
* ○ VLAN 20'yi SERVERS adıyla oluştur<br>
```bash
SW1(config)# vlan 20
SW1(config-vlan)# name SERVERS
SW1(config-vlan)# exit
```
* ○ f0/1'i access yapıp VLAN 10'a ata<br>
```bash
SW1(config)# interface f0/1
SW1(config-if)# switchport access vlan 10
SW1(config-if)# exit
```
* ○ f0/2'i access yapıp VLAN 20'a ata<br>
```bash
SW1(config)# interface f0/2
SW1(config-if)# switchport access vlan 20
SW1(config-if)# exit
```
* ○ g0/1'i trunk yap<br>
```bash
SW1(config)# interface g0/1
SW1(config-if)# switchport mode trunk
SW1(config-if)# end
```
* ○ show vlan brief veya show interfaces trunk çalıştır<br>
```bash
SW1# show vlan brief
SW1# show interface trunk
```
* ○ Ayarı kaydet<br>
```bash
SW1# copy running-config startup-config
```
