# crimbo26-farm

A KoLmafia script for Crimbo 2026's Endless Hell Labyrinth. It brings each Hell gem up to a daily share of
an end-of-event goal (11,111 of each by 5 Jan 2027 by default), then does the day's one-offs, then spends
your remaining turns fighting monsters whose names start with your bold letters (the first three letters of
your character name), in the rooms with the best gem chance.

It buys nothing. A Demonic Store items, chicken vapor and gems from the mall are yours to buy by hand.

## Install

In KoLmafia's gCLI:

    git checkout deomcg85/crimbo26-farm

Update later with `git update`.

## The labyrinth copy

The script needs a copy of the labyrinth's accessible mode, and the install brings one:
`data/crimbo26_accessible_shared.txt`, which `git update` refreshes whenever a newer copy is uploaded here.
The labyrinth is the same for every player, and the script asks the game which places are used up before it
starts, so the shared copy works for anyone.

For fresher data, make your own: in the game, open the Endless Hell Labyrinth, switch to accessible mode
(top right), select all, copy, and save it as `crimbo26_accessible.txt` in KoLmafia's `data` folder. The
script uses whichever copy lists more fight areas, since the labyrinth only grows.

Shared copy: 17 Dec 2026, 61,146 fight areas.

## Run

    call crimbo26_farm.ash survey   reads everything, prints the plan, spends nothing
    call crimbo26_farm.ash go       does the plan, asking before each phase

Phases: 0 reads new grimoires (asking first) and opens lockboxes; 1 gems (Giant Vein, tubs, resistance,
the furthest piles you can handle, then veins); 2 the Helletype entry, Lilith's pudding, tub buffs and
missing location drops; 3 bold fights with whatever turns are left.

Settings (`set c26f_... = ...` in the gCLI) are listed at the top of the script.

## Changes

- Version 13, 17 Dec 2026: comes with a shared copy of the labyrinth and uses it when it lists more rooms
  than your own copy, so you don't have to paste one.
- Version 12, 17 Dec 2026: Hell's Bell Choir demons no longer count as fights in the wrong room (three in a
  row used to stop the script); the survey reminds you to set the Choir's bells for attentive demons, which
  drop a Hell gem every time in the labyrinth.
- Version 11, 17 Dec 2026: buys nothing; bold fights go to the rooms with the best estimated gem chance
  (far rooms drop gems more often); up to 30 fights per missing location drop.
- Versions 2 to 10, 16 Dec 2026: see the top of the script.
