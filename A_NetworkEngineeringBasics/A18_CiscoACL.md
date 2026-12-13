<div align="center">

## Cisco ACL - Erişim Kontrol Listesi

</div>

**ACL**, router'dan geçen paketleri kurallara göre izin ver (**permit**) ya da engelle (**deny**) diyen bir listedir; güvenlik görevlisinin elindeki davetli listesi gibi. Veri merkezinde "bu sunucuya yalnızca şu ağdan, yalnızca şu porttan erişilsin" kuralının temelidir. 

* Temel kurallar

    * Kurallar yukarıdan aşağı okunur; paket ilk eşleşen kurala göre işlenir, gerisine bakılmaz. Sıra bu yüzden çok önemlidir.
    * Listenin sonunda görünmeyen bir "deny any" vardır (örtük deny). Hiçbir kurala uymayan paket düşer. En az bir permit yazmazsan her şeyi engellersin.
    * ACL, arabirime yön belirtilerek uygulanır: in (router'a girerken) veya out (çıkarken). Bir arabirimde bir yönde yalnızca bir ACL olur.
    ACL router'ın kendi ürettiği trafiği out yönünde filtrelemez.


## Ayar Senaryoları
* Ayarlı bir Network üzerinde erişim engeli oluşturmak. 

![Ekran görüntüsü](<../Assets/ScreenShots/Ekran Resmi 2026-12-12 19.30.26.png>)

## 1. Gerekli cihazlar


| # | Cihaz | Packet Tracer'da nerede | Adet | Ad | Görevi |
|---|---|---|---|---|---|
| 1 | **2911** router | Network Devices > Routers | 2 | `R1`, `R2` | Statik rota burada yazılır. |
| 2 | **PC-PT** | End Devices > PC | 2 | `PC1`, `PC2` | Her LAN'dan bir test cihazı. |
| 3 | **2960-24TT** switch | Network Devices > Switches | 2 | `SW1`, `SW2` | Her LAN için bir switch. |

### Adres tablosu
 
| Cihaz | Arabirim | IP | Maske |
|---|---|---|---|
| R1 | g0/0 | `192.168.1.1` | `255.255.255.0` |
| R1 | g0/1 | `10.0.0.1` | `255.255.255.252` |
| R2 | g0/1 | `10.0.0.2` | `255.255.255.252` |
| R2 | g0/0 | `192.168.2.1` | `255.255.255.0` |
| PC1 | Fa0 | `192.168.1.10` | gateway `192.168.1.1` |
| PC2 | Fa0 | `192.168.2.10` | gateway `192.168.2.1` |

### Cihaz Ayarlamaları
---
* Router2'e Erişim Engeli Koymak
```bash
R2> enable
R2# configure terminal
R2(config)# access-list 10 deny host 192.168.1.10
R2(config)# access-list 10 permit any
R2(config)# interface gigabitEthernet 0/0
R2(config-if)# ip access-group 10 out
R2(config-if)# end
R2# show access-lists
```
| Satır | Ne yapar? |
|---|---|
| `access-list 10 deny host 192.168.1.10` | 192.168.1.10'dan gelen paketi engeller. `host` tek adres demektir. |
| `access-list 10 permit any` | Geri kalan herkese izin verir. Bu satır olmadan sonuna gizli `deny any` eklenir ve her şey düşer. |
| `ip access-group 10 out` | ACL'i bu arabirimde, dışarı çıkan paketlere uygular. |
---
* Router2'e Erişim Engelini Kaldırmak
```bash
R2(config)# interface gigabitEthernet 0/0
R2(config-if)# no ip access-group 10 out
R2(config-if)# exit
R2(config)# no access-list 10
R2(config)# end
```
---
* **Genişletilmiş** (İsimli) Erişim Kısıtlaması (**PING ENGELLEMESI**)
```bash
R1> enable
R1# configure terminal
R1(config)# ip access-list extended NO-PING-TO-LAN2
R1(config-ext-nacl)# deny icmp 192.168.1.0 0.0.0.255 192.168.2.0 0.0.0.255 echo
R1(config-ext-nacl)# permit ip any any
R1(config-ext-nacl)# exit
R1(config)# interface gigabitEthernet 0/0
R1(config-if)# ip access-group NO-PING-TO-LAN2 in
R1(config-if)# end
R1# show ip access-lists
```
| Parça | Anlamı |
|---|---|
| `deny icmp` | Protokol ICMP (ping). |
| `192.168.1.0 0.0.0.255` | Kaynak: LAN 1. Wildcard `0.0.0.255` (Ders 19). |
| `192.168.2.0 0.0.0.255` | Hedef: LAN 2. |
| `echo` | ICMP echo isteği, yani ping'in gönderdiği paket. |
| `permit ip any any` | Geri kalan her şeye izin verir. Sonuna konmazsa örtük deny her şeyi düşürür. |
| `ip access-group NO-PING-TO-LAN2 in` | Bu arabirimde, içeri gelen paketlere uygular. |

---
* Router1'in Erişim Engelini Kaldırmak
```bash
R1(config)# interface gigabitEthernet 0/0
R1(config-if)# no ip access-group TEST-ORDER in
R1(config-if)# exit
R1(config)# no ip access-list extended TEST-ORDER
R1(config)# end
```
---