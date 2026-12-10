// Laeuft in PreInit auf allen Maschinen.

// Item aus dem Inventar aufbauen.
RB205_fnc_stretcher_canDeploy = {
	params ["_unit"];
	isNull objectParent _unit && {"RB205_Stretcher_Item" in items _unit}
};

RB205_fnc_stretcher_deploy = {
	params ["_unit"];
	if !([_unit] call RB205_fnc_stretcher_canDeploy) exitWith {};

	// Die Trage erscheint quer vor dem Spieler statt in ihm. So kann die Kollision weder ihn noch die Trage wegschleudern.
	private _dir = getDir _unit;
	private _posASL = (getPosASL _unit) vectorAdd [1.2 * sin _dir, 1.2 * cos _dir, 0];

	_unit playAction "TakeFlag";
	_unit removeItem "RB205_Stretcher_Item";

	private _stretcher = createVehicle ["RB205_Stretcher", ASLToATL _posASL, [], 0, "CAN_COLLIDE"];
	_stretcher setDir (_dir + 90);
	_stretcher setVelocity [0, 0, 0];
};

// Trage zusammenklappen. Das Item landet dort, wo die Trage lag.
RB205_fnc_stretcher_fold = {
	params ["_unit", "_stretcher"];
	if ((crew _stretcher isNotEqualTo []) || {!isNull attachedTo _stretcher}) exitWith {};

	private _holder = createVehicle ["GroundWeaponHolder", getPosATL _unit, [], 0, "CAN_COLLIDE"];
	_holder addItemCargoGlobal ["RB205_Stretcher_Item", 1];
	_holder setPosASL getPosASL _stretcher;
	_unit playAction "TakeFlag";
	deleteVehicle _stretcher;
};

// Trage auf dem naechsten Fahrzeug sichern. Ohne Fahrzeug in der Naehe wird die Aktion gar nicht erst angezeigt.
RB205_fnc_stretcher_nearVehicle = {
	params ["_unit"];
	private _vehicles = (nearestObjects [_unit, ["Air", "Car", "Tank", "Ship"], 10]) select {!(_x isKindOf "RB205_Stretcher") && {alive _x}};
	if (_vehicles isEqualTo []) exitWith {objNull};
	_vehicles select 0
};

RB205_fnc_stretcher_load = {
	params ["_unit", "_stretcher"];
	private _vehicle = [_unit] call RB205_fnc_stretcher_nearVehicle;
	if (isNull _vehicle) exitWith {};
	if (_unit getVariable ["ace_dragging_isCarrying", false]) then {
		[_unit, _stretcher] call ace_dragging_fnc_dropObject_carry;
	};
	[_stretcher, _vehicle] call BIS_fnc_attachToRelative;
};

RB205_fnc_stretcher_unload = {
	params ["_unit", "_stretcher"];
	if (isNull attachedTo _stretcher || {!isNull isVehicleCargo _stretcher}) exitWith {};
	detach _stretcher;
	["RB205_stretcher_place", [_stretcher, _unit], _stretcher] call CBA_fnc_targetEvent;
};

// Legt die Trage auf die naechste Flaeche darunter (Boden oder Gebaeude). Laeuft dort, wo die Trage lokal ist.
// Beim Ablegen steckt sie sonst teilweise im Boden und faellt durch das Terrain.
RB205_fnc_stretcher_placeOnSurface = {
	params ["_stretcher", ["_ignore", objNull]];
	private _pos = getPosASL _stretcher;
	private _hits = lineIntersectsSurfaces [_pos vectorAdd [0, 0, 1], _pos vectorAdd [0, 0, -4], _stretcher, _ignore, true, 1, "GEOM", "NONE"];
	if (_hits isNotEqualTo []) then {
		(_hits select 0) params ["_hitPos", "_normal"];
		_stretcher setVectorUp _normal;
		_stretcher setPosASL (_hitPos vectorAdd [0, 0, 0.02]);
	};
	_stretcher setVelocity [0, 0, 0];
};

// Pruefungen fuers Tragen.
// _checkAttached: Trage/Traeger haengen noch am vorderen Traeger
// _checkGesture:  Trage-Geste laeuft noch
// _checkFree:     Ein Traegerplatz ist frei und der Spieler traegt diese Trage nicht schon selbst
// _checkStance:   Spieler steht und hat keine Waffe in der Hand
RB205_fnc_stretcher_canCarry = {
	params ["_unit", "_stretcher", ["_checkAttached", true], ["_checkGesture", true], ["_checkFree", false], ["_checkStance", true]];
	private _front = _stretcher getVariable ["RB205_stretcher_front", objNull];
	private _rear = _stretcher getVariable ["RB205_stretcher_rear", objNull];

	if (_unit distance _stretcher > 4.5) exitWith {false};
	if (_unit getVariable ["RB205_stretcher_drop", false]) exitWith {false};
	if (!alive _unit) exitWith {false};
	if (_checkStance && {stance _unit != "STAND"}) exitWith {false};
	if (_checkStance && {currentWeapon _unit != ""}) exitWith {false};
	if (_checkAttached && {!((_unit in attachedObjects _front) || {_stretcher in attachedObjects _front})}) exitWith {false};
	if (_checkGesture && {!(gestureState _unit in ["rb205_stretcher_front", "rb205_stretcher_rear"])}) exitWith {false};
	if (_checkFree) exitWith {
		// Nicht anheben, wenn beide Plaetze belegt sind, der Spieler schon traegt
		// oder die Trage auf einem Fahrzeug liegt bzw. per ACE getragen wird.
		!(!isNull _front && {!isNull _rear})
		&& {_unit != _front}
		&& {_unit != _rear}
		&& {isNull attachedTo _stretcher || {attachedTo _stretcher == _front}}
	};
	true
};

