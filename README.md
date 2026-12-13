# Linux Eğitimi 2026 — Orta–İleri Seviye

İki günlük orta–ileri seviye Linux eğitiminin sunum dizisi. Her başlık ayrı bir sunumdur ve içerik LPIC-1 / LPIC-2 hedefleriyle eşleştirilerek ilerler.

## Hedef kitle

Linux’u temel düzeyde kullanmış; sunucu yönetimi, güvenlik ve otomasyon tarafında derinleşmek isteyen sistem yöneticileri, DevOps ve güvenlik ekipleri.

## Program ve LPIC eşleşmesi

13 modülün tamamı hazır; “Sunum” sütunundan PDF’e ve HTML sunuma doğrudan ulaşılabilir.

### 1. Gün — Sistemi derinlemesine tanımak ve yönetmek

| # | Modül | Konular | LPIC | Sunum | Durum |
|---|-------|---------|------|-------|-------|
| 1 | [Linux ve hızlı tekrar](gun1/01-linux-ve-hizli-tekrar/) | Çalışma mantığı, dağıtım aileleri, kurumsal dağıtımlar ve güvenlik, shell’e giriş, temel komutlar, seviye kontrolü | LPIC-1 101.1 · 102.4 · 102.5 · 103.1–103.3 · 105.1 · 110.1 — LPIC-2 201.1 · 212 (ön bakış) | [PDF](pdf/sunum-1p1.pdf) · [HTML](gun1/01-linux-ve-hizli-tekrar/sunum-1p1.html) | ✅ Hazır |
| 2 | [Açılış süreçleri ve FHS](gun1/02-acilis-surecleri-ve-fhs/) | UEFI/legacy BIOS, MBR/GPT, Secure Boot, GRUB 2, initramfs, systemd ve servis sırası, FHS, ayrı bölümler ve güvenlik skorları (CIS/STIG), gömülü–sunucu ve arayüzlü–arayüzsüz farkları, açılış sorunları ve kurtarma | LPIC-1 101.2 · 101.3 · 102.1 · 102.2 · 104.3 · 104.7 · 106 — LPIC-2 202.1 · 202.2 · 212 | [PDF](pdf/sunum-1p2.pdf) · [HTML](gun1/02-acilis-surecleri-ve-fhs/sunum-1p2.html) | ✅ Hazır |
| 3 | [Komut satırında ustalık](gun1/03-komut-satirinda-ustalik/) | Pipe ve yönlendirme, here-doc ve süreç ikamesi, metin süzgeçleri, regex, `grep`/`sed`/`awk`, `find`/`xargs`, tar ve sıkıştırma, `diff`/`patch` ve kaynaktan derleme, `vi`, `tmux` | LPIC-1 103.2 · 103.3 · 103.4 · 103.7 · 103.8 — LPIC-2 206.1 · 206.2 | [PDF](pdf/sunum-1p3.pdf) · [HTML](gun1/03-komut-satirinda-ustalik/sunum-1p3.html) | ✅ Hazır |
| 4 | [Kullanıcılar, gruplar, izinler ve kimlik](gun1/04-kullanicilar-izinler-ve-kimlik/) | Kullanıcı/grup yönetimi, kullanıcı bildirimi (`/etc/issue`, motd, `wall`, `/etc/nologin`), SUID/SGID/sticky bit, `umask`, POSIX ACL ve Windows ACL karşılaştırması, richacl, `sudoers`, NSS ve PAM, MFA, SSSD/winbind ile domain üyeliği, LDAP ile giriş, domain admin ve sudo, Samba paylaşımları, NFS sunucusu (`/etc/exports`), Samba AD DC, OpenLDAP sunucusu (slapd, LDIF, cn=config) | LPIC-1 104.5 · 107.1 · 110.1 — LPIC-2 206.3 · 209.1 · 209.2 · 210.2 · 210.3 · 210.4 — LPIC-3 300 (ön bakış) | [PDF](pdf/sunum-1p4.pdf) · [HTML](gun1/04-kullanicilar-izinler-ve-kimlik/sunum-1p4.html) | ✅ Hazır |
| 5 | [Süreç yönetimi](gun1/05-surec-yonetimi/) | Servis ile süreç farkı, sürecin anatomisi ve durumları, sistemde ne çalıştığını bulmak, porttan sürece (`ss -tlnp`, `lsof`, `fuser`), `ps`/`top`/`htop`, sinyaller ve `kill`, `nice`/`renice`/`ionice`, `jobs`/`bg`/`fg` ve `nohup`, `/proc`, sorun giderme | LPIC-1 101.1 · 103.5 · 103.6 — LPIC-2 200.1 | [PDF](pdf/sunum-1p5.pdf) · [HTML](gun1/05-surec-yonetimi/sunum-1p5.html) | ✅ Hazır |
| 6 | [systemd ve servis yönetimi](gun1/06-systemd-ve-servisler/) | Servis ile süreç farkına dönüş, servis olması gerekirken olmayan süreçleri bulmak, `systemctl`, unit dosyası yazma (konumlar, drop-in, `Type=`, `Restart=`, `DynamicUser=`), ağ varken ve yokken davranmak (`network-online.target`, `ExecCondition=`, NetworkManager dispatcher), kaynak sınırları, var olan servisi izlemek (`OnFailure=`, `NRestarts`), `journalctl`/journald, timer’lar ve cron karşılaştırması, servis mi container mı (Podman Quadlet) | LPIC-1 101.3 · 107.2 · 108.2 — LPIC-2 202.1 | [PDF](pdf/sunum-1p6.pdf) · [HTML](gun1/06-systemd-ve-servisler/sunum-1p6.html) | ✅ Hazır |
| 7 | [Paket yönetimi](gun1/07-paket-yonetimi/) | deb ve rpm farkı, paket adı ve sorgulama (`dpkg`/`rpm`), `apt`/`dnf`, depo kavramı ve Debian–RHEL depo düzeni, depo ekleme (deb822, `Signed-By`, `.repo`), üçüncü taraf depo riski, sunucuların depo ve sürüm bilgisi, filo tutarlılığı (anlık görüntü, sürüm kilidi), yerel depo: aynalama ve proxy (apt-mirror, aptly, reposync, Nexus), backport ve güvenlik güncellemeleri, ücretli destek modelleri (Ubuntu Pro, ELTS, RHEL), bağımlılıklar, sürüm sabitleme ve riski, çevrimdışı kurulum | LPIC-1 102.4 · 102.5 | [PDF](pdf/sunum-1p7.pdf) · [HTML](gun1/07-paket-yonetimi/sunum-1p7.html) | ✅ Hazır |

