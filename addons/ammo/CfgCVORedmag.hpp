// IDs are config class names; the code lowercases them.
class CfgCVORedmag {
    // Simple-mode round types. Category packs have no real-world packaging: gameplay sizes.
    class Categories {
        class pistol {
            canCapacity[] = {500,900}; roundGrams = 12;
            displayName = "$STR_cvo_redmag_ammo_Type_pistol";
            packs[] = {"cvo_redmag_pack_pistol_box50"};
        };
        class intermediate {
            canCapacity[] = {420,750}; roundGrams = 14;
            displayName = "$STR_cvo_redmag_ammo_Type_intermediate";
            packs[] = {"cvo_redmag_pack_intermediate_box30"};
        };
        class rifle {
            canCapacity[] = {240,400}; roundGrams = 24;
            displayName = "$STR_cvo_redmag_ammo_Type_rifle";
            packs[] = {"cvo_redmag_pack_rifle_box20"};
        };
        class antimateriel {
            canCapacity[] = {60,100}; roundGrams = 115;
            displayName = "$STR_cvo_redmag_ammo_Type_antimateriel";
            packs[] = {"cvo_redmag_pack_antimateriel_box10"};
        };
        class shotgun {
            canCapacity[] = {125,200}; roundGrams = 45;
            displayName = "$STR_cvo_redmag_ammo_Type_shotgun";
            packs[] = {"cvo_redmag_pack_shotgun_box25"};
        };
    };

