<div align="center"> 

## Ağ tehsih örneği (Terminal)

</div>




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
<div align="center">

## IP Adres Planlayıcısı VLSM & Esit Aralıklı

</div>

```bash
#!/usr/bin/env bash
# ============================================================================
# ip-plan.sh - IPv4 adres planlayicisi
#
# Bir ana blok (ornek 10.10.0.0/16) icinden iki sekilde ag olusturur:
#
#   1) VLSM : Her aga ihtiyac duydugu host sayisi kadar, en kucuk uygun blok
#             verilir. Aglarin boyutlari farkli olabilir.
#               ./ip-plan.sh -b 10.10.0.0/16 -v "Yonetim:50,Sunucu:20,IoT:30"
#
#   2) ESIT : Ana blok, esit boyutlu N parcaya bolunur.
#               ./ip-plan.sh -b 192.168.10.0/24 -n 4 -l "Ofis,Lab,Misafir,Yedek"
#
# SECENEKLER
#   -b CIDR   Ana blok (zorunlu). /8 ile /30 arasi. Ornek: 10.10.0.0/16
#   -v LISTE  VLSM modu. "ad:host,ad:host,...". host = o agda kac cihaz olacak.
#             Ad'larda bosluk kullanmayin.
#   -s SAYI   (VLSM) Her aga eklenecek buyume payi. Varsayilan 0.
#   -n SAYI   ESIT mod. Kac parcaya bolunecek.
#   -l LISTE  (ESIT) Parcalara verilecek adlar, virgulle. Verilmezse Parca-1, Parca-2...
#   -o DOSYA  Ayni sonucu Markdown olarak da bu dosyaya yaz.
#   -h        Bu yardim.
#
# -v ve -n ayni anda kullanilmaz.
#
# HER AG ICIN HESAPLANANLAR
#   AG              Blogun ilk adresi. Prefix (/26 gibi) blok boyutundan bulunur.
#   MASKE           Ag maskesi (ornek 255.255.255.192).
#   GATEWAY         Agin ilk kullanilabilir IP'si (ag + 1). Router/L3 switch buraya.
#   HOST ARALIGI    Gateway'den sonraki IP ile broadcast'ten onceki IP arasi.
#   BROADCAST       Blogun son adresi.
#   KULLANILABILIR  Gateway dahil verilebilecek IP sayisi (blok - 2).
#
# NEDEN 2'NIN KUVVETI?
#   Bir agin boyutu 2^k olmak zorunda; maske bu sekilde calisir. Bir VLAN icin
#   gereken adres sayisi: host + buyume payi + gateway (1) + ag ve broadcast (2).
#   Bu sayi bir sonraki 2'nin kuvvetine yuvarlanir. Bloklar buyukten kucuge
#   siralanip art arda konursa her blok kendi hizasina oturur ve bosluk olusmaz.
#   Kalan alan da hizali bloklara bolunup "BOS" olarak listelenir.
# ============================================================================

# ---------------------------------------------------------------- yardim
show_help() {
  # Yardim metni bu dosyanin basindaki yorum blogundan okunur.
  awk 'NR==1{next} /^# =+$/{c++; if (c==2) exit; next} c==1{sub(/^# ?/,""); print}' "$0"
  exit 0
}

die() { echo "HATA: $*" >&2; exit 1; }

# ---------------------------------------------------------------- IP yardimcilari
# "10.1.2.3" -> sayi
ip2int() {
  local IFS=. a b c d
  read -r a b c d <<<"$1"
  echo $(( (10#$a << 24) | (10#$b << 16) | (10#$c << 8) | 10#$d ))
}

# sayi -> "10.1.2.3"
int2ip() {
  echo "$(( ($1 >> 24) & 255 )).$(( ($1 >> 16) & 255 )).$(( ($1 >> 8) & 255 )).$(( $1 & 255 ))"
}

# Gecerli bir IPv4 adresi mi?
valid_ip() {
  local IFS=. o x
  [[ $1 =~ ^[0-9]{1,3}(\.[0-9]{1,3}){3}$ ]] || return 1
  read -ra o <<<"$1"
  for x in "${o[@]}"; do (( 10#$x <= 255 )) || return 1; done
  return 0
}

# n'e esit veya buyuk en kucuk 2'nin kuvveti (33 -> 64)
pow2_ceil() {
  local s=1
  while (( s < $1 )); do s=$(( s * 2 )); done
  echo "$s"
}

# Blok boyutundan prefix uzunlugu (64 -> 26)
size_to_prefix() {
  local s=$1 p=32
  while (( s > 1 )); do s=$(( s / 2 )); p=$(( p - 1 )); done
  echo "$p"
}

# ---------------------------------------------------------------- argumanlar
BASE=""; VLANS=""; COUNT=""; LABELS=""; SPARE=0; OUT=""

while getopts ":b:v:n:l:s:o:h" opt; do
  case $opt in
    b) BASE=$OPTARG ;;
    v) VLANS=$OPTARG ;;
    n) COUNT=$OPTARG ;;
    l) LABELS=$OPTARG ;;
    s) SPARE=$OPTARG ;;
    o) OUT=$OPTARG ;;
    h) show_help ;;
    :) die "-$OPTARG secenegi bir deger istiyor" ;;
    \?) die "bilinmeyen secenek: -$OPTARG (yardim icin -h)" ;;
  esac
done

# ---------------------------------------------------------------- dogrulama
[[ -n $BASE ]] || die "ana blok gerekli (-b). Ornek: -b 10.10.0.0/16"
[[ $BASE == */* ]] || die "CIDR formati bekleniyor. Ornek: 10.10.0.0/16"

ADDR=${BASE%/*}
PFX=${BASE#*/}
valid_ip "$ADDR" || die "gecersiz IP adresi: $ADDR"
[[ $PFX =~ ^[0-9]+$ ]] || die "prefix sayi olmali"
PFX=$(( 10#$PFX ))
(( PFX >= 8 && PFX <= 30 )) || die "prefix /8 ile /30 arasinda olmali"

[[ $SPARE =~ ^[0-9]+$ ]] || die "-s sayi olmali"
SPARE=$(( 10#$SPARE ))

if [[ -n $VLANS && -n $COUNT ]]; then die "-v ve -n ayni anda kullanilamaz"; fi
if [[ -z $VLANS && -z $COUNT ]]; then die "-v (VLSM) ya da -n (esit bolme) gerekli. Yardim icin -h"; fi
if [[ -n $COUNT && $SPARE -ne 0 ]]; then die "-s yalnizca VLSM modunda (-v) kullanilir"; fi

# ---------------------------------------------------------------- ana blok
TOTAL=$(( 1 << (32 - PFX) ))
MASK=$(( (0xFFFFFFFF << (32 - PFX)) & 0xFFFFFFFF ))
BASE_INT=$(( $(ip2int "$ADDR") & MASK ))
END_INT=$(( BASE_INT + TOTAL ))

if (( BASE_INT != $(ip2int "$ADDR") )); then
  echo "Not: $ADDR adresi $(int2ip "$BASE_INT")/$PFX bloguna hizalandi." >&2
fi

TMP=$(mktemp)
trap 'rm -f "$TMP"' EXIT
# TMP her satir: BASLANGIC<TAB>BOYUT<TAB>AD<TAB>ISTENEN<TAB>TUR
# TUR: KULLANIM veya BOS

USED=0
NOTE=""

# ---------------------------------------------------------------- VLSM
if [[ -n $VLANS ]]; then
  MODE_TEXT="VLSM (her ag icin buyume payi: $SPARE host)"
  VLANS=${VLANS// /}
  IFS=',' read -ra ITEMS <<<"$VLANS"

  N=0
  for item in "${ITEMS[@]}"; do
    name=${item%%:*}
    hosts=${item#*:}
    [[ $item == *:* && -n $name && $hosts =~ ^[0-9]+$ ]] \
      || die "hatali giris '$item'. Format: ad:host (ornek Sunucu:20)"
    hosts=$(( 10#$hosts ))
    (( hosts >= 1 )) || die "host sayisi en az 1 olmali: '$item'"

    NAME[N]=$name
    HOSTS[N]=$hosts
    # Gereken adres: host + buyume payi + gateway (1) + ag/broadcast (2)
    SIZE[N]=$(pow2_ceil $(( hosts + SPARE + 3 )))
    N=$(( N + 1 ))
  done

  # Buyukten kucuge sirala; esitlikte giris sirasi korunur
  ORDER=$(for (( i = 0; i < N; i++ )); do echo "${SIZE[i]} $i"; done \
          | sort -k1,1nr -k2,2n | cut -d' ' -f2)

  # Bloklari art arda yerlestir (buyukten kucuge oldugu icin hizalar tutar)
  CUR=$BASE_INT
  for i in $ORDER; do
    (( CUR + SIZE[i] <= END_INT )) \
      || die "/$PFX blok yetmiyor: '${NAME[i]}' icin yer kalmadi. Daha buyuk ana blok secin."
    printf '%s\t%s\t%s\t%s\t%s\n' "$CUR" "${SIZE[i]}" "${NAME[i]}" "${HOSTS[i]}" "KULLANIM" >> "$TMP"
    USED=$(( USED + SIZE[i] ))
    CUR=$(( CUR + SIZE[i] ))
  done

  # Kalan alan: hizali bloklara bol ve BOS olarak ekle
  while (( CUR < END_INT )); do
    rem=$(( END_INT - CUR ))
    s=1
    while (( s * 2 <= rem )); do s=$(( s * 2 )); done
    while (( CUR % s != 0 )); do s=$(( s / 2 )); done
    printf '%s\t%s\t%s\t%s\t%s\n' "$CUR" "$s" "BOS" "-" "BOS" >> "$TMP"
    CUR=$(( CUR + s ))
  done

# ---------------------------------------------------------------- ESIT
else
  MODE_TEXT="ESIT BOLME"
  [[ $COUNT =~ ^[0-9]+$ ]] || die "-n sayi olmali"
  COUNT=$(( 10#$COUNT ))
  (( COUNT >= 1 )) || die "-n en az 1 olmali"

  P=$(pow2_ceil "$COUNT")          # blok sayisi 2'nin kuvveti olmak zorunda
  SZ=$(( TOTAL / P ))              # her blogun boyutu
  (( SZ >= 4 )) || die "$P parca icin blok cok kucuk. En az /30 olmali"

  LABELS=${LABELS// /}
  IFS=',' read -ra LBL <<<"$LABELS"

  for (( i = 0; i < P; i++ )); do
    start=$(( BASE_INT + i * SZ ))
    if (( i < COUNT )); then
      label=${LBL[i]:-Parca-$(( i + 1 ))}
      printf '%s\t%s\t%s\t%s\t%s\n' "$start" "$SZ" "$label" "-" "KULLANIM" >> "$TMP"
      USED=$(( USED + SZ ))
    else
      printf '%s\t%s\t%s\t%s\t%s\n' "$start" "$SZ" "BOS" "-" "BOS" >> "$TMP"
    fi
  done

  if (( P != COUNT )); then
    NOTE="$COUNT parca istendi, 2'nin kuvveti olan $P'e yuvarlandi. Fazla $(( P - COUNT )) blok BOS kaldi."
  fi
fi

FREE=$(( TOTAL - USED ))
PCT=$(( FREE * 100 / TOTAL ))

# ---------------------------------------------------------------- tablo
# emit txt|md : TMP dosyasini adres sirasina gore tablo olarak yazar
emit() {
  local fmt=$1 start size name req kind p mask bc gw hr net us
  if [[ $fmt == md ]]; then
    echo "| AD | AG | MASKE | GATEWAY | HOST ARALIGI | BROADCAST | ISTENEN | KULLANILABILIR |"
    echo "|---|---|---|---|---|---|---|---|"
  else
    printf '%-10s %-18s %-16s %-16s %-30s %-16s %-9s %s\n' \
      AD AG MASKE GATEWAY HOST_ARALIGI BROADCAST ISTENEN KULLANILABILIR
  fi

  sort -n -k1,1 "$TMP" | while IFS=$'\t' read -r start size name req kind; do
    p=$(size_to_prefix "$size")
    net="$(int2ip "$start")/$p"
    mask=$(int2ip $(( (0xFFFFFFFF << (32 - p)) & 0xFFFFFFFF )))
    bc=$(int2ip $(( start + size - 1 )))
    us=$(( size - 2 ))
    if [[ $kind == BOS ]]; then
      gw="-"; hr="-"
    else
      gw=$(int2ip $(( start + 1 )))
      hr="$(int2ip $(( start + 2 ))) - $(int2ip $(( start + size - 2 )))"
    fi
    if [[ $fmt == md ]]; then
      echo "| $name | $net | $mask | $gw | $hr | $bc | $req | $us |"
    else
      printf '%-10s %-18s %-16s %-16s %-30s %-16s %-9s %s\n' \
        "$name" "$net" "$mask" "$gw" "$hr" "$bc" "$req" "$us"
    fi
  done
}

echo
echo "Ana blok : $(int2ip "$BASE_INT")/$PFX  ($TOTAL adres)"
echo "Mod      : $MODE_TEXT"
[[ -n $NOTE ]] && echo "Not      : $NOTE"
echo
emit txt
echo
echo "Kullanilan: $USED adres | Bos: $FREE adres ($PCT%)"
echo "KULLANILABILIR gateway dahil host sayisidir."

# ---------------------------------------------------------------- markdown
if [[ -n $OUT ]]; then
  {
    echo "# IP Plani"
    echo
    echo "- **Ana blok:** $(int2ip "$BASE_INT")/$PFX ($TOTAL adres)"
    echo "- **Mod:** $MODE_TEXT"
    [[ -n $NOTE ]] && echo "- **Not:** $NOTE"
    echo
    emit md
    echo
    echo "Kullanilan: $USED adres, bos: $FREE adres ($PCT%)."
  } > "$OUT"
  echo "Markdown yazildi: $OUT"
fi
```
---
<div align="center">