### 2. Gün — Depolama, ağ, güvenlik ve otomasyon

| # | Modül | Konular | LPIC | Sunum | Durum |
|---|-------|---------|------|-------|-------|
| 8 | [Disk ve dosya sistemleri](gun2/08-disk-ve-dosya-sistemleri/) | Diskten dosyaya katmanlar, HDD/SSD/NVMe/eMMC/microSD ve sistemlerdeki karşılıkları, kalıcı adlar, `lsblk`/`blkid`, MBR–GPT, `parted`, sanal diskler (qcow2, VMDK, VHDX, loop), dosya sistemleri ve `mkfs`, bakım (`df`, `du`, `fsck`, `smartctl`), bağlama: tek ağaç, örtülen dizin, yol çözümleme, seçenekler, bind mount, `/etc/fstab`, LVM (yetenekler, oluşturma, genişletme, anlık görüntü, `pvmove`), swap ve zram, ağ depolama (NFS, SMB, iSCSI, Ceph), Docker volume kavramı | LPIC-1 102.1 · 104.1–104.3 — LPIC-2 203 · 204.3 | [PDF](pdf/sunum-2p1.pdf) · [HTML](gun2/08-disk-ve-dosya-sistemleri/sunum-2p1.html) | ✅ Hazır |
| 9 | [Ağ yönetimi](gun2/09-ag-yonetimi/) | İstemci–sunucu modeli, katmanlar, bakır–fiber–Wi-Fi, arayüz adları, adresleme ve CIDR, `ip` (adres, rota, komşu), bir isteğin yolculuğu, `ss` ile dinleyen servisler ve `nc`/`curl`/`openssl` ile iletişim, DNS zinciri ve `dig`/`getent`, BIND ile DNS sunucusu ve bölge dosyaları, statik–dinamik adres, netplan ve nmcli (iki yönlü entegrasyon, RHEL 10 keyfile), bond/VLAN/köprü, NAT ve masquerade (nftables, iptables, firewalld), SSH: bağlantı adımları, `sshd_config` (root erişimi, anahtar–parola), anahtarlar, `~/.ssh/config` ve ProxyJump, tünelleme (-L/-R/-D/-J), `scp`/`rsync`/`sftp`, FTP sunucusu (vsftpd, aktif–pasif, FTPS) | LPIC-1 109.1–109.4 · 110.3 — LPIC-2 205 · 207 · 212.1 · 212.2 · 212.3 | [PDF](pdf/sunum-2p2.pdf) · [HTML](gun2/09-ag-yonetimi/sunum-2p2.html) | ✅ Hazır |
| 10 | [Güvenlik ve sıkılaştırma](gun2/10-guvenlik-ve-sikilastirma/) | Katmanlı savunma, netfilter ve nftables (ufw → iptables-nft, firewalld), ufw ve firewalld (bölge, runtime–permanent), arka planda kural kümesi ve dışarıdan test, Docker ve güvenlik duvarı, servis sıkılaştırma (dinleme adresi, systemd yalıtımı), SSH sıkılaştırma (sshd -T, crypto-policies, MFA), fail2ban (filter, jail, action; `backend = systemd`), DAC–MAC, SELinux (bağlam, AVC, `semanage`/`restorecon`/boolean) ve AppArmor (profil, complain/enforce), TLS kavramları, sertifika kaynakları ve kısalan ömürler, `openssl`, nginx ile HTTPS, kimlik doğrulama türleri, basic auth ve mTLS, nginx reverse proxy, sysctl ve modül kara listesi, SUID envanteri, auditd ve AIDE, CIS/STIG/OpenSCAP/Lynis, paket ve ağ güvenliği, OpenVPN ve WireGuard | LPIC-1 110.1–110.3 — LPIC-2 212 · 208.2 · 208.4 · 212.5 — LPIC-3 303 (giriş) | [PDF](pdf/sunum-2p3.pdf) · [HTML](gun2/10-guvenlik-ve-sikilastirma/sunum-2p3.html) | ✅ Hazır |
| 11 | [Bash ile otomasyon](gun2/11-bash-ile-otomasyon/) | Ne zaman Bash, betik anatomisi ve shebang, değişkenler ve `export`, tırnaklama, parametreler (`$1`, `$#`, `"$@"`, `shift`), parametre genişletme (`:-`, `:?`, `##`, `%`), komut yerine koyma ve aritmetik, `[[ ]]` testleri, `if`/`case`, `for`/`until`, `while read` ve CSV, fonksiyonlar ve `local`, exit code’lar, `set -euo pipefail` ve tuzakları, `trap` ve `mktemp`, sistem mühendisinin betik şablonu (`logger`, `flock`), `bash -x` ve ShellCheck, cron (`/etc/cron.d`, beş tuzak), systemd timer (`OnCalendar`, `Persistent`, `OnFailure`), cron–timer karşılaştırması, disk ve sertifika kontrolü | LPIC-1 105.1 · 105.2 · 107.2 | [PDF](pdf/sunum-2p4.pdf) · [HTML](gun2/11-bash-ile-otomasyon/sunum-2p4.html) | ✅ Hazır |
| 12 | [İzleme ve performans](gun2/12-izleme-ve-performans/) | USE yöntemi, /proc ve /sys (araçların okuduğu yer, PSI), bağlı donanım (`lscpu`, `lspci -k`, `lsusb -t`, `dmidecode`, udev ile tak-çıkar), yük ortalaması ve D durumu, CPU zaman dökümü, `vmstat`, `free` ve available, `iostat -x`, `df`/`du` ve inode, silinmiş ama açık dosya, `lsof`/`fuser`, ağ sayaçları ve bağlantı durumları, `sar` ile geçmiş veri, izleme sistemleri, log yapısı (journald, rsyslog, logrotate), `/var/log` haritası ve öncelikler, `journalctl` sorguları, merkezi log, log analizi boru hatları, 60 saniyelik kontrol listesi | LPIC-2 200.1 · 200.2 — LPIC-1 101.1 · 108.2 | [PDF](pdf/sunum-2p5.pdf) · [HTML](gun2/12-izleme-ve-performans/sunum-2p5.html) | ✅ Hazır |
| 13 | [Sorun giderme senaryoları](gun2/13-sorun-giderme-senaryolari/) | Yöntem (belirti → kanıt → kök neden → düzeltme → önlem), “ne değişti?” soruları; **disk doldu** (df/du, inode, ayrılmış alan, silinmiş açık dosya, güvenli temizlik, kalıcı önlem); **servis başlamıyor** (status sonuç kodları 203/217/226, journal, yapılandırma testleri, `namei`, bağımlılık ve sıralama, sahadan hata mesajları); **SSH bağlanamıyor** (mesaj → katman, `ssh -v`, sunucu logu, StrictModes, AllowUsers, kilitlenmeyi önleme ve konsol); **sistem açılmıyor** (aşama tespiti, GRUB düzenleme ve rescue kabuğu, emergency mode ve fstab, fsck, initramfs, kurtarma ortamı ve chroot, root parolası sıfırlama); olay kaydı ve cep kartı | LPIC-2 202.2 · 205.3 · 200.1 · 203 · 212.3 — LPIC-1 101.2 · 102.2 · 104.2 | [PDF](pdf/sunum-2p6.pdf) · [HTML](gun2/13-sorun-giderme-senaryolari/sunum-2p6.html) | ✅ Hazır |

