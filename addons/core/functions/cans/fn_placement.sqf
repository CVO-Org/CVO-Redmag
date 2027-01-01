#include "..\..\script_component.hpp"
params ["_u"];
private _out = [];
{private _c = [backpackContainer _u,vestContainer _u,uniformContainer _u] select ("BVU" find _x);
if (!isNull _c) then {_out pushBack _c}} forEach (([GVAR(placement),"UVB"] select (GVAR(placement) == "")) splitString "");
_out