    class Calibers {
        class gauge12 {
            canCapacity[] = {125,200}; roundGrams = 45;
            displayName = "$STR_cvo_redmag_ammo_Type_gauge12";
            category = "shotgun";
            ammo[] = {"B_12Gauge_Pellets_Submunition","B_12Gauge_HD_Pellets_Submunition","B_12Gauge_Slug_NoCartridge"};
            packs[] = {"cvo_redmag_pack_gauge12_box25"};
        };
        class 408 {
            canCapacity[] = {120,200}; roundGrams = 45;
            displayName = "$STR_cvo_redmag_ammo_Type_408";
            category = "rifle";
            ammo[] = {"B_408_Ball"};
            packs[] = {"cvo_redmag_pack_408_box10"};
        };
        class 127x108 {
            canCapacity[] = {60,100}; roundGrams = 115;
            displayName = "$STR_cvo_redmag_ammo_Type_127x108";
            category = "antimateriel";
            ammo[] = {"B_127x108_Ball", "B_127x108_APDS"};
            packs[] = {"cvo_redmag_pack_127x108_box10"};
        };
        class 570x28 {
            canCapacity[] = {800,1400}; roundGrams = 6;
            displayName = "$STR_cvo_redmag_ammo_Type_570x28";
            category = "pistol";
            ammo[] = {"B_570x28_Ball"};
            packs[] = {"cvo_redmag_pack_570x28_box10"};
        };
        class 50bw {
            canCapacity[] = {150,300}; roundGrams = 32;
            displayName = "$STR_cvo_redmag_ammo_Type_50bw";
            category = "rifle";
            ammo[] = {"B_50BW_Ball_F"};
            packs[] = {"cvo_redmag_pack_50bw_box10"};
        };
        class 338 {
            canCapacity[] = {150,300}; roundGrams = 30;
            displayName = "$STR_cvo_redmag_ammo_Type_338";
            category = "rifle";
            ammo[] = {"B_338_Ball"};
            packs[] = {"cvo_redmag_pack_338_box10"};
        };
        class 127x54 {
            canCapacity[] = {120,240}; roundGrams = 35;
            displayName = "$STR_cvo_redmag_ammo_Type_127x54";
            category = "rifle";
            ammo[] = {"B_127x54_Ball"};
            packs[] = {"cvo_redmag_pack_127x54_box10"};
        };
        class 762x39 {
            canCapacity[] = {320,560}; roundGrams = 17;
            displayName = "$STR_cvo_redmag_ammo_Type_762x39";
            category = "intermediate";
            ammo[] = {"B_762x39_Ball_F", "B_762x39_Ball_Green_F"};
            packs[] = {"cvo_redmag_pack_762x39_box20"};
        };
        class 580x42 {
            canCapacity[] = {420,750}; roundGrams = 13;
            displayName = "$STR_cvo_redmag_ammo_Type_580x42";
            category = "intermediate";
            ammo[] = {"B_580x42_Ball_F"};
            packs[] = {"cvo_redmag_pack_580x42_box20"};
        };
        class 545x39 {
            canCapacity[] = {480,840}; roundGrams = 11;
            displayName = "$STR_cvo_redmag_ammo_Type_545x39";
            category = "intermediate";
            ammo[] = {"B_545x39_Ball_F", "B_545x39_Ball_Green_F"};
            packs[] = {"cvo_redmag_pack_545x39_box20"};
        };
        class 762x51 {
            canCapacity[] = {240,400}; roundGrams = 24;
            displayName = "$STR_cvo_redmag_ammo_Type_762x51";
            category = "rifle";
            ammo[] = {"B_762x51_Ball"};
            packs[] = {"cvo_redmag_pack_762x51_box20"};
        };
        class 45acp {
            canCapacity[] = {400,700}; roundGrams = 21;
            displayName = "$STR_cvo_redmag_ammo_Type_45acp";
            category = "pistol";
            ammo[] = {"B_45ACP_Ball", "B_45ACP_Ball_Green", "B_45ACP_Ball_Yellow"};
            packs[] = {"cvo_redmag_pack_45acp_box50"};
        };
        class 9x21 {
            canCapacity[] = {600,1000}; roundGrams = 12;
            displayName = "$STR_cvo_redmag_ammo_Type_9x21";
            category = "pistol";
            ammo[] = {"B_9x21_Ball", "B_9x21_Ball_Tracer_Green", "B_9x21_Ball_Tracer_Red", "B_9x21_Ball_Tracer_Yellow"};
            packs[] = {"cvo_redmag_pack_9x21_box50"};
        };
        class 338nm {
            canCapacity[] = {150,300}; roundGrams = 30;
            displayName = "$STR_cvo_redmag_ammo_Type_338nm";
            category = "rifle";
            ammo[] = {"B_338_NM_Ball"};
            packs[] = {"cvo_redmag_pack_338nm_box20"};
        };
        class 93x64 {
            canCapacity[] = {150,300}; roundGrams = 30;
            displayName = "$STR_cvo_redmag_ammo_Type_93x64";
            category = "rifle";
            ammo[] = {"B_93x64_Ball"};
            packs[] = {"cvo_redmag_pack_93x64_box20"};
        };
        class 762x54 {
            canCapacity[] = {220,400}; roundGrams = 24;
            displayName = "$STR_cvo_redmag_ammo_Type_762x54";
            category = "rifle";
            ammo[] = {"B_762x54_Ball","B_762x54_Tracer_Green"};
            packs[] = {"cvo_redmag_pack_762x54_box20"};
        };
        class 556x45 {
            canCapacity[] = {480,840}; roundGrams = 12;
            displayName = "$STR_cvo_redmag_ammo_Type_556x45";
            category = "intermediate";
            ammo[] = {"B_556x45_Ball", "B_556x45_Ball_Tracer_Red", "B_556x45_Ball_Tracer_Green", "B_556x45_Ball_Tracer_Yellow", "B_556x45_dual"};
            packs[] = {"cvo_redmag_pack_556x45_box20", "cvo_redmag_pack_556x45_clip10"};
        };
        class 65x39 {
            canCapacity[] = {360,640}; roundGrams = 16;
            displayName = "$STR_cvo_redmag_ammo_Type_65x39";
            category = "intermediate";
            ammo[] = {"B_65x39_Caseless", "B_65x39_Caseless_green", "B_65x39_Caseless_yellow"};
            packs[] = {"cvo_redmag_pack_65x39_box20"};
        };
        class 65x39_cased {
            canCapacity[] = {360,640}; roundGrams = 17;
            displayName = "$STR_cvo_redmag_ammo_Type_65x39_cased";
            category = "intermediate";
            ammo[] = {"B_65x39_Case", "B_65x39_Case_green", "B_65x39_Case_yellow"};
            packs[] = {"cvo_redmag_pack_65x39_cased_box20"};
        };
    };

