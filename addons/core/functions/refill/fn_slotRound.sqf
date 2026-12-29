#include "..\..\script_component.hpp"
// Cartridge at one-based position from the bottom, equivalent to split(n) - split(n-1).
params ["_load", "_n"];
_load params ["_ball", "_tracer", "_every", "_last"];
if (_tracer != "" && {_n <= _last || {_every >= 2 && {(_n - _last) mod _every == 0}}}) exitWith {_tracer};
_ball
