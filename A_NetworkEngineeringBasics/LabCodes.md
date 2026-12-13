
<div align="center">

# Lab Codes

</div>

## Ders 1
- MacOs sisteminde IP adresi ve MAC adresini verir.
```bash
ifconfig en0
```
	ether x8:80:xx:xx:xx:xx 
	inet 192.168.1.xx

- Ağ üzerinde bulunan cihazların IP adresini verir. 
```bash
arp - a
```
	? (192.168.1.1) at xx:xx:xx:xx:xx:xx on en0 ifscope [ethernet] 
	? (192.168.1.131) at xx:xx:xx:xx:xx:xx on en0 ifscope [ethernet] 
	? (192.168.1.143) at xx:xx:xx:xx:xx:xx on en0 ifscope [ethernet] 
	? (192.168.1.151) at xx:xx:xx:xx:xx:xx on en0 ifscope [ethernet] 
	? (192.168.1.157) at xx:xx:xx:xx:xx:xx on en0 ifscope [ethernet] 
	? (192.168.1.178) at xx:xx:xx:xx:xx:xx on en0 ifscope permanent [ethernet] 
	? (192.168.1.198) at xx:xx:xx:xx:0:xx on en0 ifscope [ethernet] 

- Bir websitesi yada sunucuya IP üzerinden erişim kontrolü yapar. 
```bash
ping -c 4 1.1.1.1
```
	PING 1.1.1.1 (1.1.1.1): 56 data bytes 64 bytes from 1.1.1.1: icmp_seq=0 ttl=45 time=79.160 ms 
	--- 1.1.1.1 ping statistics 
	--- 1 packets transmitted, 1 packets received, 0.0% packet loss round-trip 
	min/avg/max/stddev = 79.160/79.160/79.160/0.000 ms

- Sitenin yada IP nin port erişim kontrolünü yapar. 
```bash
nc -nc -zv example.com 443
```
	Connection to example.com port 443 [tcp/https] succeeded!

- MacOs sisteminde dinlenen portları listeler.
```bash
sudo lsof -iTCP -sTCP:LISTEN -n -P | head -15
```
	COMMAND PID USER FD TYPE DEVICE SIZE/OFF NODE NAME launchd 
	1 root 21u IPv6 xx 0t0 TCP *:445 (LISTEN) launchd 
	1 root 22u IPv4 xx 0t0 TCP *:445 (LISTEN) launchd 
	1 root 24u IPv6 xx 0t0 TCP *:445 (LISTEN) launchd

## Ders 2

- Veri paketi yolunu takip eder.
```bash
traceroute -n 1.1.1.1
``` 
	traceroute to 1.1.1.1 (1.1.1.1), 64 hops max, 40 byte packets 
	1 192.168.1.1 1.043 ms 0.596 ms 0.485 ms 
	2 * * * 
	3 172.19.7.97 56.873 ms 21.704 ms 20.880 ms 
	4 172.16.197.173 19.096 ms 21.886 ms 24.949 ms

- Network bağlantı testi
```bash
networkQuality
```
	Downlink: 1.058 Mbps, 76 RPM - Uplink: 13.199 Mbps, 76 RPM

## Ders 3

- Router varsayılan ağ geçidini verir. 
```bash
netstat -rn | grep default
```
	default  192.168.1.1 UGScg en0

- Cihazdaki ağ arabirimlerini listeler. 

```bash
networksetup -listallhardwareports
```
	Hardware Port: Ethernet Device: 
	en0 Ethernet Address: xx:xx:xx:xx:xx:xx

- Wifi bağlantı kalitesi bilgisini sağlar. 

```bash
system_profiler SPAirPortDataType | grep -A 12 "Current Network Information"
```
	Current Network Information: <redacted>: 
	PHY Mode: 802.11ax Channel: 100 (5GHz, 80MHz) 
	Country Code: TR Network Type: Infrastructure 
	Signal / Noise: -32 dBm / -92 dBm 
	Transmit Rate: 1200 MCS Index: 1

## Ders 4

- ARP'in IP yakalaması
```bash
sudo tcpdump -i en0 -n arp -c 4
```
	07:10:04.419431 ARP, Request who-has 192.168.1.178 tell 192.168.1.151
	07:10:04.419510 ARP, Reply 192.168.1.178 is-at xx:xx:xx:xx:xx:xx, length 28 
	07:10:05.382866 ARP, Request who-has 192.168.1.140 (ff:ff:ff:ff:ff:ff) tell 192.168.1.1

