# M4 validation plan

## Local dedicated-server regression

Build with HEMTT, close Arma 3 and run
`./tests/run-net.ps1 -SteamApps 'F:\SteamLibrary\steamapps'` in PowerShell.
The runner uses the existing build, local CBA and ACE, and a password-protected
loopback server. It starts a headless client and a regular player client.
Select the rifleman and press OK in the VR lobby within two minutes.

The mission checks a 20-round withdrawal in both the server ledger and the
player inventory, returns the pack and starts a refill reservation. The runner
terminates its own player process while the hold is active. The server must
release all 20 reserved rounds before the 60-second reservation expires.
The runner stops its processes and removes the temporary mission. Reports
remain in the printed temporary directory.

The headless client does not issue transfers. Arma reports an unverified
sender for headless remote calls in this setup. Use two regular clients for
the simultaneous-player checks below.

## Manual and VR checks

The m3.VR regression mission includes m4_cans.sqf when the can classes are present.
It checks both ACE action trees, opens the tab through the registered interaction,
transfers 100 rounds both ways and refills from two different cans.
Check the editor UI and ACE targeting manually as well.

Use the current local build with CBA and ACE. The [VR runner](m3_actions.md)
also exercises belt handling and the full and limited Arsenal.

1. In Eden place both cans. Check defaults and custom capacities, the five-tab
   object dialog and four-tab self dialog. Set 640 ball in an M2A1 and verify
   10.18 kg. Withdraw 100 and expect 540 in the can and five boxes.
2. Take a final partial box. Return mixed partials before full boxes. Ensure
   quick returns exclude clips and offer a choice when the can is empty.
   Verify exact clip deposits and empty-can reassignment with an override.
3. Fill all containers. Check both overflow choices, placement priorities,
   all notification levels and infinite supply. Confirm no stock loss on refusal.
4. Complex mode with two cans and an empty STANAG. Expect 26 ball and 4 tracer.
   Try a short secondary supply with and without inventory fallback. Check
   single-source selection, nearest can, partial progress and timings.
5. Leave either range, drag, carry, load, destroy and use Zeus Ctrl+E during work.
   Check elapsed rounds, new stock, closed dialog and released holds. Repeat with ZEN.
6. Change modes on restart. Verify inactive generic stock, category limits,
   preserved overfill and the server API restore path.
7. Dedicated server with two players. Simultaneously request the last box and
   then overlapping mixed refills. Compare all inventory and can totals.
   Disconnect mid-refill and verify expiry, release on disconnect and JIP counts.
8. Repeat M3 inventory-only regression. Inspect client and server RPT files.
