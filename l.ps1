# lab.ps1 - okul lab PC'sinden devbox'a kolay giris + dosya cozdurme
# Oturum basina BIR KEZ yukle:
#   ssh -p 11702 labai@5.tcp.eu.ngrok.io "cat ~/.lab/lab.ps1" | Out-String | iex
# Adres (ngrok) degisince asagidaki LH/LP'yi guncelle.
# Guncel adresi ogren (evden/telefondan, Tailscale): ssh agent@devbox '~/bin/ngrok-addr.sh'

# ===== AYARLAR =====
$script:LH     = '5.tcp.eu.ngrok.io'      # ngrok host
$script:LP     = '11702'                  # ngrok port
$script:LU     = 'labai'                  # kullanici
$script:SRC    = "$HOME\Desktop\lab"      # kaynak klasorler (Windows)
$script:OUT    = "$HOME\Desktop"          # sonuclar buraya iner
$script:RWD    = 'work'                   # devbox calisma dizini (~/work)
$script:SOLVER = 'claude -p'              # alternatif: 'opencode run'
# ===================

function lab_gir {
  # tmux oturumuna gir: kopsan/ciksan bile claude devboxta yasamaya devam eder
  ssh -t -p $LP "$LU@$LH" "tmux new -A -s lab"
}

function lab_ver($klasor) {
  if (-not $klasor) { 'kullanim: lab_ver <klasor>'; return }
  ssh -p $LP "$LU@$LH" "mkdir -p ~/$RWD"
  scp -r -P $LP "$SRC\$klasor" "${LU}@${LH}:~/$RWD/"
}

function lab_al($ad) {
  if (-not $ad) { 'kullanim: lab_al <ad>'; return }
  scp -r -P $LP "${LU}@${LH}:~/$RWD/$ad" "$OUT"
}

function lab_coz($klasor, $istek = 'Bu klasordeki icerigi coz, cozumu acik ve tek parca yaz.') {
  if (-not $klasor) { 'kullanim: lab_coz <klasor> ["istek"]'; return }
  lab_ver $klasor
  ssh -p $LP "$LU@$LH" "bash -lc 'cd ~/$RWD/$klasor && $SOLVER `"$istek`" | tee _cozum.txt'"
  scp -P $LP "${LU}@${LH}:~/$RWD/$klasor/_cozum.txt" "$OUT\${klasor}_cozum.txt"
  "-> $OUT\${klasor}_cozum.txt"
}

function lab_yardim {
  Write-Host @"
lab komutlari:
  lab_gir                   devboxa gir (tmux + claude/opencode)
                            cikis: exit   |   tmux'tan ayril (oturum yasasin): Ctrl-b sonra d
  lab_ver <klasor>          Desktop\lab\<klasor>  ->  devbox ~/work/
  lab_coz <klasor> [istek]  klasoru yolla, $SOLVER ile cozdur, <klasor>_cozum.txt'yi Desktop'a indir
  lab_al  <ad>              devbox ~/work/<ad>  ->  Desktop
  lab_yardim                bu liste
Not: dosya transferini hep Windows baslatir (devbox lab PC'ye uzanamaz).
Adres degisince lab.ps1'deki LH/LP'yi guncelle.
"@
}

lab_yardim
