<<<<<<< HEAD
=======
# Definisi koin Nusacoin (NUX) -- ditempel ke electrumx/lib/coins.py.
# Installer melakukannya otomatis dan memilih nama hook hash yang tepat.
#
# API hash berbeda antar versi ElectrumX (satu-satunya perbedaan varian):
#   - ElectrumX master/2.x (Python >= 3.10, mis. Ubuntu 22.04+) : hook `header_hash_rev`
#   - ElectrumX 1.16.x     (Python 3.8/3.9, mis. Ubuntu 20.04)  : hook `header_hash`
# REQUIRED_DAEMON_INDEXES hanya dikenal ElectrumX 2.x; di 1.16.x atribut ini
# diabaikan tanpa efek.

>>>>>>> a8d21ee... ElectrumX server for Nusacoin (NUX)
class Nusacoin(Coin):
    NAME = "Nusacoin"
    SHORTNAME = "NUX"
    NET = "mainnet"
    GENESIS_HASH = ('0000017123d6f996589bc2e58bb55022'
                    '18012ac7f527ab599a3be84c1951c669')
    P2PKH_VERBYTE = bytes.fromhex("35")
    P2SH_VERBYTES = (bytes.fromhex("4b"),)
    DESERIALIZER = lib_tx.DeserializerSegWit
    REQUIRED_DAEMON_INDEXES = ("txindex",)
    RPC_PORT = 28832
    TX_COUNT = 90261
    TX_COUNT_HEIGHT = 64700
    TX_PER_BLOCK = 2
    PEERS = []

<<<<<<< HEAD
=======
    # Untuk ElectrumX 1.16.x (Python 3.8.10 / Ubuntu 20.04) ganti nama method
    # ini menjadi `header_hash` -- badan method sama persis.
>>>>>>> a8d21ee... ElectrumX server for Nusacoin (NUX)
    @classmethod
    def header_hash_rev(cls, header):
        import dash_hash
        return dash_hash.getPoWHash(header)


class NusacoinTestnet(Nusacoin):
    SHORTNAME = "tNUX"
    NET = "testnet"
    P2PKH_VERBYTE = bytes.fromhex("6f")
    P2SH_VERBYTES = (bytes.fromhex("c4"),)
    RPC_PORT = 18332
    TX_COUNT = 1
    TX_COUNT_HEIGHT = 1
    TX_PER_BLOCK = 1
    PEERS = []
