
<div align="center">

## Neden CLI ve Packet Tracer?

</div>

* **IOS**: Cisco router ve switch'lerin işletim sistemi. Ona komut satırından (CLI) komut yazarsın.
* **Packet Tracer**: Cisco'nun ücretsiz ağ simülatörü. Sanal router, switch ve PC'leri sürükleyip bağlarsın; gerçek cihaz almadan CLI çalışırsın.
* Sunucu odasında da aynı mantık: **konsol kablosu** veya **SSH** ile cihaza girip komutla yönetirsin.

**Komut Terminali Modları** : Komut satırının sonundaki işaret hangi modda olduğunu söyler. Mod değiştirmeden her komutu yazamazsın.

![Ekran görüntüsü](<../Assets/ScreenShots/Ekran Resmi 2026-12-04 14.47.57.png>)

* **Terminal Mod Navigasyon**

    * **exit** bir mod geri
    * **end** doğrudan #(Ayrıcalık) moduna döner.
    * Komutlar kısaltılabilir (conf t, int g0/1) ve ? o modda geçerli komutları listeler.

**Terminal Komutları**

![Ekran görüntüsü](<../Assets/ScreenShots/Ekran Resmi 2026-12-05 07.45.44.png>)

**Görevler**<br>
○ Cihaza isim ver (hostname)<br>
○ Bir arabirime IP ver ve aç (ip address + no shutdown)<br>
○ show ip interface brief çalıştır<br>
○ Ayarı kaydet (copy running-config startup-config)<br>

---
* Ayarlamalar bölümü erişimi
```bash
Switch>enable                   // Ayrıcalıklı modu aktif eder. 
Switch#configure terminal       // Ghobal yapılandırmayı aktif eder. 
Switch(config)#                 // Tüm switch ayarları buradan yapılır. 
```
---
* Switch adını değiştirmek. 
```bash
Switch(config)#                 // Tüm switch ayarları buradan yapılır. 
Switch(config)#hostname SW1     // Switch'in adını değiştirmekte kullanılır.'
SW1(config)#                    // Switch ismi SW1 oldu. 
```
---
* Switch adını değiştirmek. 
```bash
Switch(config)#                 // Tüm switch ayarları buradan yapılır. 
Switch(config)#hostname SW1     // Switch'in adını değiştirmekte kullanılır. 
```
---
* Switch'in bir arayüz portuna IP numarası vermek. 
```bash
Switch(config)#                                             // Tüm switch ayarları buradan yapılır. 
Switch(config)#interface Fa0/1                              // Bağlantı arayüzü portunu aç. 
Switch(config-if)#no switchport                             // Portu Lvl2 modundan Lv3 moduna geçirir.
Switch(config-if)#                                          // Fa0/1 Portunun ayar konumumu. 
Switch(config-if)#ip address 192.168.10.2 255.255.255.0     // Porta IP atamak. 
Switch(config-if)#no shotdown                               // Portu aktif etmek.
```
---
* IP'lerin durumuna bakmak için
```bash
Switch>show ip interface brief
```
---
* Ayarları kaydetmek için
```bash
Switch#copy running-config startup-config
Destination filename [startup-config]? 
Building configuration...
[OK]
Switch#
```