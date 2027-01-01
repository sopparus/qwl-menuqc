# Working here

## Ask first
- Opening, closing or commenting on a PR, in any repo. Show its title, text and target.
- Pushing to someone else's repo, or to a branch with an open PR.
- Deploying anything. A PR merged to `dev` in the QWLeague repo goes out on the dev site by itself.
- Sharing the packed menu (`qwl.pk3`): its art and sounds are the QWLeague client's.

One change a commit, and say why.

## Never commit
Anything from `run/` (databases, sign-ins, logs, demos, built server modules), keys, passwords or players' data.
`.gitignore` only lets in what's listed in it. Don't go round it with `git add -f`.

## Several at once
The scripts have `~/qwl-menuqc` in them, and share one database, one API (port 8001) and one build. So whatever builds or starts a
client takes the lock, or you'll spoil each other's results:

    flock ~/qwl-menuqc/run/rig.lock <command>

That's `tools/build.sh`, `tools/pack.sh`, `tools/all.sh`, `tools/play.sh` and all of `review/rig/`. `tools/winplay.sh` needs no lock: it
has ports and a database of its own. Reading and reviewing is best done in a clone of your own.

- Two clients signed in as the same test player (Blaze) disturb each other. It has given false errors.
- Never build while a test runs: the clients reload the menu midway.
- The rig runs its clients in Xvfb. Don't start Quake on anyone's desktop.
- Stop only what you started.
- Look at `uptime` before you believe an error about time, and run that test again on its own.

## Quality
- "Like the original" is settled by measuring, not by eye: `review/rig/dumps.py` and `dumpdiff.py`.
- Judge on the official ezQuake, or the same with the rig's prints (`review/rig/dbg-master.patch`).
- Say what you've run, and what you've only read.
