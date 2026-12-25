#include "script_component.hpp"

class CfgPatches {
    class ADDON {
        name = ADDON_NAME;
        author = "24th Chorni Voron";
        authors[] = {"Skippie [CVO]"};
        url = "https://github.com/SkippieDippie/CVO-Redmag";

        requiredVersion = REQUIRED_VERSION;
        // Vanilla load-order addons, so magazine patches apply after vanilla config.
        requiredAddons[] = {"cvo_redmag_main", "cba_jr", "A3_Data_F_Decade_Loadorder", "A3_Data_F_Mod_Loadorder"};

        units[] = {
            "cvo_redmag_soviet_tin_762x54",
            "cvo_redmag_soviet_tin_open_762x54",
            "cvo_redmag_round_packet_762x54",
            "cvo_redmag_soviet_crate_762x54",
            "cvo_redmag_soviet_tin_545x39",
            "cvo_redmag_soviet_tin_open_545x39",
            "cvo_redmag_round_packet_545x39",
            "cvo_redmag_soviet_crate_545x39",
            "cvo_redmag_soviet_tin_762x39",
            "cvo_redmag_soviet_tin_open_762x39",
            "cvo_redmag_round_packet_762x39",
            "cvo_redmag_soviet_crate_762x39",
            "cvo_redmag_soviet_tin_9x18",
            "cvo_redmag_soviet_tin_open_9x18",
            "cvo_redmag_round_packet_9x18",
            "cvo_redmag_soviet_crate_9x18",
            "cvo_redmag_soviet_tin_9x19",
            "cvo_redmag_soviet_tin_open_9x19",
            "cvo_redmag_round_packet_9x19",
            "cvo_redmag_soviet_crate_9x19",
            "cvo_redmag_soviet_tin_9x39",
            "cvo_redmag_soviet_tin_open_9x39",
            "cvo_redmag_round_packet_9x39",
            "cvo_redmag_soviet_crate_9x39",
            "cvo_redmag_soviet_tin_9x39_sp6",
            "cvo_redmag_soviet_tin_open_9x39_sp6",
            "cvo_redmag_round_packet_9x39_sp6",
            "cvo_redmag_soviet_crate_9x39_sp6",
            "cvo_redmag_soviet_tin_127x108",
            "cvo_redmag_soviet_tin_open_127x108",
            "cvo_redmag_round_packet_127x108",
            "cvo_redmag_soviet_crate_127x108",
            "cvo_redmag_nato_can_556x45",
            "cvo_redmag_nato_pack_556x45",
            "cvo_redmag_nato_crate_556x45",
            "cvo_redmag_nato_can_556x45_link",
            "cvo_redmag_nato_pack_556x45_link",
            "cvo_redmag_nato_crate_556x45_link",
            "cvo_redmag_nato_can_762x51_link",
            "cvo_redmag_nato_pack_762x51_link",
            "cvo_redmag_nato_crate_762x51_link",
            "cvo_redmag_nato_can_762x51_lr",
            "cvo_redmag_nato_pack_762x51_lr",
            "cvo_redmag_nato_crate_762x51_lr",
            "cvo_redmag_nato_can_127x99",
            "cvo_redmag_nato_pack_127x99",
            "cvo_redmag_nato_crate_127x99",
            "cvo_redmag_nato_can_9x19",
            "cvo_redmag_nato_pack_9x19",
            "cvo_redmag_nato_crate_9x19",
            "cvo_redmag_nato_can_12ga",
            "cvo_redmag_nato_pack_12ga",
            "cvo_redmag_nato_crate_12ga",
            "cvo_redmag_nato_can_65x39",
            "cvo_redmag_nato_pack_65x39",
            "cvo_redmag_nato_crate_65x39"
        };
        weapons[] = {
            "cvo_redmag_empty_stanag30",
            "cvo_redmag_empty_stanag30_sand",
            "cvo_redmag_empty_stanag_drum150",
            "cvo_redmag_empty_stanag_drum150_sand",
            "cvo_redmag_empty_stanag_drum150_green",
            "cvo_redmag_empty_m249box200",
            "cvo_redmag_empty_sdar20",
            "cvo_redmag_empty_mx30",
            "cvo_redmag_empty_mx30_khaki",
            "cvo_redmag_empty_mx30_black",
            "cvo_redmag_empty_mx100",
            "cvo_redmag_empty_mx100_khaki",
            "cvo_redmag_empty_mx100_black",
            "cvo_redmag_empty_katiba30",
            "cvo_redmag_empty_msbs30",
            "cvo_redmag_empty_mk200box200",
            "cvo_redmag_empty_cmr20"
        };

        VERSION_CONFIG;
    };
};

#include "CfgCVORedmag.hpp"
#include "CfgMagazines.hpp"
#include "CfgVehicles.hpp"
#include "CfgWeapons.hpp"
