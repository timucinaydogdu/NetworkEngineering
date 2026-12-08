<div align="center">

## Cisco Statik ve Default Rota

</div>

* Biçim: ip route <hedef ağ> <maske> <next hop IP>
* Next hop doğrudan bağlı bir ağdaki komşu router'ın IP'si olmalı (R1 için 10.0.0.2). Ulaşamıyorsa rota tabloya girmez.
* Statik rotanın varsayılan administrative distance (AD) değeri 1'dir (Ders 10).
* Floating static: sonuna AD yazarsan (örn. 200) rota yedek olur; asıl rota düşünce devreye girer.
* Dönüş rotası: trafik iki yönlüdür. R2 de 192.168.1.0/24'ü bilmiyorsa cevap dönemez ve ping başarısız olur.

**Görevler**<br>
○ Rota yokken ping 192.168.2.10 dene (başarısız olmalı)<br>
○ 192.168.2.0/24 için statik rota ekle (next hop 10.0.0.2)<br>
○ Ping tekrar: başarılı olmalı<br>
○ Default route ekle (0.0.0.0 0.0.0.0 10.0.0.2)<br>
○ show ip route ile S ve S* satırlarını gör<br>
○ Ayarı kaydet<br>

---
* Ping atmak　Rotasızken(Başarısız olacak)
```bash
R1> enable
R1# ping 192.168.2.10
```
---
* Statik rota ayarlanması 
```bash
R1# configure terminal
R1(config)# ip route 192.168.2.0 255.255.255.0 10.0.0.2
R1(config)# end
```
---
* Default rota eklemek
```bash
R1# configure terminal
R1(config)# ip route 0.0.0.0 0.0.0.0 10.0.0.2
R1(config)# end
```
---
* IP rota tablosunu göster.
```bash
R1# show ip route
```
---
* Ayarları kaydet.
```bash
R1# copy running-config startup-config
```
