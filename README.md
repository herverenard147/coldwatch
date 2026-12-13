# Coldwatch

A Gno realm that keeps a public ledger of electricity readings for cold rooms and flags abnormal consumption.

Cold rooms are the biggest power cost for small food retailers in Abidjan, and a failing compressor shows up as a jump in consumption days before the food spoils. Coldwatch makes those readings public and tamper-evident, so a site owner, a technician and an auditor see the same numbers.

## How it works
- `Report(siteName, wh)` records a reading in watt-hours for a site and returns `true` when it is an anomaly.
- A reading is an anomaly when the site already has 3 readings and the new one is more than 50% above the running average.
- `Render("")` shows all sites; `Render("<site>")` shows one site's readings and flags them.
- Input checks: name of 1 to 32 characters without `| [ ] ( )` or newlines, reading strictly positive, at most 200 readings per site.

Limits, stated plainly: there is no caller authentication, so anyone can post readings, and the anomaly rule is a plain threshold, not a model.

## Run the tests
```
gno test -v .
```

## Deploy
Replace the address in `gnomod.toml` with your own `g1...` address, then:
```
gnokey maketx addpkg -pkgpath "gno.land/r/<your-g1-address>/coldwatch" -pkgdir . \
  -gas-fee 5000ugnot -gas-wanted 5000000 -chainid <chain-id> -remote <rpc> <key-name>
```
Testnet: `onyx-1`, `https://rpc.onyx.testnets.gno.land:443`. Mainnet: `gnoland-1`, `https://rpc.gno.land:443`.

## Use
```
gnokey maketx call -pkgpath "gno.land/r/<your-g1-address>/coldwatch" -func Report \
  -args "abidjan-1" -args "1000" -gas-fee 2000ugnot -gas-wanted 2000000 -chainid <chain-id> -remote <rpc> <key-name>
```

## License
MIT
