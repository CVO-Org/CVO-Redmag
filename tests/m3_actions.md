# Ammunition handling and regression tests

## Automated VR mission

On Windows with Steam running and the game closed, run
`./tests/run-vr.ps1 -SteamApps 'F:\SteamLibrary\steamapps'` from PowerShell.
Use `-Workshop` to point to another library's `workshop\content\107410`
directory if needed. The runner builds with HEMTT, stages a disposable copy
under the temporary directory and checks the report for inventory actions,
mixed refills, two-can belt linking, infantry coverage and limited Arsenal
behavior. It prints the test folder so you can inspect the report.

The runner stages `m2_retention.sqf` alongside the mission to exercise the
retention callbacks. The VR mission runs the planner checks in `m3_plans.sqf`, can transfers in
`m4_cans.sqf`, belt operations in `m5_belts.sqf`, and registry and Arsenal
checks in `m6_coverage.sqf` and `m6_arsenal.sqf`. The registry check resolves
every registered load in all three modes and verifies that its pack counts
sum to the magazine capacity. The Arsenal checks use the default Basic mode.

The coverage check surveys public primary, handgun and launcher classes
through the engine's compatible-magazine list. It counts public magazines
with an Arma 3 source addon. It excludes launchers, grenades, flares, signal
rounds and the fixed revolver cylinder. The report identifies missing classes
by name. Counts depend on the installed content and compatibility patches.
This single-player mission exercises server logic locally. The dedicated
server checks in [M4](m4_cans.md) cover simultaneous players and network timing.

Use an isolated Arma 3 single-player instance with CBA, ACE and the local build.
The mission replaces the test soldier's gear and temporarily changes timing and
mode variables. Launch with `-autotest=<absolute path to cfg>` using this config
with the absolute mission directory substituted.

```cpp
class TestMissions {
    class M3 {
        campaign = "";
        mission = "C:\path\to\CVO-Redmag\tests\m3.VR";
    };
};
```

Check the RPT for zero planner failures, `M3 DONE failures []` and no script
errors. A missing completion line is a failed run. The planner checks cover
mapped magazine loads across all modes and every STANAG partial count.
Inventory and ACE progress checks use Basic mode.

## Manual setup

Give the player a rifle, vest and backpack in Eden. Place a crate and a vehicle nearby.
Use Local Exec for supplies in a disposable preview. Restart between exact-count tests.

```sqf
player addItem "cvo_redmag_empty_stanag30";
player addMagazine ["30Rnd_556x45_Stanag",17];
player addMagazine ["30Rnd_556x45_Stanag",8];
player addMagazine ["cvo_redmag_pack_556_ball_box20",15];
player addMagazine ["cvo_redmag_pack_556_ball_box20",12];
player addMagazine ["cvo_redmag_pack_556_ball_clip10",10];
player addMagazine ["cvo_redmag_pack_556_tracer_box20",12];
```

## Checklist

1. Select **Ammunition** at the ACE self-interaction root. Verify four tabs
   and a clear selection. Expand the root to check four quick actions. Double-click
   stored items (2×LMB). Repack belongs only in the dialog.
2. Place two different partial counts of one class in the vest and a third in
   the backpack. Confirm that quick actions affect just the chosen row and that
   filling an Empty leaves partials alone. Check U/V/B indicators.
3. Select the 17 and 8 round magazines. Refill to 20 using 3 + 12 rounds.
   Unload both to 10 and recover 20. Check numeric input, slider, +/- buttons,
   compatibility, full and partial previews and insufficient supply warnings.
4. Completion reopens the previous tab with a clear selection. Interrupt with
   Escape and verify that the dialog stays closed and elapsed work is retained.
   Quick actions should not open the batch dialog.
5. In Complex mode split an 8-round clip. Separating 3 leaves 5 on the clip
   and creates a 3-round box. Combine two partial clips into boxes. Check
   tooltip counts, both versions of Split and manual numeric entry.
6. In Basic mode pick up two partial detailed packs and a full one. Expect
   separate generic boxes. In Simple mode check that clips become boxes.
   Repeat on respawn and Arsenal close. Inspect untouched shared cargo.
7. Compare the MX with its effective config. Repack compatible partials and
   check donor placement. For standard STANAGs with four final tracers in
   Complex mode, 20 + 7 becomes 23 + 4 to conserve both tracer stacks.
8. Walk and turn during holstering. Crouch and stand. Try raising, drawing,
   switching, firing, throwing, sprinting, crawling, climbing and changing
   vehicles. Test driver, gunner, commander and FFV seats, both holster
   settings and all three restoration settings.
9. Check interface colours, size and scaling. At default settings ten rounds
   take 10 s by hand, 4 s by clip, 7.5 s to unload and 17.5 s to repack.
10. Repeat placement, normalization and interruption checks on a dedicated server.

## Planner contract

The request contains operation, selected snapshot indices, load and target count.
Each snapshot row contains class, count and original container. Empty items use
-1, and consumed rows use 0. The planner returns duration and projected rows.
Only changed inputs are removed at completion or interruption.
