CVO_PACK(cvo_redmag_pack_gauge12_pellets_box25,"$STR_cvo_redmag_ammo_pack_gauge12_pellets_box25","B_12Gauge_Pellets_Submunition",25,25,"box",cvo_redmag_cartridge,"gauge12_pellets","\a3\Weapons_F_Enoch\MagazineProxies\data\UI\icon_2rnd_12gauge_CA.paa");
class 2Rnd_12Gauge_Pellets: CA_Magazine { CVO_SINGLE("gauge12_2","gauge12_pellets"); };
CVO_PACK(cvo_redmag_pack_gauge12_slug_box25,"$STR_cvo_redmag_ammo_pack_gauge12_slug_box25","B_12Gauge_Slug_NoCartridge",25,25,"box",cvo_redmag_cartridge,"gauge12_slug","\a3\Weapons_F_Enoch\MagazineProxies\data\UI\icon_2rnd_12gauge_slugs_CA.paa");
class 2Rnd_12Gauge_Slug: 2Rnd_12Gauge_Pellets { CVO_SINGLE("gauge12_2","gauge12_slug"); };
class 6Rnd_12Gauge_Pellets: 2Rnd_12Gauge_Pellets { CVO_SINGLE("gauge12_6","gauge12_pellets"); };
class 6Rnd_12Gauge_Slug: 2Rnd_12Gauge_Pellets { CVO_SINGLE("gauge12_6","gauge12_slug"); };
class 15Rnd_12Gauge_Pellets: 6Rnd_12Gauge_Pellets { CVO_SINGLE("gauge12_15","gauge12_pellets"); };
class 15Rnd_12Gauge_Slug: 15Rnd_12Gauge_Pellets { CVO_SINGLE("gauge12_15","gauge12_slug"); };
CVO_PACK(cvo_redmag_pack_gauge12_box25,"$STR_cvo_redmag_ammo_pack_gauge12_box25","B_12Gauge_Pellets_Submunition",25,25,"box",cvo_redmag_caliber,"gauge12","\a3\Weapons_F_Enoch\MagazineProxies\data\UI\icon_2rnd_12gauge_CA.paa");
