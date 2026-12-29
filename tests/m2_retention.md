# M2 retention checks

The [VR runner](m3_actions.md) stages and runs the callback checks automatically.
For a standalone check, load CBA, ACE and the build in a disposable Eden preview. Copy `m2_retention.sqf`
into the mission folder. Stand away from other inventory objects, leave space for
one Empty and enable retention. Run `[] execVM "m2_retention.sqf"` locally in the
debug console. Check chat and RPT for the result. Wait five seconds between runs
because the simulated magazine IDs are reused. The script creates and deletes a
test crate and exercises the callbacks directly. It cannot verify engine event timing.

## Live event matrix

Run in SP and on a dedicated server with a second observer. Repeat in each ammo
mode. Start with a mapped STANAG and confirm a sand variant retains its own finish.
For each successful retention expect one local `cvo_redmag_emptyRetained` event.

| Action | Expected result |
|---|---|
| Fire dry and reload normally, with ACE quick reload, then scripted reload | One matching Empty per displaced magazine |
| Reload a partial, reload a UGL, drop a weapon or unload by script with inventory closed | No extra item |
| Drag a dry magazine into uniform, vest or backpack | One Empty on the player |
| Drag a fresh magazine onto the dry weapon | One Empty even if both events fire |
| Drag onto bare ground, an existing holder, a remote crate or vehicle | One Empty at the destination, no additional zero-round magazine |
| Repeat with a pre-existing zero-round magazine and a partial, then close inventory immediately | Original counts preserved, one new Empty per unload |
| Drag into an external vest or backpack in a crate where supported | Check which cargo changed and confirm the Empty is there |
| Fill inventory and reload on foot and seated | Drop mode uses ground or vehicle cargo. Delete mode creates nothing |
| Disable retention, then enable it and toggle hints | Vanilla while disabled. Only the client requesting hints sees them |
| Respawn, switch teams, join in progress, enter and leave Zeus remote control | Only the player's own unit retains Empties, once per reload. AI retains none |
| Two players unload into one crate | Compare total bodies and remaining zero-round magazines on both clients. Record simultaneous same-class races separately |
