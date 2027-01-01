#include "..\..\script_component.hpp"
params ["_pattern"];
_pattern params ["_cart","_tracer","_every","_last"];
private _name = (GVAR(cartridges) get _cart) select 2;
if (_tracer != "") then {
    if (_every >= 2) then {_name = _name + " + " + format [localize "STR_cvo_redmag_core_TracerInterval",_every]};
    if (_last > 0) then {_name = _name + " + " + format [localize "STR_cvo_redmag_core_TracerEnd",_last]};
};
_name
