## Ağ tehsih örneği (Terminal)
```bash
#!/bin/bash
# ag-teshis.sh : katman katman hizli ag teshisi (macOS)
IF=${1:-en0}
ok(){ echo "  [OK]   $1"; }
bad(){ echo "  [HATA] $1"; }

echo "1) Katman 1-2: arabirim"
ST=$(ifconfig "$IF" 2>/dev/null | awk '/status:/{print $2}')
[ "$ST" = "active" ] && ok "$IF aktif" || bad "$IF durumu: ${ST:-bilinmiyor}"

echo "2) Katman 3: IP adresi"
IP=$(ipconfig getifaddr "$IF" 2>/dev/null)
case "$IP" in
  "")        bad "IP adresi yok (DHCP?)" ;;
  169.254.*) bad "APIPA adresi ($IP): DHCP cevap vermedi" ;;
  *)         ok "IP: $IP" ;;
esac

echo "3) Gateway"
GW=$(route -n get default 2>/dev/null | awk '/gateway:/{print $2}')
if [ -n "$GW" ] && ping -c 2 -t 3 "$GW" >/dev/null 2>&1; then
  ok "gateway $GW erisilebilir"
else
  bad "gateway yok ya da cevap vermiyor (${GW:-yok})"
fi

echo "4) Internet (IP ile)"
ping -c 2 -t 3 1.1.1.1 >/dev/null 2>&1 && ok "1.1.1.1 erisilebilir" || bad "1.1.1.1 erisilemiyor"

echo "5) DNS"
[ -n "$(dig +short +time=2 +tries=1 example.com)" ] && ok "example.com cozuldu" || bad "DNS cozumleme basarisiz"

echo "6) Uygulama (HTTPS)"
curl -sI --max-time 5 https://example.com >/dev/null 2>&1 && ok "HTTPS 443 calisiyor" || bad "HTTPS erisimi basarisiz"
```
---
