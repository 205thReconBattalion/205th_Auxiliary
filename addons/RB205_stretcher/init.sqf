// Laeuft nach CBA_settingsInitialized auf allen Maschinen.

if (hasInterface) then {
	private _class = "RB205_Stretcher";
	private _path = ["ACE_MainActions"];

	private _action = ["RB205_stretcher_lift", localize "STR_RB205_Stretcher_Lift", "\RB205_stretcher\gui\lift.paa",
		{[_player, _target] spawn RB205_fnc_stretcher_carry},
		{[_player, _target, false, false, true, false] call RB205_fnc_stretcher_canCarry}
	] call ace_interact_menu_fnc_createAction;
	[_class, 0, _path, _action, true] call ace_interact_menu_fnc_addActionToClass;

	_action = ["RB205_stretcher_fold", localize "STR_RB205_Stretcher_Fold", "\RB205_stretcher\gui\disassemble.paa",
		{[_player, _target] call RB205_fnc_stretcher_fold},
		{alive _target && {isNull objectParent _player} && {isNull attachedTo _target} && {crew _target isEqualTo []}}
	] call ace_interact_menu_fnc_createAction;
	[_class, 0, _path, _action, true] call ace_interact_menu_fnc_addActionToClass;

	_action = ["RB205_stretcher_load", localize "STR_RB205_Stretcher_Load", "\RB205_stretcher\gui\load.paa",
		{[_player, _target] call RB205_fnc_stretcher_load},
		{isNull attachedTo _target && {!isNull ([_player] call RB205_fnc_stretcher_nearVehicle)}}
	] call ace_interact_menu_fnc_createAction;
	[_class, 0, _path, _action, true] call ace_interact_menu_fnc_addActionToClass;

	_action = ["RB205_stretcher_unload", localize "STR_RB205_Stretcher_Unload", "\RB205_stretcher\gui\unload.paa",
		{[_player, _target] call RB205_fnc_stretcher_unload},
		{alive _target && {isNull objectParent _player} && {!isNull attachedTo _target} && {attachedTo _target != _player} && {isNull isVehicleCargo _target}}
	] call ace_interact_menu_fnc_createAction;
	[_class, 0, _path, _action, true] call ace_interact_menu_fnc_addActionToClass;
};

// Laufen dort, wo die Trage lokal ist (CBA_fnc_targetEvent, unabhaengig von CfgRemoteExec).
["RB205_stretcher_place", {_this call RB205_fnc_stretcher_placeOnSurface}] call CBA_fnc_addEventHandler;
["RB205_stretcher_rotate", {_this call BIS_fnc_setObjectRotation}] call CBA_fnc_addEventHandler;

// Medic-Sitz: Wer dort bewusstlos wird oder stirbt, faellt von der Trage.
["ace_unconscious", {
	params ["_unit", "_state"];
	if (_state && {local _unit} && {animationState _unit == "rb205_stretcher_medic"}) then {moveOut _unit};
}] call CBA_fnc_addEventHandler;

addMissionEventHandler ["EntityKilled", {
	params ["_unit"];
	if (local _unit && {animationState _unit == "rb205_stretcher_medic"}) then {moveOut _unit};
}];

["RB205_Stretcher", "GetIn", {_this call RB205_fnc_stretcher_onGetIn}, true, [], true] call CBA_fnc_addClassEventHandler;
