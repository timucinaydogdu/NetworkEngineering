
<div align="center">

## Switching & VLAN


</div>

**Switch** : Aynı ağda bulunan tüm cihazları birbirlerine bağlar. Bağlantı belirleyicisi MAC adresidir. OSI Katman 2 cihazıdır. **Davranışları**; 

* **Öğrenme**: Bir kaynaktan sinyal geldiğinde switch belirtilen porttan gelen arkasındaki MAC adresi tabloya kayıt eder. 

* **İletme**: Hedef MAC adresi switch tablosunda varsa, bilgi sadece o porta gönderir. 

* **Yayma**(Flooding): Hedef MAC adresi tabloda bulunmuyorsa, sinyal kendisi hariç tüm portlara iletilir. (Bu sırada Switch gönderinin MAC adresini kayıt eder)

**Broadcast** : Broadcast (APR ve DHCP) gibi sorguları ağda bulunan tüm hostlara yayar. Bu büyük ağlarda, dağıtılan tüm gerekreksiz gürültü oluşturur. 

**HUB** : Her şeyi tüm portlara iletir. 

**Switch** : Bilinen hedefe tek porta iletilir. 

**Router** : Ağlar arası yönlendirici (Katman 3)

**VLAN**(Sanal Ağ Oluşturmak) : Fiziksel bir switch'in birden çok mantıksal ağa bölünmesidir. Oluşturulan ağlar birbirini göremezler. 

## Access ve Trunk Port

**Access** Port : Bilgisayarı belirli bir VLAN'a bağlan switch portudur.  
* -> Switch üzerinden yapılır. Hostların ağ hakkında bilgisi olmaz. 

**Trunk** Port : Birden çok VLAN'ı tekbir kablo üzerinden veri alışverişi durumunda kullanılır. Trunk port, Ethernet çerçevelerine 802.1Q etiketi ekleyerek hangi VLAN'a ait olduklarını belirtir.
* -> Switch <-> Switch 
* -> Switch <-> Router
* -> Switch <-> Sanallaştırma sunucusunda kullanılır. 

**Yöntem** : Bilgisayarlar Switch'e Access port üzerinden bağlanır. Switchler birbirine Trunk Port üzerinden bağlanır. 

**802.1Q etiketi** : Tekbir kablo üzerinde hareket ederken verinin hangi VLAN ağına ait olduğununun etiketlendiği 4 byte'lık etiket eklenir. 

* **NativeVLAN** : Trunk'ta eklentisiz giden te VLAN'dır. Yanlış yapılandırmada VLAN Hopping oluşur. 

**Döngü Sorunları ve STP**
* Switchler arası iki kablo kullanımı döngü(loop) hatası oluşturur. 
    * Ethernet başlığında TTL yoktur. 

**STP**(Spanning Tree Protocol) : Switchler'konuşup kök seçtikten sonra fazla yolların bloklanmasıdır. İhtiyaç halinde açılabilir. 

## Bu aşamanın notları

* Switch (Katman 2): kaynak MAC'i öğrenir; bilinen hedefe tek porta iletir; bilinmeyen ve broadcast'i yayar (flood).
* Switch'in tüm portları (VLAN yoksa) tek broadcast alanıdır. Router broadcast'i geçirmez.
* VLAN: tek switch'i mantıksal olarak ayrı broadcast alanlarına böler. ID 1-4094. Her VLAN'a genelde ayrı alt ağ.
* Access port tek VLAN, etiketsiz. Trunk port çok VLAN, 802.1Q etiketli (4 byte, 12 bit VLAN ID).
* Farklı VLAN'lar arası iletişim için Katman 3 gerekir: router-on-a-stick veya L3 switch (SVI).
* STP/RSTP: döngüyü ve broadcast fırtınasını engeller. LACP: kabloları birleştirir.
* Denetim: kapalı kullanılmayan portlar, VLAN 1/native VLAN, trunk'ta sınırlı VLAN listesi, port security, ayrı yönetim VLAN'ı, belgeli plan.

## Lab-Raporu
-   MAC'in ve komşu MAC'ler
```bash
ifconfig en0 | grep ether
arp -a
```
```bash
        ether c8:80:6d:24:ad:fa
? (192.168.1.1) at 10:3c:xx:xx:xx:xx on en0 ifscope [ethernet]
? (192.168.1.131) at xx:xx:xx:xx :52:30 on en0 ifscope [ethernet]
? (192.168.1.143) at 8c:33:96:xx:xx:xx on en0 ifscope [ethernet]
? (192.168.1.151) at 50:ff:20:xx:xx:xx on en0 ifscope [ethernet]
? (192.168.1.178) at c8:80:6d:xx:xx:xx on en0 ifscope permanent [ethernet]
? (192.168.1.182) at c0:95:6d:xx:xx:xx on en0 ifscope [ethernet]
? (192.168.1.198) at fa:ef:a4:xx:xx:xx on en0 ifscope [ethernet]
? (192.168.1.255) at ff:ff:ff:ff:ff:ff on en0 ifscope [ethernet]
mdns.mcast.net (224.0.0.251) at 1:0:5e:0:0:fb on en0 ifscope permanent [ethernet]
? (239.255.255.250) at 1:0:5e:xx:xx:xx on en0 ifscope permanent [ethernet]
```
---
---

- Broadcast çerçevelerini yakala
```bash
sudo tcpdump -i en0 -n -e -c 5 ether broadcast
```
```bash
tcpdump: verbose output suppressed, use -v[v]... for full protocol decode
listening on en0, link-type EN10MB (Ethernet), snapshot length 524288 bytes
16:01:30.912548 50:ff:20:95:26:ce > ff:ff:ff:ff:ff:ff, ethertype ARP (0x0806), length 60: Request who-has 192.168.1.1 tell 192.168.1.151, length 46
16:01:47.904774 50:ff:20:95:26:ce > ff:ff:ff:ff:ff:ff, ethertype ARP (0x0806), length 60: Request who-has 192.168.1.1 tell 192.168.1.151, length 46
16:01:51.529484 50:ff:20:95:26:ce > ff:ff:ff:ff:ff:ff, ethertype IPv4 (0x0800), length 82: 192.168.1.151.3517 > 192.168.1.255.3517: UDP, length 40
16:01:51.530044 50:ff:20:95:26:ce > ff:ff:ff:ff:ff:ff, ethertype IPv4 (0x0800), length 82: 192.168.1.151.3517 > 192.168.1.255.3517: UDP, length 40
16:01:54.569497 fa:ef:a4:34:00:61 > ff:ff:ff:ff:ff:ff, 802.3, length 6: LLC, dsap Null (0x00) Individual, ssap Null (0x00) Response, ctrl 0xaf: Unnumbered, xid, Flags [Response], length 6: 01 02
5 packets captured
1214 packets received by filter
0 packets dropped by kernel
```
---
---

- Mac'te VLAN var mı?
```bash
networksetup -listVLANs
python3 -c "print(2**12, 2**12-2)"
```
```bash
You do not have any VLANs configured on this system.
4096 4094
```
---
---