<div align="center">

## DHCP & DNS & NAT


</div>

**DHCP** : DHCP server tarafından, IP / Subnet / Gateway / Lease time otomatik verilmesidir. 

* UDP protokolünü kullanır.
* Kiralama bitince yenilenir. 
* IP Alma adımları; 
    * Discover : Keşif (Broadcast) -> IP istenir
    * Offer : Teklif -> IP sunulur
    * Request : İstek (Broadcast) -> Sunulan IP istenir. 
    * Acknowledge : Onaylama -> İstenilen IP onaylanır.

**DNS** : İnternetin telefon rehberidir. IP'lere karşılık gelen isimlerin kaydını tutar. 

* **İsim hiyerarşisi** : **www.example.com.** adı sağdan sola okunur: 
    * en sağdaki gizli nokta kök (root), 
    * sonra .com (TLD, üst düzey alan), 
    * sonra example (alan), en solda www (host). 
    * Her seviyeyi farklı sunucular yönetir.

* Sorgulama ve kayıt adımları; 

    * Yerel önbellek : Cihazın önbelleğidir. 
    * Recursive Resolver(Router) : Kök sunucudan sorgular. 
    * Kök sunucu(.) : TLD(.com) sunucudan sorgular. 
    * TLD(.com) : Yetkili sunucudan sorgular. 
    * Yetkili sunucu : IP karşılığını verir. 
    * Cevap ve Kayıt : Resolver cevabı önbelleğe alır. belirli süre boyunca bu önbellekten cevaplanır. 

* **Kayıt Türleri**;

    * A
        * example.com. 300 IN A 203.0.113.10
        * Alan adını IPv4 adresine bağlar. En temel kayıt.
    * AAAA
        * example.com. 300 IN AAAA 2001:db8::10
        * Alan adını IPv6 adresine bağlar (Ders 9). "Dört A" diye okunur: 128 bit = 4 × 32 bit.

    * CNAME
        * www.example.com. 300 IN CNAME example.com.
        * Takma ad. "www" adı aslında example.com'un adresine gider. Bir CNAME başka bir isme işaret eder, IP'ye değil.
    * MX
        * example.com. 3600 IN MX 10 mail.example.com.
        * E-posta sunucusunu gösterir. Sayı önceliktir (küçük önce denenir). Yedek sunucular için büyük sayı verilir.
    * NS
        * example.com. 86400 IN NS ns1.example.com.
        * Bu alanın yetkili DNS sunucularını söyler. Çözümleme zincirinde TLD sunucusunun verdiği bilgi budur.
    * TXT
        * example.com. 3600 IN TXT "v=spf1 include:_spf.example.com ~all"
        * Serbest metin. E-posta doğrulama (SPF, DKIM, DMARC) ve alan sahipliği kanıtı için kullanılır.
    * PTR
        * 10.113.0.203.in-addr.arpa. IN PTR host.example.com.
        * Ters sorgu: IP'den isme. Adres ters yazılır ve .in-addr.arpa eklenir. Log analizinde ve e-posta sunucularında kullanılır.

**NAT**(NetworkAdressTranslation) : Router üzerinde ağ içi adresi, dış ağ adresine çeviren sistemdir. 

![Ekran görüntüsü](<../Assets/ScreenShots/Ekran Resmi 2026-12-02 18.55.07.png>)

## Bu aşamanın notları

* DHCP: IP, mask, gateway, DNS ve kira süresi dağıtır. UDP 67/68. DORA: Discover, Offer, Request, Acknowledge. İlk mesajlar broadcast.
* DHCP relay: broadcast router'ı geçmez; relay onu uzak sunucuya unicast taşır. Rogue DHCP riskine karşı DHCP snooping.
* DNS: isim → IP. Port 53. Kök → TLD → yetkili sunucu. Resolver sorar ve önbelleğe alır (TTL).
* Kayıtlar: A IPv4, AAAA IPv6, CNAME takma ad, MX mail, NS yetkili sunucu, TXT metin/doğrulama, PTR ters sorgu.
* NAT: özel ↔ genel adres çevirisi. PAT: çok iç adres, tek genel adres, portlarla ayrım. Dışarıdan yeni bağlantı varsayılan atılır; port forwarding gerekir. NAT firewall değildir. IPv6'da NAT gerekmez.
* Sorun giderme sırası: bağlantı → DHCP adresi → gateway → DNS → dışarı çıkış.

## Lab-Raporu
-   DHCP'nin verdiği bilgiler
```bash
ipconfig getpacket en0
```
```bash
op = BOOTREPLY
htype = 1
flags = 0x0
hlen = 6
hops = 0
xid = 0x1aa8660e
secs = 0
ciaddr = 192.168.1.178
yiaddr = 192.168.1.178
siaddr = 0.0.0.0
giaddr = 0.0.0.0
chaddr = c8:80:6d:24:ad:fa
sname =
file =
options:
Options count is 7
dhcp_message_type (uint8): ACK 0x5
server_identifier (ip): 192.168.1.1
lease_time (uint32): 0x15180
subnet_mask (ip): 255.255.255.0
router (ip_mult): {192.168.1.1}
domain_name_server (ip_mult): {192.168.1.1}
end (none):
```
---
---
-   DNS: sorgula ve çözülme yolunu izle
```bash
scutil --dns | head -8
dig example.com +noall +answer
dig +trace example.com | head -20
dig -x 1.1.1.1 +short
```
```bash
NS configuration

resolver #1
  nameserver[0] : 192.168.1.1
  if_index : 7 (en0)
  flags    : Request A records, Request AAAA records
  reach    : 0x00020002 (Reachable,Directly Reachable Address)


; <<>> DiG 9.10.6 <<>> example.com +noall +answer
;; global options: +cmd
example.com.            243     IN      A       172.66.147.243
example.com.            243     IN      A       104.20.23.154
;; Warning: Message parser reports malformed message packet.

; <<>> DiG 9.10.6 <<>> +trace example.com
;; global options: +cmd
;; Received 44 bytes from 192.168.1.1#53(192.168.1.1) in 4 ms

one.one.one.one.
```
---
---
-   Farklı kayıt türleri
```bash
dig example.com AAAA +short
dig example.com NS +short
dig gmail.com MX +short
dig example.com TXT +short
```
```bash
2606:4700:10::6814:179a
2606:4700:10::ac42:93f3
elliott.ns.cloudflare.com.
hera.ns.cloudflare.com.
10 alt1.gmail-smtp-in.l.google.com.
40 alt4.gmail-smtp-in.l.google.com.
20 alt2.gmail-smtp-in.l.google.com.
5 gmail-smtp-in.l.google.com.
30 alt3.gmail-smtp-in.l.google.com.
"v=spf1 -all"
"_k2n1y4vw3qtb4skdx9e7dxt97qrmmq9"
```
---
---
-   NAT'ın görünümü
```bash
ipconfig getifaddr en0
curl -s https://api.ipify.org; echo
netstat -an -p tcp | grep ESTABLISHED | head -4
```
```bash
192.168.1.178
tcp6       0      0  2a02:4e0:2d36:37.55133 2a04:4e42:92::34.443   ESTABLISHED
tcp4       0      0  192.168.1.178.55132    34.107.243.93.443      ESTABLISHED
tcp4       0      0  192.168.1.178.55131    34.107.243.93.443      ESTABLISHED
tcp6       0      0  2a02:4e0:2d36:37.55118 2001:4860:4825:6.443   ESTABLISHED
```
---
---