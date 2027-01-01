class CfgMagazines {
    class CA_Magazine;

    #include "calibers\556x45.hpp"
    #include "calibers\65x39.hpp"
    #include "calibers\762x54.hpp"
    #include "calibers\mmg.hpp"
    #include "calibers\pistol.hpp"
    #include "calibers\intermediate.hpp"
    #include "calibers\specialist.hpp"
    #include "calibers\shotgun.hpp"

    // Category packs (Simple mode): gameplay sizes, no real-world packaging.
    CVO_PACK(cvo_redmag_pack_pistol_box50,"$STR_cvo_redmag_ammo_pack_pistol_box50","B_9x21_Ball",50,13,"box",cvo_redmag_category,"pistol",PIC_556);
    CVO_PACK(cvo_redmag_pack_intermediate_box30,"$STR_cvo_redmag_ammo_pack_intermediate_box30","B_556x45_Ball",30,9,"box",cvo_redmag_category,"intermediate",PIC_556);
    CVO_PACK(cvo_redmag_pack_rifle_box20,"$STR_cvo_redmag_ammo_pack_rifle_box20","B_762x51_Ball",20,11,"box",cvo_redmag_category,"rifle",PIC_556);
    CVO_PACK(cvo_redmag_pack_antimateriel_box10,"$STR_cvo_redmag_ammo_pack_antimateriel_box10","B_127x99_Ball",10,25,"box",cvo_redmag_category,"antimateriel",PIC_556);
    CVO_PACK(cvo_redmag_pack_shotgun_box25,"$STR_cvo_redmag_ammo_pack_shotgun_box25","B_9x21_Ball",25,25,"box",cvo_redmag_category,"shotgun",PIC_556);
};
