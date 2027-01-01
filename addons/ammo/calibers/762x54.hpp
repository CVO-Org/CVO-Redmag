class 20Rnd_762x51_Mag: CA_Magazine {
    CVO_SINGLE("nato20","762_ball");
};
class 10Rnd_Mk14_762x51_Mag: 20Rnd_762x51_Mag {
    CVO_SINGLE("mk14_10","762_ball");
};
class 10Rnd_762x51_Mag: 20Rnd_762x51_Mag {
    CVO_SINGLE("nato10","762_ball");
};
class 10Rnd_762x54_Mag: 10Rnd_762x51_Mag {
    CVO_SINGLE("rahim10","762r_ball");
};
#define PIC_762 "\a3\Weapons_F\MagazineProxies\data\UI\icon_20Rnd_762x51_Mag_ca.paa"
CVO_PACK(cvo_redmag_pack_762_ball_box20,"$STR_cvo_redmag_ammo_pack_762_ball_box20","B_762x51_Ball",20,11,"box",cvo_redmag_cartridge,"762_ball",PIC_762);
CVO_PACK(cvo_redmag_pack_762x51_box20,"$STR_cvo_redmag_ammo_pack_762x51_box20","B_762x51_Ball",20,11,"box",cvo_redmag_caliber,"762x51",PIC_762);

class 150Rnd_762x51_Box;
class 150Rnd_762x54_Box: 150Rnd_762x51_Box {
    CVO_MIX("zafir150","762r_ball","762r_tracer");
};
class 150Rnd_762x54_Box_Tracer: 150Rnd_762x54_Box {
    CVO_MIX("zafir150","762r_ball","762r_tracer");
};
class cvo_redmag_belt_zafir: 150Rnd_762x54_Box {
    scope = 2;
    scopeArsenal = 2;
    displayName = "$STR_cvo_redmag_ammo_belt_zafir";
    descriptionShort = "$STR_cvo_redmag_ammo_Desc_Zafir";
    cvo_redmag_body = "";
    ACE_asItem = 1;
    cvo_redmag_isBelt = 1;
    mass = 80;
};
class cvo_redmag_belt_zafir_tracer: 150Rnd_762x54_Box_Tracer {
    scope = 2;
    scopeArsenal = 2;
    displayName = "$STR_cvo_redmag_ammo_belt_zafir_tracer";
    descriptionShort = "$STR_cvo_redmag_ammo_Desc_ZafirTracer";
    cvo_redmag_body = "";
    ACE_asItem = 1;
    cvo_redmag_isBelt = 1;
    mass = 80;
};
#define PIC_762R "\A3\Weapons_F_Beta\Data\UI\m_150Rnd_762x51_CA.paa"
CVO_PACK(cvo_redmag_pack_762r_ball_box20,"$STR_cvo_redmag_ammo_pack_762r_ball_box20","B_762x54_Ball",20,11,"box",cvo_redmag_cartridge,"762r_ball",PIC_762R);
CVO_PACK(cvo_redmag_pack_762r_tracer_box20,"$STR_cvo_redmag_ammo_pack_762r_tracer_box20","B_762x54_Tracer_Green",20,11,"box",cvo_redmag_cartridge,"762r_tracer",PIC_762R);
CVO_PACK(cvo_redmag_pack_762x54_box20,"$STR_cvo_redmag_ammo_pack_762x54_box20","B_762x54_Ball",20,11,"box",cvo_redmag_caliber,"762x54",PIC_762R);