## Dizin yapısı

```
pdf/
  sunum-1p1.pdf                  # Gün 1 · Modül 1 (yazdırma ve paylaşım)
  sunum-1p2.pdf                  # Gün 1 · Modül 2
  sunum-1p3.pdf                  # Gün 1 · Modül 3
  sunum-1p4.pdf                  # Gün 1 · Modül 4
  sunum-1p5.pdf                  # Gün 1 · Modül 5
  sunum-1p6.pdf                  # Gün 1 · Modül 6
  sunum-1p7.pdf                  # Gün 1 · Modül 7
  sunum-2p1.pdf                  # Gün 2 · Modül 8
  sunum-2p2.pdf                  # Gün 2 · Modül 9
  sunum-2p3.pdf                  # Gün 2 · Modül 10
  sunum-2p4.pdf                  # Gün 2 · Modül 11
  sunum-2p5.pdf                  # Gün 2 · Modül 12
  sunum-2p6.pdf                  # Gün 2 · Modül 13
gun1/
  01-linux-ve-hizli-tekrar/
    sunum-1p1.html               # tek dosyalık sunum (tarayıcıda açılır)
    kaynak/                      # slayt kaynakları: deck.json, deck.css, slides/*.html
  02-acilis-surecleri-ve-fhs/
    sunum-1p2.html
    kaynak/
  03-komut-satirinda-ustalik/
    sunum-1p3.html
    kaynak/
    lab/                         # laboratuvar verisi: access.log, app.conf, hazirla.sh
  04-kullanicilar-izinler-ve-kimlik/
    sunum-1p4.html
    kaynak/
  05-surec-yonetimi/
    sunum-1p5.html
    kaynak/
    lab/                         # hazirla.sh: incelenecek süreçleri başlatır · temizle.sh
  06-systemd-ve-servisler/
    sunum-1p6.html
    kaynak/
    lab/                         # hazirla.sh · temizle.sh · cozum/: örnek unit dosyaları
  07-paket-yonetimi/
    sunum-1p7.html
    kaynak/
    lab/                         # hazirla.sh · temizle.sh · cozum/: çevrimdışı indirme betikleri
gun2/
  08-disk-ve-dosya-sistemleri/
    sunum-2p1.html
    kaynak/
    lab/                         # hazirla.sh: üç loop disk · temizle.sh · cozum/cozum.sh
  09-ag-yonetimi/
    sunum-2p2.html
    kaynak/
    lab/                         # hazirla.sh: ağ ad alanında sunucu (web, ssh) · temizle.sh · cozum/cozum.sh
  10-guvenlik-ve-sikilastirma/
    sunum-2p3.html
    kaynak/
    lab/                         # hazirla.sh: laboratuvar CA’sı ve nginx sitesi (TLS, basic auth, mTLS) · temizle.sh · cozum/
  11-bash-ile-otomasyon/
    sunum-2p4.html
    kaynak/
    lab/                         # hazirla.sh: veri, günlük, CSV, sertifika · temizle.sh · cozum/: betikler, cron, timer
  12-izleme-ve-performans/
    sunum-2p5.html
    kaynak/
    lab/                         # hazirla.sh: yük süreçleri ve log verisi · temizle.sh · cozum/cozum.sh
  13-sorun-giderme-senaryolari/
    sunum-2p6.html
    kaynak/
    lab/                         # boz.sh N (senaryoyu kur) · kontrol.sh N · temizle.sh · cozum/cozum.sh N
```