// Spawned: Traeger hebt die Trage an und haelt sie, bis abgelegt wird.
RB205_fnc_stretcher_carry = {
	params ["_unit", "_stretcher"];
	private _front = _stretcher getVariable ["RB205_stretcher_front", objNull];

	if (currentWeapon _unit != "") then {
		_unit action ["SWITCHWEAPON", _unit, _unit, -1];
		waitUntil {sleep 1; gestureState _unit in ["<none>"] || !alive _unit};
	};
	if (stance _unit != "STAND") then {
		_unit playAction "PlayerStand";
		waitUntil {stance _unit == "STAND" || !alive _unit};
	};
	if !([_unit, _stretcher, false, false] call RB205_fnc_stretcher_canCarry) exitWith {};

	private _clickEH = (findDisplay 46) displayAddEventHandler ["MouseButtonDown", "if (_this#1 == 0) then {player setVariable ['RB205_stretcher_drop', true]}"];
	[localize "STR_ace_dragging_Drop", "", ""] call ace_interaction_fnc_showMouseHint;

	if (isNull _front) then {
		// Vorderer Traeger
		_unit playAction "rb205_stretcher_front";
		_stretcher setVariable ["RB205_stretcher_front", _unit, true];
		while {[_unit, _stretcher, false] call RB205_fnc_stretcher_canCarry} do {
			// Allein: Trage schleift hinten am Boden, langsames Gehen
			_stretcher attachTo [_unit, [0, -1, -0.5], "Pelvis"];
			["RB205_stretcher_rotate", [_stretcher, [0, 20, 0]], _stretcher] call CBA_fnc_targetEvent;
			_unit forceWalk true;
			waitUntil {!isNull (_stretcher getVariable ["RB205_stretcher_rear", objNull]) || !([_unit, _stretcher] call RB205_fnc_stretcher_canCarry)};
			_unit forceWalk false;
			if !([_unit, _stretcher] call RB205_fnc_stretcher_canCarry) exitWith {};

			// Zu zweit: Trage waagerecht auf Tragehoehe
			_stretcher attachTo [_unit, [0, -1.1, -0.15], "Pelvis"];
			["RB205_stretcher_rotate", [_stretcher, [0, 0, 0]], _stretcher] call CBA_fnc_targetEvent;
			waitUntil {isNull (_stretcher getVariable ["RB205_stretcher_rear", objNull]) || !([_unit, _stretcher] call RB205_fnc_stretcher_canCarry)};
		};
		_unit forceWalk false;
		_stretcher setVariable ["RB205_stretcher_front", objNull, true];
		detach _stretcher;
		["RB205_stretcher_place", [_stretcher, _unit], _stretcher] call CBA_fnc_targetEvent;
	} else {
		// Hinterer Traeger laeuft dem vorderen nach
		if (isNull (_stretcher getVariable ["RB205_stretcher_rear", objNull])) then {
			WMO_Enabled = false;
			_unit playAction "rb205_stretcher_rear";
			_stretcher setVariable ["RB205_stretcher_rear", _unit, true];
			_unit attachTo [_front, [0, -2.32, 0]];
			while {sleep 0.1; true} do {
				_unit playMoveNow (animationState _front);
				if (isNull (_stretcher getVariable ["RB205_stretcher_front", objNull])) exitWith {};
				if !([_unit, _stretcher] call RB205_fnc_stretcher_canCarry) exitWith {};
			};
			_stretcher setVariable ["RB205_stretcher_rear", objNull, true];
			detach _unit;
			WMO_Enabled = true;
		};
	};

	(findDisplay 46) displayRemoveEventHandler ["MouseButtonDown", _clickEH];
	[] call ace_interaction_fnc_hideMouseHint;
	_unit setVariable ["RB205_stretcher_drop", false, true];
	_unit playAction "GestureNod";
};

// Der Erste auf der Trage liegt immer auf Sitz 0 (Patient), der Zweite kniet auf Sitz 1 (Medic).
// Laeuft dort, wo die Trage lokal ist. Der Einsteiger selbst kann auf einem anderen Rechner lokal sein.
RB205_fnc_stretcher_onGetIn = {
	params ["_vehicle", "_role", "_unit"];
	if (!local _vehicle || {!isNil "RB205_stretcher_moving"}) exitWith {};
	RB205_stretcher_moving = true;
	[] spawn {sleep 1; RB205_stretcher_moving = nil};

	[_vehicle, _unit] spawn {
		params ["_vehicle", "_unit"];
		if (count crew _vehicle == 1) then {
			moveOut _unit;
			sleep 0.5;
			[_unit, [_vehicle, 0, false]] remoteExec ["moveInCargo", _unit];
			// remoteExec kommt im MP erst spaeter an, darum warten bevor der Sitz geprueft wird
			private _timeout = time + 3;
			waitUntil {sleep 0.1; vehicle _unit == _vehicle || {time > _timeout}};
		};
		if (_vehicle getCargoIndex _unit == 0) then {[_unit, "rb205_stretcher_patient"] remoteExec ["switchMove", 0]};
		if (_vehicle getCargoIndex _unit == 1) then {[_unit, "rb205_stretcher_medic"] remoteExec ["switchMove", 0]};
	};
};
