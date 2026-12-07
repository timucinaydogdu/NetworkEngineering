
<div align="center">

## Router - Yönlendirme


</div>

**Router**: Bölgesel ağ gruplarını birbirine IP adresine bakarak bağlayan cihazdır. OSI katmanı 3 tür. 

* **Switch**; Mac adresine bakarak aynı ağda çalışır. OSI katmanı 2 dir. 

* Broadcastler sadece ağ gruplarının içindeki mesaj yayınlarıdır. Routerı geçemezler. 

* Router tüm yolu bilmez, sadece bir sonraki adımı(NextHop) belirler. 

**Yönlendirme** : Router yönlendirme tablosu, bir sonraki adım(NextHop) için hangi arabirime gidilecek bilgisini tutar. **Rota** üç yoldan gelir;

* Connected(DoğrudanBağlı): Router arabirimine IP verildiğinde o ağ otomatik tabloya girer. 

* Static(StatikRota); Elle girilen adreslerdir. Büyük ağlarda yönetilmesi zordur. 

* Dinamik Yönlendirme; Routerlar birbirlerine ağları öğretir. Değişikler otomatik izlenir. 

* DefaultRota; Bilinmeyen herşey için kullanılan varsayılan rota 0.0.0.0/0'dır. Erişilemiyor hatası dönderir. 

**Kural**: Bir hedef IP yönlendirme tablosunda birden fazla satıra uyabilir. Bu yüzden yönlendirmede; en uzun öneki olan satıra yönlendirme yapılır. 

* Yönlendirme sürecinde Hedef ve Kaynak IP'leri sabit kalırken. Hedef ve Kaynak MAC adresi ise paketin durumuna göre değişkendir. 

**TTL**(Time To Live) : Yönlendirme paketine dahil edilir. 64 den eksilerek devam eder. 0'a ulaşınca kayıp paket oluşur. Sistemi sonsuz paket döngülerinden korur. 

**Administarative Distance**(Yönetim Önceliği); Hedeflenen ağ için birden fazla protokol tarafından erişilmek istenirse bunu düzenleyen sistem AdministrativeDistance(AD) dir. Değeri düşük olan kazanır. (Cisco Değerleridir.)

![Ekran görüntüsü](<../Assets/ScreenShots/Ekran Resmi 2026-12-01 10.48.35.png>)

**Veri merkezinde yönlendirme**

* Her VLAN'ın bir default gateway'i vardır (genelde alt ağın ilk adresi, ör. .1). Sunucu "bilmediğim her yer için" oraya gönderir.
* Gateway yüksek erişilebilirlik için çoğunlukla iki router/switch üzerinde ortak çalışır (HSRP, VRRP gibi protokoller; ileride).
* Sunucudan internete çıkış genelde firewall üzerinden geçer; default route firewall'a işaret eder.
* Çok sayıda router varsa dinamik yönlendirme (OSPF iç ağda, BGP sağlayıcıya) kullanılır.

## Bu aşamanın notları

* Router farklı ağları bağlar; hedef IP'ye bakar (Katman 3); bir sonraki adımı (next hop) seçer.
* Yönlendirme tablosu: hedef ağ → next hop → arabirim. Kaynak: connected, statik, dinamik.
* Default route 0.0.0.0/0: eşleşen başka rota yoksa kullanılır. Hiçbiri yoksa paket atılır.
* En uzun önek kazanır (en spesifik rota). Eşitse düşük AD, sonra düşük metric.
* Yolda: IP aynı kalır, MAC her sıçramada değişir, TTL her router'da 1 azalır.
* traceroute TTL'yi artırarak yoldaki router'ları listeler. * * * her zaman hata değildir.
* Denetim: belgesiz veya geniş statik rotalar, sahibi belirsiz rotalar bulgu nedenidir.

## Lab-Raporu
-   Yönlendirme Tablosu
```bash
netstat -rn -f inet | head -12
```
```bash
Routing tables

Internet:
Destination        Gateway            Flags               Netif Expire
default            192.168.1.1        UGScg                 en0
127                127.0.0.1          UCS                   lo0
127.0.0.1          127.0.0.1          UH                    lo0
169.254            link#7             UCS                   en0      !
192.168.1          link#7             UCS                   en0      !
192.168.1.1/32     link#7             UCS                   en0      !
192.168.1.1        10:3c:59:96:79:9a  UHLWIir               en0   1182
192.168.1.3        link#7             UHLWI                 en0      !
```
---
---
- Belirli bir hedef için yol
```bash
route -n get default
route -n get 8.8.8.8
```
```bash
   route to: default
destination: default
       mask: default
    gateway: 192.168.1.1
  interface: en0
      flags: <UP,GATEWAY,DONE,STATIC,PRCLONING,GLOBAL>
 recvpipe  sendpipe  ssthresh  rtt,msec    rttvar  hopcount      mtu     expire
       0         0         0         0         0         0      1500         0
   route to: 8.8.8.8
destination: default
       mask: default
    gateway: 192.168.1.1
  interface: en0
      flags: <UP,GATEWAY,DONE,STATIC,PRCLONING,GLOBAL>
 recvpipe  sendpipe  ssthresh  rtt,msec    rttvar  hopcount      mtu     expire
       0         0         0         0         0         0      1500         0
```
---
---
- TraceRoute Yolun Adımları
```bash
traceroute -n 1.1.1.1
```
```bash
traceroute to 1.1.1.1 (1.1.1.1), 64 hops max, 40 byte packets
 1  192.168.1.1  0.962 ms  0.475 ms  0.558 ms
 2  * * *
 3  172.19.7.129  20.756 ms  23.851 ms  27.951 ms
 4  172.16.197.169  16.839 ms  35.913 ms  26.998 ms
 5  10.205.226.237  18.125 ms  22.952 ms  24.975 ms
 6  172.31.249.68  27.993 ms
    172.31.247.71  26.049 ms
    172.31.249.71  19.921 ms
 7  172.31.244.133  21.907 ms  21.034 ms *
 8  * 172.31.247.33  51.292 ms *
 9  172.31.247.33  47.338 ms  55.647 ms
    10.205.226.126  133.048 ms
10  172.16.160.79  119.185 ms *  20.656 ms
11  172.16.160.79  28.900 ms
    172.16.235.68  27.145 ms  18.741 ms
12  172.16.235.68  21.088 ms
    172.16.235.49  18.960 ms
    172.16.235.68  20.806 ms
13  172.16.204.111  40.101 ms *  62.501 ms
14  172.16.204.111  94.412 ms
    172.16.202.221  68.924 ms  92.184 ms
15  * 172.16.202.221  35.206 ms  26.009 ms
16  * * *
17  10.40.184.134  29.093 ms
    10.40.131.212  56.918 ms *
18  10.40.184.134  62.618 ms  39.780 ms
    80.231.203.4  79.433 ms
19  80.231.203.4  95.372 ms *  83.925 ms
20  80.231.85.165  111.160 ms  149.488 ms
    80.231.203.1  107.342 ms
21  141.101.65.184  102.802 ms
    141.101.65.185  80.054 ms  79.811 ms
22  141.101.65.184  80.202 ms
    141.101.65.231  82.630 ms
    141.101.65.241  79.878 ms
23  141.101.65.219  77.139 ms
    1.1.1.1  79.872 ms
    141.101.65.199  80.950 ms
```
---
---