    class Bodies {
        class cyrus10 {
            caliber = "93x64";
            capacity = 10;
            type = "mag";
            emptyItem = "cvo_redmag_empty_cyrus10";
        };
        class gauge12_15 {
            caliber = "gauge12";
            capacity = 15;
            type = "mag";
            emptyItem = "cvo_redmag_empty_gauge12_15";
        };
        class gauge12_6 {
            caliber = "gauge12";
            capacity = 6;
            type = "mag";
            emptyItem = "cvo_redmag_empty_gauge12_6";
        };
        class gauge12_2 {
            caliber = "gauge12";
            capacity = 2;
            type = "mag";
            emptyItem = "cvo_redmag_empty_gauge12_2";
        };
        class m320_7 {
            caliber = "408";
            capacity = 7;
            type = "mag";
            emptyItem = "cvo_redmag_empty_m320_7";
        };
        class lynx5 {
            caliber = "127x108";
            capacity = 5;
            type = "mag";
            emptyItem = "cvo_redmag_empty_lynx5";
        };
        class p90_50 {
            caliber = "570x28";
            capacity = 50;
            type = "mag";
            emptyItem = "cvo_redmag_empty_p90_50";
        };
        class bw10 {
            caliber = "50bw";
            capacity = 10;
            type = "mag";
            emptyItem = "cvo_redmag_empty_bw10";
        };
        class mar10 {
            caliber = "338";
            capacity = 10;
            type = "mag";
            emptyItem = "cvo_redmag_empty_mar10";
        };
        class viper10 {
            caliber = "127x54";
            capacity = 10;
            type = "mag";
            emptyItem = "cvo_redmag_empty_viper10";
        };
        class akm75_ak12 {
            caliber = "762x39";
            capacity = 75;
            type = "mag";
            emptyItem = "cvo_redmag_empty_akm75_ak12";
        };
        class akm75_lush {
            caliber = "762x39";
            capacity = 75;
            type = "mag";
            emptyItem = "cvo_redmag_empty_akm75_lush";
        };
        class akm75_arid {
            caliber = "762x39";
            capacity = 75;
            type = "mag";
            emptyItem = "cvo_redmag_empty_akm75_arid";
        };
        class akm75 {
            caliber = "762x39";
            capacity = 75;
            type = "mag";
            emptyItem = "cvo_redmag_empty_akm75";
        };
        class akm30_lush {
            caliber = "762x39";
            capacity = 30;
            type = "mag";
            emptyItem = "cvo_redmag_empty_akm30_lush";
        };
        class akm30_arid {
            caliber = "762x39";
            capacity = 30;
            type = "mag";
            emptyItem = "cvo_redmag_empty_akm30_arid";
        };
        class akm30 {
            caliber = "762x39";
            capacity = 30;
            type = "mag";
            emptyItem = "cvo_redmag_empty_akm30";
        };
        class akm30_ak12 {
            caliber = "762x39";
            capacity = 30;
            type = "mag";
            emptyItem = "cvo_redmag_empty_akm30_ak12";
        };
        class car30 {
            caliber = "580x42";
            capacity = 30;
            type = "mag";
            emptyItem = "cvo_redmag_empty_car30";
        };
        class ak7430 {
            caliber = "545x39";
            capacity = 30;
            type = "mag";
            emptyItem = "cvo_redmag_empty_ak7430";
        };
        class car100_hex {
            caliber = "580x42";
            capacity = 100;
            type = "mag";
            emptyItem = "cvo_redmag_empty_car100_hex";
        };
        class car100_ghex {
            caliber = "580x42";
            capacity = 100;
            type = "mag";
            emptyItem = "cvo_redmag_empty_car100_ghex";
        };
        class car100 {
            caliber = "580x42";
            capacity = 100;
            type = "mag";
            emptyItem = "cvo_redmag_empty_car100";
        };
        class rahim10 {
            caliber = "762x54";
            capacity = 10;
            type = "mag";
            emptyItem = "cvo_redmag_empty_rahim10";
        };
        class nato10 {
            caliber = "762x51";
            capacity = 10;
            type = "mag";
            emptyItem = "cvo_redmag_empty_nato10";
        };
        class nato20 {
            caliber = "762x51";
            capacity = 20;
            type = "mag";
            emptyItem = "cvo_redmag_empty_nato20";
        };
        class mk14_10 {
            caliber = "762x51";
            capacity = 10;
            type = "mag";
            emptyItem = "cvo_redmag_empty_mk14_10";
        };
        class acp25 {
            caliber = "45acp";
            capacity = 25;
            type = "mag";
            emptyItem = "cvo_redmag_empty_acp25";
        };
        class acp8 {
            caliber = "45acp";
            capacity = 8;
            type = "mag";
            emptyItem = "cvo_redmag_empty_acp8";
        };
        class acp15 {
            caliber = "45acp";
            capacity = 15;
            type = "mag";
            emptyItem = "cvo_redmag_empty_acp15";
        };
        class pdw30 {
            caliber = "9x21";
            capacity = 30;
            type = "mag";
            emptyItem = "cvo_redmag_empty_pdw30";
        };
        class smg30 {
            caliber = "9x21";
            capacity = 30;
            type = "mag";
            emptyItem = "cvo_redmag_empty_smg30";
        };
        class pistol17 {
            caliber = "9x21";
            capacity = 17;
            type = "mag";
            emptyItem = "cvo_redmag_empty_pistol17";
        };
        class pistol10 {
            caliber = "9x21";
            capacity = 10;
            type = "mag";
            emptyItem = "cvo_redmag_empty_pistol10";
        };
        class spmg130 {
            caliber = "338nm";
            capacity = 130;
            type = "belt";
        };
        class navid150 {
            caliber = "93x64";
            capacity = 150;
            type = "belt";
        };
        class zafir150 {
            caliber = "762x54";
            capacity = 150;
            type = "box";
            emptyItem = "cvo_redmag_empty_zafir150";
        };
        // 5.56×45
        class stanag30 {
            caliber = "556x45";
            capacity = 30;
            type = "mag";
            emptyItem = "cvo_redmag_empty_stanag30";
            stripperCompatible = 1;
        };
        class stanag30_sand: stanag30 {
            emptyItem = "cvo_redmag_empty_stanag30_sand";
        };
        class stanag_drum150 {          // SPAR-16S drum (STANAG_556x45_Large)
            caliber = "556x45";
            capacity = 150;
            type = "mag";
            emptyItem = "cvo_redmag_empty_stanag_drum150";
        };
        class stanag_drum150_sand: stanag_drum150 {
            emptyItem = "cvo_redmag_empty_stanag_drum150_sand";
        };
        class stanag_drum150_green: stanag_drum150 {
            emptyItem = "cvo_redmag_empty_stanag_drum150_green";
        };
        class m249box200 {              // LIM-85
            caliber = "556x45";
            capacity = 200;
            type = "box";
            emptyItem = "cvo_redmag_empty_m249box200";
        };
        class sdar20 {                  // SDAR dual-purpose magazine
            caliber = "556x45";
            capacity = 20;
            type = "mag";
            emptyItem = "cvo_redmag_empty_sdar20";
        };

