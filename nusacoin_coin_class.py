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