## Subnet Hesaplayıcı

</div>

```bash
#!/bin/sh
# ============================================================================
# subnet.sh - IPv4 subnet hesaplayici
#
# Kullanim:
#   ./subnet.sh 192.168.1.10/24
#   ./subnet.sh 192.168.1.10 255.255.255.0
#   ./subnet.sh 10.0.0.5/30
#   ./subnet.sh 10.0.0.5 30
#
# Verilen IP'nin bulundugu agi hesaplar:
#   - Ag adresi, maske, wildcard, prefix, toplam ve kullanilabilir adres sayisi
#   - Ilk ve son kullanilabilir host, broadcast adresi
#   - Verilen IP'nin turu (host / ag / broadcast), onceki ve sonraki host
#   - IP, maske ve ag adresinin ikili (binary) gosterimi
#
# Notlar:
#   /31 : RFC 3021 geregi iki adres de host olarak kullanilir.
#   /32 : Tek adres; ag ve host ayni.
#   Ozel adres tipi (RFC 1918 gibi) da gosterilir.
# ============================================================================

# ---------------------------------------------------------------- yardim
show_help() {
  awk 'NR==1{next} /^# =+$/{c++; if (c==2) exit; next} c==1{sub(/^# ?/,""); print}' "$0"
  exit 0
}

die() {
  echo "HATA: $*" >&2
  exit 1
}

# ---------------------------------------------------------------- IP yardimcilari
# "a.b.c.d" -> tek sayi
ip2int() {
  _old=$IFS; IFS=.; set -- $1; IFS=$_old
  echo $(( ($1 << 24) | ($2 << 16) | ($3 << 8) | $4 ))
}

# tek sayi -> "a.b.c.d"
int2ip() {
  echo "$(( ($1 >> 24) & 255 )).$(( ($1 >> 16) & 255 )).$(( ($1 >> 8) & 255 )).$(( $1 & 255 ))"
}

# Gecerli IPv4 adresi mi? (0-255, bas sifir yok)
valid_ip() {
  _old=$IFS; IFS=.; set -- $1; IFS=$_old
  [ $# -eq 4 ] || return 1
  for _o do
    case $_o in
      ''|*[!0-9]*) return 1 ;;
      0?*)         return 1 ;;
    esac
    [ "$_o" -le 255 ] || return 1
  done
  return 0
}

# Maske sayisindan prefix uzunlugu (0xFFFFFF00 -> 24). Bitisik degilse hata.
mask_to_pfx() {
  _m=$1
  _p=0
  while [ "$_p" -le 32 ]; do
    if [ $(( (0xFFFFFFFF << (32 - _p)) & 0xFFFFFFFF )) -eq "$_m" ]; then
      echo "$_p"
      return 0
    fi
    _p=$(( _p + 1 ))
  done
  return 1
}

# Sayiyi 8'li gruplarla ikili (binary) yazar
to_bin() {
  _n=$1
  _out=""
  _i=3
  while [ "$_i" -ge 0 ]; do
    _o=$(( (_n >> (_i * 8)) & 255 ))
    _bits=""
    _j=7
    while [ "$_j" -ge 0 ]; do
      _bits="$_bits$(( (_o >> _j) & 1 ))"
      _j=$(( _j - 1 ))
    done
    if [ -z "$_out" ]; then _out=$_bits; else _out="$_out.$_bits"; fi
    _i=$(( _i - 1 ))
  done
  echo "$_out"
}

# Adres tipini belirler
addr_type() {
  _a=$(( ($1 >> 24) & 255 ))
  _b=$(( ($1 >> 16) & 255 ))
  if   [ "$_a" -eq 10 ]; then echo "Ozel (RFC 1918)"
  elif [ "$_a" -eq 172 ] && [ "$_b" -ge 16 ] && [ "$_b" -le 31 ]; then echo "Ozel (RFC 1918)"
  elif [ "$_a" -eq 192 ] && [ "$_b" -eq 168 ]; then echo "Ozel (RFC 1918)"
  elif [ "$_a" -eq 127 ]; then echo "Loopback"
  elif [ "$_a" -eq 169 ] && [ "$_b" -eq 254 ]; then echo "Link-local (APIPA)"
  elif [ "$_a" -eq 100 ] && [ "$_b" -ge 64 ] && [ "$_b" -le 127 ]; then echo "Paylasimli adres (CGNAT)"
  elif [ "$_a" -ge 224 ] && [ "$_a" -le 239 ]; then echo "Multicast"
  elif [ "$_a" -ge 240 ]; then echo "Rezerve"
  else echo "Genel (public)"
  fi
}

# ---------------------------------------------------------------- argumanlar
[ $# -ge 1 ] || { show_help; }
case $1 in
  -h|--help) show_help ;;
esac

IP=""; PFX=""
case $1 in
  */*)
    IP=${1%/*}
    PFX=${1#*/}
    [ $# -eq 1 ] || die "CIDR yazildiysa ikinci arguman verilmez"
    ;;
  *)
    IP=$1
    [ -n "$2" ] || die "maske gerekli. Ornek: 192.168.1.10/24 veya 192.168.1.10 255.255.255.0"
    if valid_ip "$2"; then
      PFX=$(mask_to_pfx "$(ip2int "$2")") || die "gecersiz maske: $2"
    else
      PFX=$2
    fi
    ;;
esac

valid_ip "$IP" || die "gecersiz IP adresi: $IP"
case $PFX in
  ''|*[!0-9]*) die "prefix sayi olmali: $PFX" ;;
esac
[ "$PFX" -le 32 ] || die "prefix 0-32 arasinda olmali: $PFX"

# ---------------------------------------------------------------- hesaplama
IPI=$(ip2int "$IP")
TOTAL=$(( 1 << (32 - PFX) ))
MASK=$(( (0xFFFFFFFF << (32 - PFX)) & 0xFFFFFFFF ))
WILD=$(( 0xFFFFFFFF ^ MASK ))
NET=$(( IPI & MASK ))
BC=$(( NET + TOTAL - 1 ))

case $PFX in
  32) FIRST=$NET;             LAST=$NET; USABLE=1 ;;
  31) FIRST=$NET;             LAST=$BC;  USABLE=2 ;;
  *)  FIRST=$(( NET + 1 ));   LAST=$(( BC - 1 )); USABLE=$(( TOTAL - 2 )) ;;
esac

# Verilen IP'nin rolu
if   [ "$PFX" -le 30 ] && [ "$IPI" -eq "$NET" ]; then ROLE="Ag adresi (host degil)"
elif [ "$PFX" -le 30 ] && [ "$IPI" -eq "$BC" ];  then ROLE="Broadcast adresi (host degil)"
elif [ "$PFX" -eq 32 ]; then ROLE="Tek adres (/32)"
else ROLE="Host"
fi

# Onceki ve sonraki kullanilabilir host
if [ "$IPI" -lt "$FIRST" ]; then
  NEXT_H=$(int2ip "$FIRST")
elif [ "$IPI" -lt "$LAST" ]; then
  NEXT_H=$(int2ip $(( IPI + 1 )))
else
  NEXT_H="yok (son host)"
fi

if [ "$IPI" -gt "$LAST" ]; then
  PREV_H=$(int2ip "$LAST")
elif [ "$IPI" -gt "$FIRST" ]; then
  PREV_H=$(int2ip $(( IPI - 1 )))
else
  PREV_H="yok (ilk host)"
fi

# ---------------------------------------------------------------- cikti
echo
echo "Girdi: $IP/$PFX"
echo
echo "AG BILGISI"
printf '  %-17s: %s\n' "Ag adresi"      "$(int2ip "$NET")"
printf '  %-17s: %s\n' "Maske"          "$(int2ip "$MASK")"
printf '  %-17s: %s\n' "Wildcard"       "$(int2ip "$WILD")"
printf '  %-17s: /%s\n' "Prefix"        "$PFX"
printf '  %-17s: %s\n' "Toplam adres"   "$TOTAL"
printf '  %-17s: %s\n' "Kullanilabilir" "$USABLE"
echo
echo "HOST ARALIGI"
printf '  %-17s: %s\n' "Ilk host"       "$(int2ip "$FIRST")"
printf '  %-17s: %s\n' "Son host"       "$(int2ip "$LAST")"
printf '  %-17s: %s\n' "Broadcast"      "$(int2ip "$BC")"
echo
echo "GIRILEN IP"
printf '  %-17s: %s\n' "Adres"          "$(int2ip "$IPI")"
printf '  %-17s: %s\n' "Rol"            "$ROLE"
printf '  %-17s: %s\n' "Onceki host"    "$PREV_H"
printf '  %-17s: %s\n' "Sonraki host"   "$NEXT_H"
printf '  %-17s: %s\n' "Adres tipi"     "$(addr_type "$IPI")"
echo
echo "IKILI GOSTERIM (BINARY)"
printf '  %-8s: %s\n' "IP"    "$(to_bin "$IPI")"
printf '  %-8s: %s\n' "Maske" "$(to_bin "$MASK")"
printf '  %-8s: %s\n' "Ag"    "$(to_bin "$NET")"
echo
```
