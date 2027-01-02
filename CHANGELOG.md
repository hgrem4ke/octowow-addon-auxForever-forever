# Changelog

## 2027-01-02 — 0.10.1-octo4

### Added
- An icon in the game's addon list, where a question mark was shown: the game's own stacks of gold coins.

## 2026-12-30 — 0.10.1-octo3

### Fixed
- The Sniper stayed on "first round, reading the item list..." for as long as a search left running on the Search tab had not ended. It now stops that search; Resume on the Search tab goes on with it.
- A Sniper round stopped by a purchase or another tab started over from its first group. It goes on where it was.

### Changed
- While a Full scan runs, the Sniper says that it waits for it.

### Checked
- In game (1 January 2027): the Sniper goes through its groups. The stuck Sniper was also reproduced in simulation and is gone there.

## 2026-12-30 — 0.10.1-octo2

### Fixed
- Error "bad argument #1 to 'max' (number expected, got string)" on the Auctions tab. The client has a global `GetItemInfo` that returns its values in the order of 1.12, so required level, stack size and vendor price were read from the wrong place.
- Item details already saved in the wrong order are repaired at the next login.
- Your own auctions showed no name while the game was still loading the item.

### Changed
- Stopping a Full scan says how far it got, and is written to `/aux octo log`.

### Checked
- In game: the error on the Auctions tab is gone, and a Full scan runs to the end.

## 2026-12-29 — 0.10.1-octo1, first version for OctoWoW Forever

### Added
- Buying by whole stacks.
- Full scan through the server's complete auction list, or by groups of names when that list does not answer.
- One price history per realm. Settings and searches saved by the original are kept; its first prices are not, because they were incomplete.
- OctoWoW's own items in autocompletion.
- `/aux octo`, `/aux octo log`, `/aux octo reset`.

### Changed
- Durations of 6, 24 and 72 hours.
- Longer waits for the server's answers.
- The Sniper reads large categories group by group.
- Companion App prices are off: they are those of Blizzard's realms.

### Fixed
- Gear with a random ending was priced from another ending.

### Checked
- In simulation only, against a stand-in for OctoWoW's auction house.