        // 6.5×39 caseless
        class mx30 {
            caliber = "65x39";
            capacity = 30;
            type = "mag";
            emptyItem = "cvo_redmag_empty_mx30";
        };
        class mx30_khaki: mx30 {
            emptyItem = "cvo_redmag_empty_mx30_khaki";
        };
        class mx30_black: mx30 {
            emptyItem = "cvo_redmag_empty_mx30_black";
        };
        class mx100 {                   // MX SW: a large magazine, not a belt box
            caliber = "65x39";
            capacity = 100;
            type = "mag";
            emptyItem = "cvo_redmag_empty_mx100";
        };
        class mx100_khaki: mx100 {
            emptyItem = "cvo_redmag_empty_mx100_khaki";
        };
        class mx100_black: mx100 {
            emptyItem = "cvo_redmag_empty_mx100_black";
        };
        class katiba30 {                // Katiba, Type 115 / ARX
            caliber = "65x39";
            capacity = 30;
            type = "mag";
            emptyItem = "cvo_redmag_empty_katiba30";
        };
        class msbs30 {                  // Promet
            caliber = "65x39";
            capacity = 30;
            type = "mag";
            emptyItem = "cvo_redmag_empty_msbs30";
        };
        class mk200box200 {             // Mk200
            caliber = "65x39";
            capacity = 200;
            type = "box";
            emptyItem = "cvo_redmag_empty_mk200box200";
        };

        // 6.5×39 cased
        class cmr20 {                   // CMR-76
            caliber = "65x39_cased";
            capacity = 20;
            type = "mag";
            emptyItem = "cvo_redmag_empty_cmr20";
        };
    };

