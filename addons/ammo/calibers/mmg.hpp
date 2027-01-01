// These weapons use the magazine itself as the belt segment.
class 150Rnd_93x64_Mag: CA_Magazine {
    CVO_MIX("navid150","93x64_ball","93x64_tracer");
};
class 130Rnd_338_Mag: CA_Magazine {
    CVO_MIX("spmg130","338nm_ball","338nm_tracer");
};
// Inherited classes have their own capacities and must not use the parent belt.
class 10Rnd_93x64_DMR_05_Mag: 150Rnd_93x64_Mag {
    CVO_SINGLE("cyrus10","93x64_ball");
};
class 200Rnd_338_Mag: 130Rnd_338_Mag {
    cvo_redmag_body = "";
};

#define PIC_93 "\A3\Weapons_F_Mark\Data\UI\M_93x64_CA.paa"
#define PIC_338 "\A3\Weapons_F_Mark\Data\UI\M_338_NM_CA.paa"
CVO_PACK(cvo_redmag_pack_93x64_ball_box20,"$STR_cvo_redmag_ammo_pack_93x64_ball_box20","B_93x64_Ball",20,14,"box",cvo_redmag_cartridge,"93x64_ball",PIC_93);
CVO_PACK(cvo_redmag_pack_93x64_tracer_box20,"$STR_cvo_redmag_ammo_pack_93x64_tracer_box20","B_93x64_Ball",20,14,"box",cvo_redmag_cartridge,"93x64_tracer",PIC_93);
CVO_PACK(cvo_redmag_pack_93x64_box20,"$STR_cvo_redmag_ammo_pack_93x64_box20","B_93x64_Ball",20,14,"box",cvo_redmag_caliber,"93x64",PIC_93);
CVO_PACK(cvo_redmag_pack_338nm_ball_box20,"$STR_cvo_redmag_ammo_pack_338nm_ball_box20","B_338_NM_Ball",20,14,"box",cvo_redmag_cartridge,"338nm_ball",PIC_338);
CVO_PACK(cvo_redmag_pack_338nm_tracer_box20,"$STR_cvo_redmag_ammo_pack_338nm_tracer_box20","B_338_NM_Ball",20,14,"box",cvo_redmag_cartridge,"338nm_tracer",PIC_338);
CVO_PACK(cvo_redmag_pack_338nm_box20,"$STR_cvo_redmag_ammo_pack_338nm_box20","B_338_NM_Ball",20,14,"box",cvo_redmag_caliber,"338nm",PIC_338);
