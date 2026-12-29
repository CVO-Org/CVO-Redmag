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

        units[] = {"cvo_redmag_can_m19a1","cvo_redmag_can_m2a1"};
        weapons[] = {
            "cvo_redmag_empty_cyrus10",
            "cvo_redmag_empty_gauge12_15",
            "cvo_redmag_empty_gauge12_2",
            "cvo_redmag_empty_gauge12_6",
            "cvo_redmag_empty_viper10",
            "cvo_redmag_empty_mar10",
            "cvo_redmag_empty_bw10",
            "cvo_redmag_empty_p90_50",
            "cvo_redmag_empty_lynx5",
            "cvo_redmag_empty_m320_7",
            "cvo_redmag_empty_car100",
            "cvo_redmag_empty_car100_ghex",
            "cvo_redmag_empty_car100_hex",
            "cvo_redmag_empty_ak7430",
            "cvo_redmag_empty_car30",
            "cvo_redmag_empty_akm30_ak12",
            "cvo_redmag_empty_akm30",
            "cvo_redmag_empty_akm30_arid",
            "cvo_redmag_empty_akm30_lush",
            "cvo_redmag_empty_akm75",
            "cvo_redmag_empty_akm75_arid",
            "cvo_redmag_empty_akm75_lush",
            "cvo_redmag_empty_akm75_ak12",
            "cvo_redmag_empty_mk14_10",
            "cvo_redmag_empty_nato10",
            "cvo_redmag_empty_nato20",
            "cvo_redmag_empty_rahim10",
            "cvo_redmag_empty_pistol10",
            "cvo_redmag_empty_pistol17",
            "cvo_redmag_empty_smg30",
            "cvo_redmag_empty_pdw30",
            "cvo_redmag_empty_acp15",
            "cvo_redmag_empty_acp8",
            "cvo_redmag_empty_acp25",
            "cvo_redmag_empty_zafir150",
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
#include "CfgCans.hpp"
#include "CfgMagazines.hpp"
#include "CfgWeapons.hpp"