- Port numaralarının resmî isimleri
```bash
grep -E "^(ssh|http|https|domain|ntp|smtp)[[:space:]]" /etc/services | head -12
```

	ssh 22/udp # SSH Remote Login Protocol 
	ssh 22/tcp # SSH Remote Login Protocol 
	smtp 25/udp # Simple Mail Transfer 
	smtp 25/tcp # Simple Mail Transfer 
	domain 53/udp # Domain Name Server 
	domain 53/tcp # Domain Name Server 
	http 80/udp www www-http # World Wide Web HTTP 
	http 80/tcp www www-http # World Wide Web HTTP 
	ntp 123/udp # Network Time Protocol 
	ntp 123/tcp # Network Time Protocol 
	https 443/udp # http protocol over TLS/SSL 
	https 443/tcp # http protocol over TLS/SSL

- Protokol kontrol ve cevap alınması
```bash
curl -sv http://example.com -o /dev/null 2>&1 | head -15
```

	* Host example.com:80 was resolved. 
	* IPv6: 2606:4700:10::ac42:93f3, 2606:4700:10::6814:179a 
	* IPv4: 172.66.147.243, 104.20.23.154 * Trying [2606:4700:10::ac42:93f3]:80... 
	* Connected to example.com (2606:4700:10::ac42:93f3) port 80
	* GET / HTTP/1.1 > 
	* Host: example.com > 
	* User-Agent: curl/8.7.1 > Accept: */*  
	* Request completely sent off 
	* < HTTP/1.1 200 OK

-  Birden çok portu test etdilmesi
```bash
nc -zv -w 3 example.com 80 443 22
```
	* Connection to example.com port 80 [tcp/http] succeeded!

- Site DNS'i hangi portu kullanıyor. 
```bash
dig example.com | grep -E "SERVER|ANSWER SECTION" -A1
```
	* ANSWER SECTION: 
	* example.com. 202 IN A 172.66.147.243

## Ders 5

- Katmanların test edilmesi
```bash
ifconfig en0 | grep status # Katman 1 Testi
```
```bash
 status: active
```
---
---

```bash
arp -a # Katman 2 Testi
```
```bash
ipad-8.local (169.254.214.181) at (incomplete) on en9 [ethernet]
? (192.168.1.1) at xx:xx:xx:xx:xx:xx on en0 ifscope [ethernet]
? (192.168.1.131) at xx:xx:xx:xx:xx:xx on en0 ifscope [ethernet]
```
---
---
```bash
ping -c 4 127.0.0.0     # Katman 3 Testi    (PC IP SONUCU)
ping -c 4 192.168.1.1   # Katman 3 Testi    (ROUGTER IP SONUCU)
ping -c 4 1.1.1.1       # Katman 3 Testi    (SUNUCU IP SONUCU)
```
```bash

--- 127.0.0.0 ping statistics ---
4 packets transmitted, 0 packets received, 100.0% packet loss
PING 192.168.1.1 (192.168.1.1): 56 data bytes
64 bytes from 192.168.1.1: icmp_seq=0 ttl=64 time=0.866 ms
64 bytes from 192.168.1.1: icmp_seq=1 ttl=64 time=0.791 ms
64 bytes from 192.168.1.1: icmp_seq=2 ttl=64 time=0.909 ms
64 bytes from 192.168.1.1: icmp_seq=3 ttl=64 time=0.815 ms

--- 192.168.1.1 ping statistics ---
4 packets transmitted, 4 packets received, 0.0% packet loss
round-trip min/avg/max/stddev = 0.791/0.845/0.909/0.046 ms
PING 1.1.1.1 (1.1.1.1): 56 data bytes
64 bytes from 1.1.1.1: icmp_seq=0 ttl=44 time=116.680 ms
64 bytes from 1.1.1.1: icmp_seq=1 ttl=44 time=87.751 ms
64 bytes from 1.1.1.1: icmp_seq=2 ttl=44 time=83.140 ms
64 bytes from 1.1.1.1: icmp_seq=3 ttl=44 time=97.107 ms

--- 1.1.1.1 ping statistics ---
4 packets transmitted, 4 packets received, 0.0% packet loss
round-trip min/avg/max/stddev = 83.140/96.169/116.680/12.867 ms
```
---
---
```bash
nc -zv -w 3 example.com 443 # Katman 4 Testi (Port Testi)
```
```bash

Connection to example.com port 443 [tcp/https] succeeded!

```
---
---
```bash
dig tshort example.com  # Katman 7 Testi
curl -sI https://example.com | head -3 
```
```bash

;; ANSWER SECTION:
example.com.            225     IN      A       172.66.147.243
example.com.            225     IN      A       104.20.23.154

;; Query time: 15 msec
;; SERVER: 192.168.1.1#53(192.168.1.1)
;; WHEN: Tue Nov 24 14:21:37 +03 2026
;; MSG SIZE  rcvd: 72

HTTP/2 200
date: Tue, 24 Nov 2026 11:21:38 GMT
content-type: text/html; charset=utf-8

```
## Ders 6
- Bilgisayarın ip ve subnetMaskı
    - netmask 16 lık sistemde gelir. FF-> 255 e karşılık gelir. 
```bash
ifconfig en0 | grep "inet "
ipconfig getifaddr en0
ipconfig getoption en0 subnet_mask
```
```bash
inet 192.168.1.178 netmask 0xffffff00 broadcast 192.168.1.255
192.168.1.178
255.255.255.0
```
---
---

- Terminalde ikilik dönüşümü 
```bash
echo "obase=2; 192" | bc
echo "obase=2; 168" | bc
echo "ibase=2; 11000000" | bc
```
```bash
11000000
10101000
192
```
---
---
-  Özel ve genel IP farkı
```bash
ipconfig getifaddr en0
curl -s https://api.ipify.org; echo
```
```bash
192.168.1.20
198.51.100.7
```
---
---
## Ders 7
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

## Ders 8
-   Cihazın IPv6 adresleri
```bash
ifconfig en0 | grep inet6
```
```bash
-> inet6 fe80::1057:e02:4430:68df%en0 prefixlen 64 secured scopeid 0x7
-> inet6 fde5:7eb9:d58b:4b02:416:4b1a:d36b:84c5 prefixlen 64 autoconf secured
-> inet6 2a02:4e0:2d36:379:14e0:fed0:a66f:13d6 prefixlen 64 autoconf secured
-> inet6 2a02:4e0:2d36:379:35e9:1d7c:52f:2dee prefixlen 64 autoconf temporary
```
---
---
-    Loopback ve IPv6 internet testi
```bash
ping6 -c 2 ::1
curl -s -6 https://api64.ipify.org; echo
dig AAAA example.com +short
```
```bash
PING6(56=40+8+8 bytes) ::1 --> ::1
16 bytes from ::1, icmp_seq=0 hlim=64 time=0.135 ms
16 bytes from ::1, icmp_seq=1 hlim=64 time=0.107 ms

--- ::1 ping6 statistics ---
2 packets transmitted, 2 packets received, 0.0% packet loss
round-trip min/avg/max/std-dev = 0.107/0.121/0.135/0.014 ms
2606:4700:10::xx:xx
2606:4700:10::xx:xx
```
---
---

## Ders 9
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
192.168.1.1        10:3c:59:xx:xx:xx  UHLWIir               en0   1182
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
## Ders 10
-   MAC'in ve komşu MAC'ler
```bash
ifconfig en0 | grep ether
arp -a
```
```bash
        ether c8:80:6d:xx:xx:xx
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
16:01:30.912548 50:ff:20:xx:xx:xx > ff:ff:ff:ff:ff:ff, ethertype ARP (0x0806), length 60: Request who-has 192.168.1.1 tell 192.168.1.151, length 46
16:01:47.904774 50:ff:20:xx:xx:xx > ff:ff:ff:ff:ff:ff, ethertype ARP (0x0806), length 60: Request who-has 192.168.1.1 tell 192.168.1.151, length 46
16:01:51.529484 50:ff:20:xx:xx:xx > ff:ff:ff:ff:ff:ff, ethertype IPv4 (0x0800), length 82: 192.168.1.151.3517 > 192.168.1.255.3517: UDP, length 40
16:01:51.530044 50:ff:20:xx:xx:xx > ff:ff:ff:ff:ff:ff, ethertype IPv4 (0x0800), length 82: 192.168.1.151.3517 > 192.168.1.255.3517: UDP, length 40
16:01:54.569497 fa:ef:a4:xx:xx:xx > ff:ff:ff:ff:ff:ff, 802.3, length 6: LLC, dsap Null (0x00) Individual, ssap Null (0x00) Response, ctrl 0xaf: Unnumbered, xid, Flags [Response], length 6: 01 02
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
## Ders 11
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
chaddr = c8:80:6d:xx:xx:xx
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
## Ders 12
-   Hata kontrol basamak adımları
```bash
ifconfig en0 | grep status
ipconfig getifaddr en0
ping -c 2 $(route -n get default | awk '/gateway:/{print $2}')
ping -c 2 1.1.1.1
dig example.com +short
nc -zv -w 3 example.com 443
curl -sI https://example.com | head -1
```
```bash
        status: active
192.168.1.178
PING 192.168.1.1 (192.168.1.1): 56 data bytes
64 bytes from 192.168.1.1: icmp_seq=0 ttl=64 time=0.902 ms
64 bytes from 192.168.1.1: icmp_seq=1 ttl=64 time=0.963 ms

--- 192.168.1.1 ping statistics ---
2 packets transmitted, 2 packets received, 0.0% packet loss
round-trip min/avg/max/stddev = 0.902/0.932/0.963/0.030 ms
PING 1.1.1.1 (1.1.1.1): 56 data bytes
64 bytes from 1.1.1.1: icmp_seq=0 ttl=46 time=81.710 ms
64 bytes from 1.1.1.1: icmp_seq=1 ttl=46 time=79.505 ms

--- 1.1.1.1 ping statistics ---
2 packets transmitted, 2 packets received, 0.0% packet loss
round-trip min/avg/max/stddev = 79.505/80.607/81.710/1.103 ms
104.20.23.154
172.66.147.243
Connection to example.com port 443 [tcp/https] succeeded!
HTTP/2 200
```
---
---
-   Katman 1'de Hata örneği
```bash
networksetup -setairportpower en0 off
ifconfig en0 | grep status
ping -c 1 1.1.1.1
networksetup -setairportpower en0 on
```
```bash
Turning off the only airport interface found: en1
        status: inactive
PING 1.1.1.1 (1.1.1.1): 56 data bytes
ping: sendto: No route to host

--- 1.1.1.1 ping statistics ---
1 packets transmitted, 0 packets received, 100.0% packet loss
en0 is not a Wi-Fi interface.
Turning on the only airport interface found: en1
```
---
---
-    DNS sunucusu ve isim arızası farkı
dig @192.0.2.1 example.com +time=2 +tries=1
dig @1.1.1.1 example.com +short
dig @1.1.1.1 yok-boyle-bir-site-12345.com | grep status
```
```bash
; <<>> DiG 9.10.6 <<>> @192.0.2.1 example.com +time=2 +tries=1
; (1 server found)
;; global options: +cmd
;; connection timed out; no servers could be reached
172.66.147.243
104.20.23.154
;; ->>HEADER<<- opcode: QUERY, status: NXDOMAIN, id: 9793
```
---
---
- Ağ Teşhis Programının çalışması   
```bash
 chmod +x AgTeshis.sh

 ./AgTeshis.sh
```
```bash
1) Katman 1-2: arabirim
  [OK]   en0 aktif
2) Katman 3: IP adresi
  [OK]   IP: 192.168.1.178
3) Gateway
  [OK]   gateway 192.168.1.1 erisilebilir
4) Internet (IP ile)
  [OK]   1.1.1.1 erisilebilir
5) DNS
  [OK]   example.com cozuldu
6) Uygulama (HTTPS)
  [OK]   HTTPS 443 calisiyor
```
---
---
## Ders 13
* Ayarlamalar bölümü erişimi
```bash
Switch>enable                   // Ayrıcalıklı modu aktif eder. 
Switch#configure terminal       // Ghobal yapılandırmayı aktif eder. 
Enter configuration commands, one per line.  End with CNTL/Z.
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
* Switch'in bir arayüz portuna erişmek. 
```bash
Switch(config)#                 // Tüm switch ayarları buradan yapılır. 
Switch(config)#interface Fa0/1  // Bağlantı arayüzü portunu aç. 
Switch(config-if)#no switchport // Portu Lvl2 modundan Lv3 moduna geçirir.
Switch(config-if)#              // Fa0/1 Portunun ayar konumumu. 
```
---
* Switch'in bir arayüz portuna IP numarası vermek. 
```bash
Switch(config)#                 // Tüm switch ayarları buradan yapılır. 
Switch(config)#interface Fa0/1  // Bağlantı arayüzü portunu aç. 
Switch(config-if)#no switchport // Portu Lvl2 modundan Lv3 moduna geçirir.
Switch(config-if)#              // Fa0/1 Portunun ayar konumumu. 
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

**Usefull Commands**

* MAC Adresslerini gizlemek
```bash
perl -pi -e 's/\b(?!ff:ff:ff)((?:[0-9a-f]{2}:){3})(?:[0-9a-f]{2}:){2}[0-9a-f]{2}\b/${1}xx:xx:xx/gi' A_*/*.md
```