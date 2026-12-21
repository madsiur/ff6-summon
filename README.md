## FF6 Summon Command Menu

### Description

A character given the Summon command ($19) will now be able to cast any Esper spell through a magic-like menu, givewn he has enough MP to do so and that he has not the Imp status. Relics like Economizer and Gold Hairpin do not affect Summon MP costs.

### Build process

Run `./build.sh` (bash script) with a FF3us 1.0 unheadered ROM named `ff3us-1.0-nh.smc` in the `rom` directory. Output will be a patched ROM named `rom-TIMESTAMP` (`TIMESTAMP` being the date and time of generation) in the `output` directory.

You need bass v18 forked by ARM9 available at [https://github.com/ARM9/bass](https://github.com/ARM9/bass) in the `tools/bass` directory. Alongside the bass program, you must have the `architectures` folder available in `bass/data/` (from the bass github repository). So in other words, the minimum setup for this folder is the following components:

```
bass
architectures
```

### ROM Info

```
File:	    Final Fantasy III (USA).sfc
Size:	    3145728
CRC32:	    a27f1c7a  selected
MD5:	    e986575b98300f721ce27c180264d890
SHA-1:	    4f37e4274ac3b2ea1bedb08aa149d8fc5bb676e7
SHA-256:	0f51b4fca41b7fd509e4b8f9d543151f68efa5e97b08493e4b2a0c06f5d8d5e2
```
Source: [no-intro.org](https://datomatic.no-intro.org/index.php?page=show_record&s=49&n=0796)

### Project structure

- The `src` directory has the bass assembly code.
- The `notes` directory has all the notes used to make this hack, most being taken from [Everything's disassembly](https://github.com/everything8215/ff6).
- The `rom` direcory is for the vanilla ROM.
- The `output` folder is for the hack builds.
- The `tools/bass` directory is for the bass assembler.
- The `tools/saves` directory contain vanilla game saves, except `blackjack-relm-summon.srm` where Relm has the Summon command.

### AI usage disclosure

Claude code was used for this project. I wanted to check and test its capabilities in making a FF6 romhack while providing the good documentation and information. The usage of Claude Code is mainly in `src/battle-gfx.asm`, `src/battle-engine.asm` and `tools/saves/checksum.py`.