Dosya adlarındaki `1p1` gün ve modül numarasıdır: `1p1` = 1. Gün, Modül 1; `1p2` = 1. Gün, Modül 2; `2p1` = 2. Gün’ün ilk sunumu (Modül 8).

## Sunumu açmak

- **HTML:** modül klasöründeki `sunum-XpY.html` dosyasını indirip tarayıcıda açın. `←` / `→` ile gezinin, `N` ile konuşmacı notlarını açın, `F` ile tam ekrana geçin. Yazı tipleri Google Fonts’tan yüklenir; internet yoksa sistem yazı tipine düşer.
- **PDF:** `pdf/` klasöründeki `sunum-XpY.pdf` dosyaları 16:9, slayt başına bir sayfadır. Konuşmacı notları PDF’te yer almaz.

## Tasarım

- Renkler HAVELSAN logosunun lacivert ve kırmızı tonlarından türetildi: lacivert `#0B1F3A`, kırmızı `#C8102E`, açık zemin `#F5F6F8`. Resmî kurumsal kimlik kılavuzundaki kodlarla güncellenebilir.
- Yazı tipleri: Space Grotesk (başlık), Inter (metin), JetBrains Mono (kod).
- Her slaytın alt satırında ilgili LPIC hedef numarası yer alır.

## Notlar

- Sürüm ve destek tarihleri Aralık 2026 itibarıyladır; sunumdan önce üretici yaşam döngüsü sayfalarından kontrol edin.
- Seviye kontrolü sorularının ve laboratuvar görevlerinin cevapları konuşmacı notlarındadır (HTML sunumda `N` tuşu).
