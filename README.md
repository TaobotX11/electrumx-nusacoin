# ElectrumX untuk Nusacoin (NUX)

<<<<<<< HEAD
Repositori ini merupakan percabangan dari ([CasverElectrumX](https://github.com/casver/electrumx-nusacoin#)) 
=======
>>>>>>> a8d21ee... ElectrumX server for Nusacoin (NUX)
Server Electrum ([ElectrumX](https://github.com/spesmilo/electrumx)) untuk **Nusacoin (NUX)**:
definisi koin, konfigurasi produksi (systemd), installer otomatis, dan harness simulasi
lokal yang menjalankan ElectrumX asli **tanpa** perlu node atau blockchain Nusacoin.

Semua parameter diekstrak langsung dari source [`TaobotX11/nusacoin`](https://github.com/TaobotX11/nusacoin)
(`chainparams.cpp`) dan diverifikasi terhadap kode ElectrumX (lihat `docs/simulation-log.txt`).

## Struktur repo

```
.
├── nusacoin_coin_class.py            # definisi koin -> tempel ke coins.py ElectrumX
├── install-electrumx-nusacoin.sh     # installer otomatis (Ubuntu/Debian)
├── config/
│   ├── electrumx-nusacoin.env        # environment ElectrumX (template)
│   ├── electrumx-nusacoin.service    # unit systemd
│   └── nusacoin.conf                 # konfigurasi daemon Nusacoin (template)
└── docs/
    └── simulation-log.txt            # log hasil uji (bukti running, tanpa node asli)
```

## Parameter kunci (terverifikasi)

| Item | Nilai |
|---|---|
| Block hash algo | X11 (`dash_hash`) |
| SegWit | aktif (DeserializerSegWit) |
| Genesis hash | `0000017123d6f996589bc2e58bb5502218012ac7f527ab599a3be84c1951c669` |
| P2PKH / P2SH verbyte | `0x35` / `0x4b` |
| RPC port daemon | `28832` |
| P2P port | `28573` |
| Port ElectrumX | TCP `50001`, SSL `50002`, admin RPC `8000` |

## Prasyarat

Server Linux (Ubuntu/Debian, idealnya SSD) dengan **daemon Nusacoin (`nusacoind`) tersinkron
penuh** dan dijalankan dengan `txindex=1` (node non-pruning).

<<<<<<< HEAD
=======
## Kompatibilitas OS & Python

Didukung mulai **Ubuntu 20.04 (Python 3.8.10)** sampai Ubuntu 24.04 / Debian 12.
Installer mendeteksi versi Python sistem lalu otomatis memilih versi ElectrumX yang
cocok (bisa dioverride lewat `ELECTRUMX_REF`); Python < 3.8 ditolak.

| Python | Contoh OS | ElectrumX terpilih | Hook hash X11 | Catatan |
|---|---|---|---|---|
| ≥ 3.10 | Ubuntu 22.04/24.04, Debian 12 | `master` (2.x) | `header_hash_rev` | layout `src/electrumx/`, LevelDB via extra `[leveldb]` |
| 3.8 / 3.9 | **Ubuntu 20.04 (3.8.10)** | `1.16.0` | `header_hash` | layout `electrumx/`, `plyvel` dependensi bawaan |

Di Ubuntu 20.04 **tidak perlu memasang Python baru**: ElectrumX 1.16.0 adalah rilis
resmi terakhir yang mendukung Python 3.8, dan installer menambal `coins.py` dengan
varian API yang sesuai secara otomatis (dideteksi dari source hasil checkout, bukan
dari nama ref, jadi pin manual apa pun tetap mendapat varian yang benar).

>>>>>>> a8d21ee... ElectrumX server for Nusacoin (NUX)
## Instalasi cepat (produksi)

```bash
sudo bash install-electrumx-nusacoin.sh
```

Installer akan: memasang dependensi sistem (termasuk `libleveldb-dev`), membuat user
`electrumx`, meng-clone ElectrumX ke `/opt/electrumx`, menambahkan kelas Nusacoin ke
`coins.py`, membuat virtualenv + memasang ElectrumX, `plyvel`, `dash_hash`, membuat
sertifikat SSL, lalu memasang file env dan service systemd.

<<<<<<< HEAD
Untuk mengunci versi ElectrumX (lihat catatan kompatibilitas): `sudo ELECTRUMX_REF=1.20.x bash install-electrumx-nusacoin.sh`
=======
Untuk mengunci versi ElectrumX secara manual (lihat *Kompatibilitas OS & Python*):
`sudo ELECTRUMX_REF=1.16.0 bash install-electrumx-nusacoin.sh`
>>>>>>> a8d21ee... ElectrumX server for Nusacoin (NUX)

## Konfigurasi

1. Daemon — pastikan `~/.nusacoin/nusacoin.conf` memuat minimal (lihat `config/nusacoin.conf`):
   ```
   server=1
   txindex=1
   rpcuser=...
   rpcpassword=...
   rpcport=28832
   ```
   Bila `txindex=1` baru ditambahkan: `nusacoind -reindex`, lalu tunggu sinkron penuh.
2. ElectrumX — edit `/etc/electrumx-nux/electrumx-nusacoin.env`, samakan kredensial RPC:
   ```
   DAEMON_URL=http://USER:PASSWORD@127.0.0.1:28832/
   ```

## Menjalankan

```bash
sudo systemctl enable --now electrumx-nusacoin
sudo journalctl -u electrumx-nusacoin -f
```

Saat pertama, ElectrumX mengindeks dari genesis (lebih cepat di SSD).

## Verifikasi

```bash
sudo -u electrumx /opt/electrumx/venv/bin/electrumx_rpc getinfo
```

Dari mesin lain (buka firewall 50001/50002):
```bash
printf '{"id":1,"method":"server.version","params":["t","1.4"]}\n' | nc <IP_SERVER> 50001
openssl s_client -connect <IP_SERVER>:50002
```

## Hubungkan dompet Electrum

Electrum → **Tools → Network → Server**: `IP_SERVER:50002:s` (SSL) atau `IP_SERVER:50001:t`
(TCP); matikan auto-connect.

## Bukti uji (tanpa node asli)

Sebelum rilis, server ini diuji dengan menjalankan `electrumx_server` **asli** melawan
node Nusacoin tiruan (hanya menyajikan blok genesis). ElectrumX memuat kelas koin,
membuka LevelDB, **memverifikasi blok genesis lewat X11**, lalu membuka port dan melayani
klien Electrum. Log lengkapnya ada di [`docs/simulation-log.txt`](docs/simulation-log.txt).

Ringkasan hasil:
- `genesis X11 ... match=True`
- `verified genesis block with hash 0000017123d6...c669`
- `caught up to height 0` / `TCP server listening on 127.0.0.1:50001`
- `HEADER MATCHES GENESIS -> True`

## Troubleshooting

**Kompatibilitas versi daemon (penting).** Source Nusacoin tampak berbasis Bitcoin Core
lebih lama (~v22–v23). Kelas koin sengaja hanya mensyaratkan `txindex`, jadi server
harusnya start. Jika muncul error RPC pada method/indeks yang belum ada di node-mu, pin
<<<<<<< HEAD
ElectrumX ke rilis sezaman via `ELECTRUMX_REF`. API hash juga beda antar versi: master
memakai `header_hash_rev`, rilis lama memakai `header_hash`.
=======
ElectrumX ke rilis sezaman via `ELECTRUMX_REF` (mis. `1.16.0`, yang juga dipakai otomatis
di Python 3.8/3.9). API hash juga beda antar versi: master memakai `header_hash_rev`,
rilis 1.16.x memakai `header_hash` — installer memilih varian yang benar secara otomatis.
>>>>>>> a8d21ee... ElectrumX server for Nusacoin (NUX)

**`required envvar DB_ENGINE not set`.** Pasang dependency DB: `plyvel` (LevelDB) atau
`rocksdb-ng` (RocksDB). DB tidak kompatibel lintas engine (ganti engine = resync).

**`unknown coin Nusacoin`.** Kelas belum masuk `coins.py` — jalankan ulang installer.

**Jangan jalankan sebagai root** di produksi (gunakan user `electrumx`); jangan set `ALLOW_ROOT`.

## Kredit & Lisensi

ElectrumX oleh Neil Booth dan dikelola oleh para pengembang Electrum
([spesmilo/electrumx](https://github.com/spesmilo/electrumx)). Parameter Nusacoin dari
[TaobotX11/nusacoin](https://github.com/TaobotX11/nusacoin). Dirilis di bawah lisensi MIT
(lihat `LICENSE`), mengikuti lisensi ElectrumX.
