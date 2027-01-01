# auxForever — OctoWoW Forever

aux, the auction house addon, adapted to the OctoWoW server. Based on [auxForever](https://github.com/TylerHampton/aux-forever) 0.10.1 by Tyler Hampton, itself built on [aux](https://github.com/shirsig/aux-addon) by shirsig.

Target client: OctoWoW Forever (interface 16001).

**Status:** works in game. The Auctions tab and a complete Full scan were confirmed on 30 December 2026, the Sniper's rounds on 1 January 2027; the rest was checked in simulation.

## Why it needs its own version

The client is modern, but the server behind it is a 1.12 one, and the auction house is translated between the two. That brings rules the original addon does not know.

| | Original | Here |
| --- | --- | --- |
| Buying trade goods | Offers 1, 5, 10; the server only sells whole stacks | Offers quantities that end on a whole stack. If one is refused, nothing is bought and the next one is proposed |
| Full scan | The game's own list stops at 1000 auctions | Reads every auction, 50 at a time; without that list, materials and consumables only |
| Selling gear with a random ending ("of the Owl") | Priced from another ending | Only listings of the same ending count |
| Sniper on "All" | Never finishes its first round | Reads materials and consumables group by group. Gear is not in "All": pick its category under "More..." (first 1000 auctions only) |
| Durations shown | Those of Blizzard's client | 6, 24 and 72 hours |
| Price history | One for all realms | One per realm |
| Item details | Shifted by the client's 1.12 `GetItemInfo` | Put in order, saved ones included |
| Slow answers | Gives up after 10 to 20 seconds | Waits up to 75 seconds |

Most of what is specific to OctoWoW is in `auxForever/core/octo.lua`. The first commit is the untouched original, so `git diff` shows every change.

## Full scan

It takes several minutes (45,478 auctions on 29 December 2026). A search or the Post tab stops it: the lowest prices read so far are kept, but the next scan starts over.

## Commands

- `/aux`: all the commands of the original.
- `/aux octo`: what the addon found out about the server.
- `/aux octo log`: slow or missing answers.
- `/aux octo reset`: forget it and find out again.

## Installation

1. On GitHub, use **Code → Download ZIP** and unzip it.
2. Copy `auxForever` into `_forever_\Interface\AddOns` inside your game folder, in place of the original if you have it.
3. Restart the game completely (a `/reload` is not enough for new files).

See also `auxForever/LISEZMOI.md` (French).

## Credits

shirsig (Simon) for aux, Tyler Hampton for auxForever. Neither is involved in this version: please report its problems here, not to them.

## Licence

auxForever's changes are under the [MIT licence](LICENSE), and so are the changes made here. The original aux code has no licence file; its author allowed Tyler Hampton to use and distribute it, as quoted in [his README](https://github.com/TylerHampton/aux-forever#readme).

See [CHANGELOG.md](CHANGELOG.md) for the history of this repository.
