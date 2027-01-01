class Cfg3DEN {
    class Attributes {
        class Combo;
        class cvo_redmag_roundPicker: Combo {
            attributeLoad = "[_this controlsGroupCtrl 100,_value] call cvo_redmag_core_fnc_edenRounds";
            attributeSave = "private _list = _this controlsGroupCtrl 100; _list lbData (lbCurSel _list)";
        };
    };
};
class CfgEditorSubcategories {
    class cvo_redmag_supplies {displayName = "CVO Redmag";};
};
class CfgVehicles {
    class Box_NATO_Ammo_F;
    class cvo_redmag_can_base: Box_NATO_Ammo_F {
        scope = 1;
        scopeCurator = 0;
        editorSubcategory = "cvo_redmag_supplies";
        cvo_redmag_isCan = 1;
        cvo_redmag_size = 0;
        cvo_redmag_tare = 1.7;
        maximumLoad = 0;
        transportMaxWeapons = 0;
        transportMaxMagazines = 0;
        transportMaxBackpacks = 0;
        transportAmmo = 0;
        class TransportWeapons {};
        class TransportMagazines {};
        class TransportItems {};
        class TransportBackpacks {};
        ace_cargo_size = 1;
        ace_cargo_canLoad = 1;
        ace_dragging_canDrag = 1;
        ace_dragging_canCarry = 1;
        ace_dragging_ignoreWeight = 0;
        ace_dragging_ignoreWeightCarry = 0;
        class Attributes {
            class Round {
                property = "cvo_redmag_round";
                displayName = "$STR_cvo_redmag_core_CanType";
                control = "cvo_redmag_roundPicker";
                typeName = "STRING";
                defaultValue = "'556_ball'";
                expression = "_this setVariable ['cvo_redmag_round',_value,true]";
            };
            class Rounds {
                property = "cvo_redmag_start";
                displayName = "$STR_cvo_redmag_core_CanStart";
                control = "EditShort";
                typeName = "NUMBER";
                defaultValue = "-1";
                expression = "_this setVariable ['cvo_redmag_start',_value,true]";
            };
            class Capacity: Rounds {
                property = "cvo_redmag_limit";
                displayName = "$STR_cvo_redmag_core_CanCapacity";
                defaultValue = "0";
                expression = "_this setVariable ['cvo_redmag_limit',_value,true]";
            };
            class Infinite {
                property = "cvo_redmag_infinite";
                displayName = "$STR_cvo_redmag_core_Infinite";
                control = "Checkbox";
                typeName = "BOOL";
                defaultValue = "false";
                expression = "_this setVariable ['cvo_redmag_infinite',_value,true]";
            };
        };
    };
    class cvo_redmag_can_m19a1: cvo_redmag_can_base {
        scope = 2;
        scopeCurator = 2;
        displayName = "$STR_cvo_redmag_core_M19";
        model = "\A3\weapons_F\Ammoboxes\AmmoBox_F";
    };
    class cvo_redmag_can_m2a1: cvo_redmag_can_base {
        scope = 2;
        scopeCurator = 2;
        displayName = "$STR_cvo_redmag_core_M2";
        cvo_redmag_size = 1;
        cvo_redmag_tare = 2.5;
    };
#include "CfgVehicles_soviet.hpp"
#include "CfgVehicles_nato.hpp"
};
