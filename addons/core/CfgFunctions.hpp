// Every function is cvo_redmag_core_fnc_<name>, which matches FUNC(<name>) in this addon.
// One category per feature; the engine loads functions\<category>\fn_<name>.sqf.
class CfgFunctions {
    class ADDON {
        class cans {
            file = QPATHTOF(functions\cans);
            class canChildren {};
            class canReach {};
            class canReply {};
            class canServer {};
            class canSources {};
            class canSpec {};
            class canState {};
            class canStock {};
            class changeRounds {};
            class createCan {};
            class editCan {};
            class edenRounds {};
            class finishCan {};
            class initCans {};
            class notifyCan {};
            class withdrawalCapacity {};
            class placement {};
            class publishCan {};
            class renderCan {};
            class requestCan {};
            class setContents {};
            class settleCan {};
            class transfer {};
            class transferPlan {};
            class watchCan {};
        };
        class init {
            file = QPATHTOF(functions\init);
            class preInit { preInit = 1; };     // Mission lookups and validation
            class postInit { postInit = 1; };
        };
        class empties {
            file = QPATHTOF(functions\empties);
            class isEligibleUnit {};
            class onUnitChanged {};
            class inventoryContainers {};
            class onInventoryOpened {};
            class findUnloadedMagazine {};
            class onReloaded {};
            class onMagazineUnloaded {};
            class handleEmpty {};
            class retainEmpty {};
            class addItemOrDrop {};
        };
        class packs {
            file = QPATHTOF(functions\packs);
            class scheduleNormalize {};
            class normalize {};
            class packInfo {};
            class packRound {};
            class putRounds {};
            class addRounds {};
            class planSplitPack {};
            class planCombinePacks {};
        };
        class refill {
            file = QPATHTOF(functions\refill);
            class snapshot {};
            class applyPlan {};
            class slotRound {};
            class planRefill {};
            class planUnload {};
        };
        class actions {
            file = QPATHTOF(functions\actions);
            class planRepack {};
            class plan {};
            class planLink {};
            class planBelt {};
            class progressCondition {};
            class canWork {};
            class startAction {};
            class finishAction {};
        };
        class interaction {
            file = QPATHTOF(functions\interaction);
            class loadLabel {};
            class selectedRow {};
            class contextChoices {};
            class openDialog {};
            class renderDialog {};
            class dialogInput {};
            class selectionGroup {};
            class choices {};
            class menuChildren {};
            class linkChoices {};
            class chooseAction {};
            class initMenus {};
            class initArsenal {};
        };
        class data {
            file = QPATHTOF(functions\data);
            class buildLookups {};
            class compatibleLoads {};
            class getAmmoMode {};
            class getBodyInfo {};
            class loadCost {};
            class loadKey {};
            class magazineFor {};
            class resolveRoundType {};
            class splitLoad {};
        };
    };
};
