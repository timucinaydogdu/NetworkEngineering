
<div align="center">



</div>

* **Subnetting** : Mevcut ağın, alt ağ kategorilerine bölerek ayrıştırılmasıdır. 
* Sebepleri ; 

    * Ağ içi broadcast ve flood mesajlarını belli gruplara ayırarak ağ yapısının rahatlatılması. 
    * Departmanların kendi ağ gruplarını oluşturmak. 
    * Adres sayısını verimli kullanmak. 
    * Ağ için arıza kontrol kolaylığı. 

**IP/SubMask** : Networkte ayrıştırmalar IP numaraları ve SubnetMask'lar üzerinden yapılıyor. Subnettin belirtilen bit sayısının 8 bölümünden kalan ile host sayıları ayrıştırılır. 

![Ekran görüntüsü](<../Assets/ScreenShots/Ekran Resmi 2026-11-29 06.51.08.png>)

![Ekran görüntüsü](<../Assets/ScreenShots/Ekran Resmi 2026-11-29 06.53.41.png>)

**Subnet Limitlerinin Hesaplanması**

![Ekran görüntüsü](<../Assets/ScreenShots/Ekran Resmi 2026-11-29 07.08.02.png>)

**Subnet Alıştırma**
https://subnetipv4.com/

## Eşit aralıkla Subnet oluşturulmak

* Bölünmek istenilen alt ağ sayısı kadar bit ayrılır. Ayrılan her bir bit $2^x$ nin kuvveti adedince alt ağ oluşturur. $2^x$ - 2 adette hostu oluşturulabilir. 

![Ekran görüntüsü](<../Assets/ScreenShots/Ekran Resmi 2026-11-29 08.16.50.png>)

## VLSM - Hostlara göre Subnetting

* Host büyüklüklerine göre alt ağ adres gruplarının ayarlanmasıdır. 

    * Host adeti $2^n$ şeklinde kapsayacak şekilde belirlenir. 
    * Host sayısı büyükten > küçüğe sıralanır. 
    * Her alt ağa kendi boyutuna uygun önek vermek. 
    * Ağ başlangınç bitişlerine dikkat etmek. 

![Ekran görüntüsü](<../Assets/ScreenShots/Ekran Resmi 2026-11-29 15.48.31.png>)

**IP Çakışmaları** : En sık yapılan hatalardan IP çakışmaları. Verilen IP nin başka bir network alanına dahil olarak hata üretmesi.  


## Bu aşamanın notları
* Subnetting: büyük ağı bölmek. Daha az broadcast, daha çok güvenlik, adres tasarrufu.
* IP AND maske = ağ adresi. Host bitleri hep 0 → ağ adresi, hep 1 → broadcast.
* Blok yöntemi: ilginç oktet bul → blok = 256 − maske oktet → ağ = en yakın alt blok katı → broadcast = sonraki ağ − 1.
* Host aralığı: ağ + 1 ile broadcast − 1. Host sayısı: 2h − 2.
* Tablo: /25 128 · /26 64 · /27 32 · /28 16 · /29 8 · /30 4 (blok boyutları).
* Aynı ağda mı? İki IP'yi aynı maskeyle AND'le; sonuçlar eşitse aynı ağ.
* Gerçekte: /30 router linkleri, /29 DMZ, /28 yönetim, /24 sunucu VLAN, /32 loopback.
* VLSM: aynı bloğu farklı uzunlukta öneklerle, ihtiyaca göre bölmek. Adres israfını önler.
* Önek bulma: host + 2 → kapsayan 2'nin kuvveti → 32 − host bit sayısı.
* Sıra: büyükten küçüğe. Her alt ağ kendi blok boyutunun katında başlar.
* Router bağlantısı /30 (ya da /31), küçük ihtiyaç /28–/29, standart sunucu VLAN /24.
* Çakışma = iki alt ağın adres aralıkları kesişmesi. Denetimde ilk aranan hata.
* İyi plan: boş rezerv bırakır, her alt ağın amacını yazar (IPAM).


## Lab-Raporu
- IP calc uygulaması
```bash
brew install ipcalc
ipcalc 192.168.1.74/26
```
```bash
Address:   192.168.1.74         11000000.10101000.00000001.01 001010
Netmask:   255.255.255.192 = 26 11111111.11111111.11111111.11 000000
Wildcard:  0.0.0.63             00000000.00000000.00000000.00 111111
=>
Network:   192.168.1.64/26      11000000.10101000.00000001.01 000000
HostMin:   192.168.1.65         11000000.10101000.00000001.01 000001
HostMax:   192.168.1.126        11000000.10101000.00000001.01 111110
Broadcast: 192.168.1.127        11000000.10101000.00000001.01 111111
Hosts/Net: 62                    Class C, Private Internet
```
---
---
