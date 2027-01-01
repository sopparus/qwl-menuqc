# The menu and the original

Both clients wrote down all they drew (texts, pictures, places, colours) and the lists were compared, page by page, in
1920x1080, 1600x900 and 1280x720 and with the interface at 0.5, 1 and 1.25. The sound was recorded from both and compared the same way.
That was the original of 23 December. What niQQe added up to 1 January was put in from the code, not measured. We know of no differences but these.

## On purpose
- **A match found while you play on another server** doesn't open the menu. A frame, a band and the seconds are drawn over the game, and
  the keys stay in it. ESC opens MATCH FOUND, ENTER is READY. With more than two minutes to answer (tournaments) the menu opens as before.
- ESC on PLAY during a match goes straight back to the game.
- BACK from a profile or a match that was opened in a clan or a tournament lands in that one.
- In small windows dialogs are widened so their buttons fit.
- SIGN OUT is on the settings page.
- The shop's tiles only move under the pointer. Comments may be 500 characters.
- HERO under CUSTOMIZATION is hidden, as in the original. `qwl_hero 1` shows it.
- Voice is ezQuake's own: no volume per teammate, and no sound as someone joins or leaves.

## What a menu in a stock ezQuake can't do
- Update itself. The server can only say that it's too old, and where the new one is.
- Import and rename config files. Keys bound through an alias aren't shown.
- Move the "who's talking" box in the HUD editor. It can be moved in the menu.
- Show a tournament's 3D trophy from the site's library: a menu can't fetch a model. It hangs as its medal, with its own name and light.
- Open Discord's app: `openurl` only takes web addresses, so the button opens the same channel at discord.com.
- Draw the orb as the original does, see [ORB.md](ORB.md).
- Play layered sounds with a strict ruleset (smackdown, thunderdome, qcon, smackdrive, conservative) at the original's loudness.
- Draw the map behind the menu, until [ezQuake #1411](https://github.com/QW-Group/ezquake-source/pull/1411) is in. Till then it's a still.

## Without `match.qc` from the match server
The menu notices by itself that the map is over, hides KTX's own board and shows its own. What's missing then: the last bit of the camera's
flight, and the slow mouse at the end. The result comes about a second later. The countdown and who's ready need
[niQQe/ktx #32](https://github.com/niQQe/ktx/pull/32); without it KTX's own text is shown.
