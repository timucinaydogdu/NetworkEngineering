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