    // Complex-mode round types. ammo is the CfgAmmo given to this cartridge's packs.
    class Cartridges {
        class gauge12_slug {
            caliber = "gauge12";
            ammo = "B_12Gauge_Slug_NoCartridge";
            displayName = "$STR_cvo_redmag_ammo_Type_gauge12_slug";
            packs[] = {"cvo_redmag_pack_gauge12_slug_box25"};
        };
        class gauge12_pellets {
            caliber = "gauge12";
            ammo = "B_12Gauge_Pellets_Submunition";
            displayName = "$STR_cvo_redmag_ammo_Type_gauge12_pellets";
            packs[] = {"cvo_redmag_pack_gauge12_pellets_box25"};
        };
        class 408_ball {
            caliber = "408";
            ammo = "B_408_Ball";
            displayName = "$STR_cvo_redmag_ammo_Type_408_ball";
            packs[] = {"cvo_redmag_pack_408_ball_box10"};
        };
        class 127x108_apds {
            caliber = "127x108";
            ammo = "B_127x108_APDS";
            displayName = "$STR_cvo_redmag_ammo_Type_127x108_apds";
            packs[] = {"cvo_redmag_pack_127x108_apds_box10"};
        };
        class 127x108_ball {
            caliber = "127x108";
            ammo = "B_127x108_Ball";
            displayName = "$STR_cvo_redmag_ammo_Type_127x108_ball";
            packs[] = {"cvo_redmag_pack_127x108_ball_box10"};
        };
        class 570x28_ball {
            caliber = "570x28";
            ammo = "B_570x28_Ball";
            displayName = "$STR_cvo_redmag_ammo_Type_570x28_ball";
            packs[] = {"cvo_redmag_pack_570x28_ball_box10"};
        };
        class 50bw_ball {
            caliber = "50bw";
            ammo = "B_50BW_Ball_F";
            displayName = "$STR_cvo_redmag_ammo_Type_50bw_ball";
            packs[] = {"cvo_redmag_pack_50bw_ball_box10"};
        };
        class 338_ball {
            caliber = "338";
            ammo = "B_338_Ball";
            displayName = "$STR_cvo_redmag_ammo_Type_338_ball";
            packs[] = {"cvo_redmag_pack_338_ball_box10"};
        };
        class 127x54_ball {
            caliber = "127x54";
            ammo = "B_127x54_Ball";
            displayName = "$STR_cvo_redmag_ammo_Type_127x54_ball";
            packs[] = {"cvo_redmag_pack_127x54_ball_box10"};
        };
        class 762x39_tracer {
            caliber = "762x39";
            ammo = "B_762x39_Ball_Green_F";
            displayName = "$STR_cvo_redmag_ammo_Type_762x39_tracer";
            packs[] = {"cvo_redmag_pack_762x39_tracer_box20"};
        };
        class 762x39_ball {
            caliber = "762x39";
            ammo = "B_762x39_Ball_Green_F";
            displayName = "$STR_cvo_redmag_ammo_Type_762x39_ball";
            packs[] = {"cvo_redmag_pack_762x39_ball_box20"};
        };
        class 580x42_tracer {
            caliber = "580x42";
            ammo = "B_580x42_Ball_F";
            displayName = "$STR_cvo_redmag_ammo_Type_580x42_tracer";
            packs[] = {"cvo_redmag_pack_580x42_tracer_box20"};
        };
        class 580x42_ball {
            caliber = "580x42";
            ammo = "B_580x42_Ball_F";
            displayName = "$STR_cvo_redmag_ammo_Type_580x42_ball";
            packs[] = {"cvo_redmag_pack_580x42_ball_box20"};
        };
        class 545x39_tracer {
            caliber = "545x39";
            ammo = "B_545x39_Ball_F";
            displayName = "$STR_cvo_redmag_ammo_Type_545x39_tracer";
            packs[] = {"cvo_redmag_pack_545x39_tracer_box20"};
        };
        class 545x39_ball {
            caliber = "545x39";
            ammo = "B_545x39_Ball_F";
            displayName = "$STR_cvo_redmag_ammo_Type_545x39_ball";
            packs[] = {"cvo_redmag_pack_545x39_ball_box20"};
        };
        class 762_ball {
            caliber = "762x51";
            ammo = "B_762x51_Ball";
            displayName = "$STR_cvo_redmag_ammo_Type_762_ball";
            packs[] = {"cvo_redmag_pack_762_ball_box20"};
        };
        class 45acp_tracer {
            caliber = "45acp";
            ammo = "B_45ACP_Ball";
            displayName = "$STR_cvo_redmag_ammo_Type_45acp_tracer";
            packs[] = {"cvo_redmag_pack_45acp_tracer_box50"};
        };
        class 45acp_ball {
            caliber = "45acp";
            ammo = "B_45ACP_Ball";
            displayName = "$STR_cvo_redmag_ammo_Type_45acp_ball";
            packs[] = {"cvo_redmag_pack_45acp_ball_box50"};
        };
        class 9x21_tracer {
            caliber = "9x21";
            ammo = "B_9x21_Ball";
            displayName = "$STR_cvo_redmag_ammo_Type_9x21_tracer";
            packs[] = {"cvo_redmag_pack_9x21_tracer_box50"};
        };
        class 9x21_ball {
            caliber = "9x21";
            ammo = "B_9x21_Ball";
            displayName = "$STR_cvo_redmag_ammo_Type_9x21_ball";
            packs[] = {"cvo_redmag_pack_9x21_ball_box50"};
        };
        class 338nm_tracer {
            caliber = "338nm";
            ammo = "B_338_NM_Ball";
            displayName = "$STR_cvo_redmag_ammo_Type_338nm_tracer";
            packs[] = {"cvo_redmag_pack_338nm_tracer_box20"};
        };
        class 338nm_ball {
            caliber = "338nm";
            ammo = "B_338_NM_Ball";
            displayName = "$STR_cvo_redmag_ammo_Type_338nm_ball";
            packs[] = {"cvo_redmag_pack_338nm_ball_box20"};
        };
        class 93x64_tracer {
            caliber = "93x64";
            ammo = "B_93x64_Ball";
            displayName = "$STR_cvo_redmag_ammo_Type_93x64_tracer";
            packs[] = {"cvo_redmag_pack_93x64_tracer_box20"};
        };
        class 93x64_ball {
            caliber = "93x64";
            ammo = "B_93x64_Ball";
            displayName = "$STR_cvo_redmag_ammo_Type_93x64_ball";
            packs[] = {"cvo_redmag_pack_93x64_ball_box20"};
        };
        class 762r_ball {
            caliber = "762x54";
            ammo = "B_762x54_Ball";
            displayName = "$STR_cvo_redmag_ammo_Type_762r_ball";
            packs[] = {"cvo_redmag_pack_762r_ball_box20"};
        };
        class 762r_tracer {
            caliber = "762x54";
            ammo = "B_762x54_Tracer_Green";
            displayName = "$STR_cvo_redmag_ammo_Type_762r_tracer";
            packs[] = {"cvo_redmag_pack_762r_tracer_box20"};
        };
        // 5.56×45. Real-world packaging: 20-round boxes; 10-round stripper clips
        // (7 clips per bandolier, 840 rounds per M2A1 can).
        class 556_ball {
            caliber = "556x45";
            ammo = "B_556x45_Ball";
            displayName = "$STR_cvo_redmag_ammo_Type_556_ball";
            packs[] = {"cvo_redmag_pack_556_ball_box20", "cvo_redmag_pack_556_ball_clip10"};
        };
        class 556_tracer {
            caliber = "556x45";
            ammo = "B_556x45_Ball_Tracer_Red";
            displayName = "$STR_cvo_redmag_ammo_Type_556_tracer";
            packs[] = {"cvo_redmag_pack_556_tracer_box20"};
        };
        class 556_dual {                // fictional, underwater; packed like 5.56 ball
            caliber = "556x45";
            ammo = "B_556x45_dual";
            displayName = "$STR_cvo_redmag_ammo_Type_556_dual";
            packs[] = {"cvo_redmag_pack_556_dual_box20"};
        };

        // 6.5×39 caseless: fictional. Closest real analogue 6.5 Grendel, 20-round boxes.
        class 65_ball {
            caliber = "65x39";
            ammo = "B_65x39_Caseless";
            displayName = "$STR_cvo_redmag_ammo_Type_65_ball";
            packs[] = {"cvo_redmag_pack_65_ball_box20"};
        };
        class 65_tracer {
            caliber = "65x39";
            ammo = "B_65x39_Caseless";
            displayName = "$STR_cvo_redmag_ammo_Type_65_tracer";
            packs[] = {"cvo_redmag_pack_65_tracer_box20"};
        };

        // 6.5×39 cased (6.5 Grendel analogue): 20-round boxes.
        class 65c_ball {
            caliber = "65x39_cased";
            ammo = "B_65x39_Case_green";
            displayName = "$STR_cvo_redmag_ammo_Type_65c_ball";
            packs[] = {"cvo_redmag_pack_65c_ball_box20"};
        };
    };
};
