if (!hasInterface) exitWith {};

if (!isNil "RB205_MarkerShortcut_pfh") then {
    removeMissionEventHandler ["EachFrame", RB205_MarkerShortcut_pfh];
};
if (!isNil "RB205_MarkerShortcut_pfhDialog") then {
    removeMissionEventHandler ["EachFrame", RB205_MarkerShortcut_pfhDialog];
};

{
    private _display = findDisplay _x;
    if (!isNull _display) then {
        {
            ctrlDelete (_display displayCtrl _x);
        } forEach [72800, 72801, 72802, 72803, 72804, 72805, 72806, 72807, 72808, 72809, 72810, 72811, 72812, 72813, 72814, 72815, 72816, 72817, 72818, 72819, 72820, 72821, 72822, 72823, 72824, 72825, 72826, 72827, 72828, 72830, 72831, 72832, 72833, 72834, 72835, 72836, 72837];
        for "_idc" from 72850 to 72929 do {
            ctrlDelete (_display displayCtrl _idc);
        };
        _display setVariable ["RB205_MarkerShortcut_uiopen", false];
        _display setVariable ["RB205_MarkerShortcut_swallowEsc", -1];
        _display setVariable ["RB205_MarkerShortcut_shifted", false];
        _display setVariable ["RB205_MarkerShortcut_searchOpen", false];
        _display setVariable ["RB205_MarkerShortcut_searchHideAt", -1];
        _display setVariable ["RB205_MarkerShortcut_searchSig", ""];
    };
} forEach [12, 37, 52, 53];

call compile preprocessFileLineNumbers "\RB205_MarkerShortcut\defaults.sqf";

RB205_MarkerShortcut_default = RB205_MarkerShortcut_default apply {
    private _rule = _x;
    private _namesOn = false;
    if (count _rule >= 6 && { (_rule select 5) isEqualType false }) then {
        _namesOn = _rule select 5;
    };
    private _hideUsed = false;
    if (count _rule >= 7 && { (_rule select 6) isEqualType false }) then {
        _hideUsed = _rule select 6;
    };
    private _names = if (_namesOn) then { +RB205_MarkerShortcut_defaultNames } else { [] };
    [
        _rule param [0, ""],
        _rule param [1, "mil_dot"],
        _rule param [2, "ColorEAST"],
        _rule param [3, 0.5],
        _rule param [4, "recon"],
        _names,
        _namesOn,
        _hideUsed
    ]
};

RB205_MarkerShortcut_file = {
    params ["_path"];
    toLower ((_path splitString "\/") param [count (_path splitString "\/") - 1, ""])
};

RB205_MarkerShortcut_absPos = {
    params ["_ctrl"];
    private _pos = ctrlPosition _ctrl;
    private _group = ctrlParentControlsGroup _ctrl;
    while {!isNull _group} do {
        private _g = ctrlPosition _group;
        _pos = [
            (_pos select 0) + (_g select 0),
            (_pos select 1) + (_g select 1),
            _pos select 2,
            _pos select 3
        ];
        _group = ctrlParentControlsGroup _group;
    };
    _pos
};

RB205_MarkerShortcut_channelName = {
    params ["_id"];
    if (_id < 0) exitWith { "-" };
    [
        localize "str_channel_global",
        localize "str_channel_side",
        localize "str_channel_command",
        localize "str_channel_group",
        localize "str_channel_vehicle"
    ] param [_id, (radioChannelInfo (_id - 5)) param [1, str _id]]
};

RB205_MarkerShortcut_channelLabel = {
    params ["_id"];
    private _name = [_id] call RB205_MarkerShortcut_channelName;
    if ((toLower _name) find " channel" == (count _name - 8)) then {
        _name select [0, count _name - 8]
    } else {
        _name
    }
};

RB205_MarkerShortcut_channelBlocked = {
    params ["_name"];
    private _low = toLower _name;
    private _compact = _low splitString " " joinString "";
    if (_compact isEqualTo "") exitWith { true };
    if (_compact in ["admin", "spectator"]) exitWith { true };
    private _onlyMarks = true;
    {
        if !(_x in ["-", "_", ".", " "]) exitWith { _onlyMarks = false };
    } forEach (_low splitString "");
    if (_onlyMarks) exitWith { true };
    if ((str parseNumber _compact) == _compact) exitWith { true };
    if (_compact find "custom" == 0) exitWith {
        private _rest = _compact select [6, count _compact];
        _rest != "" && { (str parseNumber _rest) == _rest }
    };
    false
};

RB205_MarkerShortcut_usableChannels = {
    private _current = currentChannel;
    private _ids = [];
    {
        if (setCurrentChannel _x) then {
            private _label = [_x] call RB205_MarkerShortcut_channelLabel;
            if !([_label] call RB205_MarkerShortcut_channelBlocked) then {
                _ids pushBack _x;
            };
        };
    } forEach [0, 1, 2, 3, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15];

    private _flags = channelEnabled 4;
    private _vehicleAllowed = if (_flags isEqualType []) then {
        (_flags param [0, false]) || { _flags param [2, false] }
    } else {
        _flags isEqualTo true
    };
    if (_vehicleAllowed || { setCurrentChannel 4 }) then {
        private _label = [4] call RB205_MarkerShortcut_channelLabel;
        if !([_label] call RB205_MarkerShortcut_channelBlocked) then {
            _ids pushBack 4;
        };
    };

    setCurrentChannel _current;
    _ids sort true;
    [_ids] call RB205_MarkerShortcut_rememberChannels;
    _ids
};

RB205_MarkerShortcut_rememberChannels = {
    params ["_ids"];
    private _map = createHashMap;
    {
        private _label = [_x] call RB205_MarkerShortcut_channelLabel;
        _map set [toLower _label, _x];
        _map set [toLower (_label splitString " " joinString ""), _x];
    } forEach _ids;
    missionNamespace setVariable ["RB205_MarkerShortcut_channelNameCache", _map];
};

RB205_MarkerShortcut_channelMap = {
    if (isNil { missionNamespace getVariable "RB205_MarkerShortcut_channelNameCache" }) then {
        [] call RB205_MarkerShortcut_usableChannels;
    };
    missionNamespace getVariable ["RB205_MarkerShortcut_channelNameCache", createHashMap]
};

RB205_MarkerShortcut_channelAliases = {
    params ["_name"];
    switch (toLower (_name splitString " " joinString "")) do {
        case "recon": { ["recon"] };
        case "side";
        case "seite": { ["side", "seite"] };
        case "global": { ["global"] };
        case "group";
        case "gruppe": { ["group", "gruppe"] };
        default { [toLower (_name splitString " " joinString "")] };
    }
};

RB205_MarkerShortcut_findChannel = {
    params ["_name", "_map"];
    private _found = -1;
    {
        private _alias = _x;
        {
            if (_x == _alias) exitWith { _found = _y; };
        } forEach _map;
        if (_found >= 0) exitWith {};
    } forEach ([_name] call RB205_MarkerShortcut_channelAliases);
    _found
};

RB205_MarkerShortcut_resolveChannel = {
    params ["_channel"];
    if (_channel isEqualTo -1) exitWith { -1 };
    private _map = [] call RB205_MarkerShortcut_channelMap;
    private _ids = values _map;
    private _found = -1;

    if (_channel isEqualType 0 && { _channel in _ids }) then {
        _found = _channel;
    };
    if (_found < 0 && { _channel isEqualType "" }) then {
        _found = [_channel, _map] call RB205_MarkerShortcut_findChannel;
    };
    if (_found < 0) then {
        {
            private _id = [_x, _map] call RB205_MarkerShortcut_findChannel;
            if (_id >= 0) exitWith { _found = _id; };
        } forEach ["recon", "side", "global", "group"];
    };
    _found
};

RB205_MarkerShortcut_markerOk = {
    params ["_class"];
    if (_class isEqualTo "") exitWith { false };
    private _cfg = configFile >> "CfgMarkers" >> _class;
    isClass _cfg && { getText (_cfg >> "icon") != "" }
};

RB205_MarkerShortcut_dotClass = {
    if (["mil_dot"] call RB205_MarkerShortcut_markerOk) exitWith { "mil_dot" };
    private _found = "";
    private _cfg = configFile >> "CfgMarkers";
    for "_i" from 0 to (count _cfg - 1) do {
        private _marker = _cfg select _i;
        private _name = getText (_marker >> "name");
        if (_name find "$" == 0) then { _name = localize _name; };
        if ((toLower _name) in ["dot", "punkt"]) exitWith { _found = configName _marker; };
    };
    _found
};

RB205_MarkerShortcut_resolveMarker = {
    params ["_class"];
    if ([_class] call RB205_MarkerShortcut_markerOk) exitWith { _class };
    [] call RB205_MarkerShortcut_dotClass
};

RB205_MarkerShortcut_colorOk = {
    params ["_class"];
    if (_class isEqualTo "") exitWith { true };
    private _cfg = configFile >> "CfgMarkerColors" >> _class;
    isClass _cfg && { getNumber (_cfg >> "scope") >= 2 }
};

RB205_MarkerShortcut_resolveColor = {
    params ["_class"];
    if ([_class] call RB205_MarkerShortcut_colorOk) exitWith { _class };
    if (["ColorBlack"] call RB205_MarkerShortcut_colorOk) exitWith { "ColorBlack" };
    ""
};

RB205_MarkerShortcut_colorNames = {
    params ["_class"];
    if (_class isEqualTo "") exitWith { [] };
    private _colorName = getText (configFile >> "CfgMarkerColors" >> _class >> "name");
    if (_colorName find "$" == 0) then { _colorName = localize _colorName; };
    private _names = [toLower _colorName, toLower _class];
    if (_class == "ColorRed") then { _names append ["red", "rot"]; };
    if (_class == "ColorEAST") then { _names append ["opfor", "east"]; };
    if (_class == "ColorBlack") then { _names append ["black", "schwarz"]; };
    _names
};

RB205_MarkerShortcut_builtinNames = {
    params ["_rule"];
    private _class = _rule param [1, ""];
    private _words = [_rule param [0, ""]] call RB205_MarkerShortcut_splitWords;
    if (_class == "RB205_M_landingZone" || { "lz" in _words }) exitWith {
        +RB205_MarkerShortcut_defaultNames
    };
    []
};

RB205_MarkerShortcut_copyRule = {
    params ["_rule"];
    private _copy = +_rule;
    if ((_copy param [5]) isEqualType []) then {
        _copy set [5, +(_copy select 5)];
    };
    _copy
};

RB205_MarkerShortcut_ownWords = {
    params ["_rule"];
    private _own = [];
    {
        if !(_x in RB205_MarkerShortcut_defaultKeys) then { _own pushBack _x; };
    } forEach ([_rule param [0, ""]] call RB205_MarkerShortcut_splitWords);
    _own
};

RB205_MarkerShortcut_isDefaultRule = {
    params ["_rule"];
    private _words = [_rule param [0, ""]] call RB205_MarkerShortcut_splitWords;
    if (_words isEqualTo []) exitWith { false };
    private _default = true;
    {
        if !(_x in RB205_MarkerShortcut_defaultKeys) exitWith { _default = false; };
    } forEach _words;
    _default
};

RB205_MarkerShortcut_load = {
    RB205_MarkerShortcut_defaultKeys = [];
    {
        {
            RB205_MarkerShortcut_defaultKeys pushBackUnique _x;
        } forEach ([_x param [0, ""]] call RB205_MarkerShortcut_splitWords);
    } forEach RB205_MarkerShortcut_default;

    private _saved = profileNamespace getVariable ["shadow_markerBinds", []];
    if !(_saved isEqualType []) then { _saved = []; };
    private _users = [];
    {
        private _rule = +_x;
        if (count _rule < 6) then {
            _rule pushBack ([_rule] call RB205_MarkerShortcut_builtinNames);
        };
        if (count _rule < 7) then {
            private _names = _rule param [5, []];
            _rule pushBack (_names isEqualType [] && { count _names > 0 });
        };
        if ((_rule param [5]) isEqualType []) then {
            _rule set [5, +(_rule select 5)];
        };
        if (count _rule < 8) then { _rule pushBack false; };
        if !((_rule select 7) isEqualType false) then { _rule set [7, false]; };
        private _own = [_rule] call RB205_MarkerShortcut_ownWords;
        if (count _own > 0) then {
            _rule set [0, _own joinString ", "];
            _users pushBack _rule;
        };
    } forEach _saved;

    RB205_MarkerShortcut_rules = (RB205_MarkerShortcut_default apply {
        [_x] call RB205_MarkerShortcut_copyRule
    }) + _users;
    if !(_saved isEqualTo _users) then {
        profileNamespace setVariable ["shadow_markerBinds", _users];
        saveProfileNamespace;
    };
};

RB205_MarkerShortcut_save = {
    private _users = [];
    {
        private _own = [_x] call RB205_MarkerShortcut_ownWords;
        if (count _own > 0) then {
            private _rule = [_x] call RB205_MarkerShortcut_copyRule;
            _rule set [0, _own joinString ", "];
            _users pushBack _rule;
        };
    } forEach RB205_MarkerShortcut_rules;
    profileNamespace setVariable ["shadow_markerBinds", _users];
    saveProfileNamespace;
};

RB205_MarkerShortcut_splitWords = {
    params ["_text"];
    private _words = [];
    {
        private _word = toLower _x;
        while { _word find " " == 0 } do { _word = _word select [1]; };
        while { count _word > 0 && { _word select [count _word - 1, 1] == " " } } do {
            _word = _word select [0, count _word - 1];
        };
        if (_word != "" && { !(_word in _words) }) then {
            _words pushBack _word;
        };
    } forEach (_text splitString ",");
    _words
};

RB205_MarkerShortcut_splitNames = {
    params ["_text"];
    private _names = [];
    private _seen = [];
    {
        private _name = _x;
        while { _name find " " == 0 } do { _name = _name select [1]; };
        while { count _name > 0 && { _name select [count _name - 1, 1] == " " } } do {
            _name = _name select [0, count _name - 1];
        };
        private _key = toLower _name;
        if (_key != "" && { !(_key in _seen) }) then {
            _seen pushBack _key;
            _names pushBack _name;
        };
    } forEach (_text splitString ",");
    _names
};

RB205_MarkerShortcut_keyword = {
    params ["_text"];
    private _word = toLower ((_text splitString " ") param [0, ""]);
    if (_word isEqualTo "") exitWith { [] };

    private _best = [];
    private _bestLen = 0;
    {
        private _rule = _x;
        {
            private _key = _x;
            private _len = count _key;
            if (_len > _bestLen && { _word find _key == 0 }) then {
                private _next = if (count _word > _len) then { _word select [_len, 1] } else { "" };
                if (_next isEqualTo "" || { !(_next in ["a","b","c","d","e","f","g","h","i","j","k","l","m","n","o","p","q","r","s","t","u","v","w","x","y","z","0","1","2","3","4","5","6","7","8","9"]) }) then {
                    _best = _rule;
                    _bestLen = _len;
                };
            };
        } forEach ([_rule select 0] call RB205_MarkerShortcut_splitWords);
    } forEach RB205_MarkerShortcut_rules;
    _best
};

RB205_MarkerShortcut_selectFile = {
    params ["_combo", "_file"];
    if (_file isEqualTo "" || { isNull _combo }) exitWith { false };
    private _idx = -1;
    for "_i" from 0 to ((lbSize _combo) - 1) do {
        if (([_combo lbPicture _i] call RB205_MarkerShortcut_file) == _file) exitWith { _idx = _i; };
    };
    if (_idx != -1 && { lbCurSel _combo != _idx }) then {
        _combo lbSetCurSel _idx;
    };
    _idx != -1
};

RB205_MarkerShortcut_selectText = {
    params ["_combo", "_names"];
    if (_names isEqualTo [] || { isNull _combo }) exitWith { false };
    private _idx = -1;
    for "_i" from 0 to ((lbSize _combo) - 1) do {
        if ((toLower (_combo lbText _i)) in _names) exitWith { _idx = _i; };
    };
    if (_idx != -1 && { lbCurSel _combo != _idx }) then {
        _combo lbSetCurSel _idx;
    };
    _idx != -1
};

RB205_MarkerShortcut_bindDialog = {
    params ["_display"];
    if (_display getVariable ["RB205_MarkerShortcut_bound", false]) exitWith {};

    private _edit = controlNull;
    private _shape = controlNull;
    private _color = controlNull;
    private _scale = controlNull;
    private _channel = controlNull;
    {
        if (ctrlType _x == 2 && { isNull _edit }) then { _edit = _x; };
        if (ctrlType _x in [3, 43] && { isNull _scale }) then {
            (sliderRange _x) params ["_min", "_max"];
            if (_min >= 0 && { _max <= 2.01 } && { _max > 1 }) then { _scale = _x; };
        };
        if (ctrlType _x in [4, 5]) then {
            private _hasLZ = false;
            private _hasColor = false;
            private _hasChannel = false;
            for "_i" from 0 to ((lbSize _x) - 1) do {
                private _row = toLower (_x lbText _i);
                private _data = _x lbData _i;
                if (_row == "landing zone") then { _hasLZ = true; };
                if (_row in ["red", "rot", "black", "schwarz"]) then { _hasColor = true; };
                if (_data in ["0", "1", "2", "3", "4"]) then { _hasChannel = true; };
            };
            if (_hasLZ) then { _shape = _x; };
            if (_hasColor && { !_hasLZ }) then { _color = _x; };
            if (_hasChannel) then { _channel = _x; };
        };
    } forEach allControls _display;

    if (isNull _edit || { isNull _shape } || { isNull _color } || { isNull _scale }) exitWith {};
    _display setVariable ["RB205_MarkerShortcut_bound", true];
    _display setVariable ["RB205_MarkerShortcut_edit", _edit];
    _display setVariable ["RB205_MarkerShortcut_shape", _shape];
    _display setVariable ["RB205_MarkerShortcut_color", _color];
    _display setVariable ["RB205_MarkerShortcut_scale", _scale];
    _display setVariable ["RB205_MarkerShortcut_channel", _channel];
};

RB205_MarkerShortcut_applyDialog = {
    params ["_display"];
    [_display] call RB205_MarkerShortcut_bindDialog;
    if !(_display getVariable ["RB205_MarkerShortcut_bound", false]) exitWith {};

    private _editing = missionNamespace getVariable ["ace_markers_editingMarker", ""];
    if (_editing isEqualType "" && { _editing != "" }) exitWith {};

    private _edit = _display getVariable "RB205_MarkerShortcut_edit";
    private _text = ctrlText _edit;
    if (_text == _display getVariable ["RB205_MarkerShortcut_last", ""]) exitWith {};
    _display setVariable ["RB205_MarkerShortcut_last", _text];

    private _rule = [_text] call RB205_MarkerShortcut_keyword;
    if (_rule isEqualTo []) exitWith {};
    private _key = _rule param [0, ""];
    private _class = [_rule param [1, ""]] call RB205_MarkerShortcut_resolveMarker;
    private _colorClass = [_rule param [2, ""]] call RB205_MarkerShortcut_resolveColor;
    private _scale = _rule param [3, 1];
    private _channel = [_rule param [4, -1]] call RB205_MarkerShortcut_resolveChannel;
    if !(_scale isEqualType 0) then { _scale = 1; };

    private _shape = _display getVariable "RB205_MarkerShortcut_shape";
    private _file = [getText (configFile >> "CfgMarkers" >> _class >> "icon")] call RB205_MarkerShortcut_file;
    if !([_shape, _file] call RB205_MarkerShortcut_selectFile) then {
        private _dot = [] call RB205_MarkerShortcut_dotClass;
        private _dotFile = [getText (configFile >> "CfgMarkers" >> _dot >> "icon")] call RB205_MarkerShortcut_file;
        if !([_shape, _dotFile] call RB205_MarkerShortcut_selectFile) then {
            private _idx = -1;
            for "_i" from 0 to ((lbSize _shape) - 1) do {
                private _text = toLower (_shape lbText _i);
                if (_text == "dot" || { _text == "punkt" }) exitWith { _idx = _i; };
            };
            if (_idx >= 0) then { _shape lbSetCurSel _idx; };
        };
    };

    if (_colorClass != "") then {
        private _colorCombo = _display getVariable "RB205_MarkerShortcut_color";
        if !([_colorCombo, [_colorClass] call RB205_MarkerShortcut_colorNames] call RB205_MarkerShortcut_selectText) then {
            [_colorCombo, ["black", "schwarz", "colorblack"]] call RB205_MarkerShortcut_selectText;
        };
    };

    private _slider = _display getVariable ["RB205_MarkerShortcut_scale", controlNull];
    if (!isNull _slider && { _scale >= 0.5 }) then {
        _slider sliderSetPosition _scale;
        if (!isNil "ace_markers_fnc_onSliderPosChangedScale") then {
            [_slider, _scale] call ace_markers_fnc_onSliderPosChangedScale;
        };
    };

    private _channelCtrl = _display getVariable ["RB205_MarkerShortcut_channel", controlNull];
    if (!isNull _channelCtrl && { _channel >= 0 }) then {
        private _idx = -1;
        for "_i" from 0 to ((lbSize _channelCtrl) - 1) do {
            private _data = _channelCtrl lbData _i;
            private _id = if (_data != "") then { parseNumber _data } else { _channelCtrl lbValue _i };
            if (_id == _channel) exitWith { _idx = _i; };
        };
        if (_idx == -1) then {
            private _wanted = toLower ([_channel] call RB205_MarkerShortcut_channelName);
            for "_i" from 0 to ((lbSize _channelCtrl) - 1) do {
                if ((toLower (_channelCtrl lbText _i)) == _wanted) exitWith { _idx = _i; };
            };
        };
        if (_idx != -1) then {
            _channelCtrl lbSetCurSel _idx;
        };
        setCurrentChannel _channel;
    };
};

RB205_MarkerShortcut_namesForRule = {
    params ["_rule"];
    if (_rule isEqualTo []) exitWith { [] };
    private _names = _rule param [5, []];
    if !(_names isEqualType []) exitWith { [] };
    private _on = _rule param [6, count _names > 0];
    if !(_on isEqualType true) then { _on = count _names > 0; };
    if (!_on) exitWith { [] };
    _names
};

RB205_MarkerShortcut_takenNames = {
    params ["_rule"];
    private _hide = _rule param [7, false];
    if !(_hide isEqualType false) exitWith { [] };
    if (!_hide) exitWith { [] };
    private _names = [_rule] call RB205_MarkerShortcut_namesForRule;
    if (_names isEqualTo []) exitWith { [] };
    private _skip = "";
    if (!isNil "ace_markers_editingMarker" && { ace_markers_editingMarker isEqualType "" }) then {
        _skip = ace_markers_editingMarker;
    };
    private _blob = " ";
    {
        if (_x != _skip) then {
            private _text = markerText _x;
            if (_text != "") then {
                _blob = _blob + ((toLower _text) splitString " ,:;" joinString " ") + " ";
            };
        };
    } forEach allMapMarkers;
    private _taken = [];
    {
        private _key = toLower _x;
        if (_key != "") then {
            private _needle = " " + (_key splitString " ,:;" joinString " ") + " ";
            if (_blob find _needle >= 0) then { _taken pushBack _key; };
        };
    } forEach _names;
    _taken
};

RB205_MarkerShortcut_namesToggleDraw = {
    params ["_display"];
    private _btn = _display displayCtrl 72825;
    if (isNull _btn) exitWith {};
    if (_display getVariable ["RB205_MarkerShortcut_namesOn", false]) then {
        _btn ctrlSetText localize "STR_shadow_marker_on";
    } else {
        _btn ctrlSetText localize "STR_shadow_marker_off";
    };
    private _label = _display displayCtrl 72824;
    private _uniqueLabel = _display displayCtrl 72827;
    private _uniqueBtn = _display displayCtrl 72828;
    private _edit = _display displayCtrl 72826;
    private _geom = _display getVariable ["RB205_MarkerShortcut_namesGeom", []];
    if (isNull _uniqueBtn || { isNull _edit } || { count _geom < 3 }) exitWith {};
    _geom params ["_lx", "_ly", "_lh"];
    private _hasList = count (_display getVariable ["RB205_MarkerShortcut_editNames", []]) > 0;
    private _gap = 0.008;
    private _nameW = 0.08;
    private _swW = 0.105;
    private _uniqW = 0.125;
    private _editW = 0.2;
    _label ctrlSetPosition [_lx, _ly, _nameW, _lh];
    _label ctrlCommit 0;
    _btn ctrlSetPosition [_lx + _nameW, _ly, _swW, _lh];
    _btn ctrlCommit 0;
    private _next = _lx + _nameW + _swW + _gap;
    if (_hasList) then {
        _uniqueLabel ctrlSetPosition [_next, _ly, _uniqW, _lh];
        _uniqueLabel ctrlCommit 0;
        _uniqueLabel ctrlShow true;
        _uniqueBtn ctrlSetPosition [_next + _uniqW, _ly, _swW, _lh];
        _uniqueBtn ctrlCommit 0;
        _uniqueBtn ctrlShow true;
        if (_display getVariable ["RB205_MarkerShortcut_hideUsed", false]) then {
            _uniqueBtn ctrlSetText localize "STR_shadow_marker_on";
        } else {
            _uniqueBtn ctrlSetText localize "STR_shadow_marker_off";
        };
        _next = _next + _uniqW + _swW + _gap;
    } else {
        _uniqueLabel ctrlShow false;
        _uniqueBtn ctrlShow false;
    };
    _edit ctrlSetPosition [_next, _ly, _editW, _lh];
    _edit ctrlCommit 0;
};

RB205_MarkerShortcut_namesEditorRefresh = {
    params ["_display"];
    private _list = _display displayCtrl 72832;
    if (isNull _list) exitWith {};
    lbClear _list;
    {
        private _i = _list lbAdd _x;
        _list lbSetData [_i, _x];
    } forEach (_display getVariable ["RB205_MarkerShortcut_editNames", []]);
};

RB205_MarkerShortcut_namesEditorClose = {
    params ["_display"];
    {
        private _ctrl = _display displayCtrl _x;
        if (!isNull _ctrl) then { ctrlDelete _ctrl; };
    } forEach [72830, 72831, 72832, 72833, 72834, 72835];
    {
        ctrlDelete (_display displayCtrl _x);
    } forEach (_display getVariable ["RB205_MarkerShortcut_editorCatches", []]);
    _display setVariable ["RB205_MarkerShortcut_editorCatches", []];
};

RB205_MarkerShortcut_namesEditorOpen = {
    params ["_display"];
    if (!isNull (_display displayCtrl 72830)) exitWith {
        [_display] call RB205_MarkerShortcut_namesEditorClose;
    };
    private _pos = _display getVariable ["RB205_MarkerShortcut_panelPos", []];
    if (count _pos < 4) exitWith {};
    _pos params ["_x", "_y", "_w", "_h"];

    private _gap = 0.008;
    private _pw = 0.28;
    private _px = _x + _w + _gap;
    private _pad = 0.012;
    private _titleH = 0.045;
    private _btnH = 0.045;
    private _editH = 0.04;
    private _btnY = _h - _pad - _btnH;
    private _editY = _btnY - 0.008 - _editH;
    private _listY = _titleH + 0.006;
    private _listH = (_editY - 0.008 - _listY) max 0.08;

    private _bg = _display ctrlCreate ["RB205_MarkerShortcut_Panel", 72830];
    _bg ctrlSetPosition [_px, _y, _pw, _h];
    _bg ctrlCommit 0;

    private _title = _display ctrlCreate ["RB205_MarkerShortcut_Title", 72831];
    _title ctrlSetPosition [_px, _y, _pw, _titleH];
    _title ctrlSetText (" " + localize "STR_shadow_marker_names");
    _title ctrlCommit 0;

    private _list = _display ctrlCreate ["RscListBox", 72832];
    _list ctrlSetPosition [_px + _pad, _y + _listY, _pw - (2 * _pad), _listH];
    _list ctrlCommit 0;

    private _edit = _display ctrlCreate ["RscEdit", 72833];
    _edit ctrlSetPosition [_px + _pad, _y + _editY, _pw - (2 * _pad), _editH];
    _edit ctrlSetTooltip localize "STR_shadow_marker_nameHint";
    _edit ctrlCommit 0;

    private _btnW = ((_pw - (2 * _pad)) - 0.008) / 2;
    private _neu = _display ctrlCreate ["RscButtonMenu", 72834];
    _neu ctrlSetPosition [_px + _pad, _y + _btnY, _btnW, _btnH];
    _neu ctrlSetText localize "STR_shadow_marker_new";
    _neu ctrlCommit 0;
    _neu ctrlAddEventHandler ["ButtonClick", {
        params ["_ctrl"];
        private _display = ctrlParent _ctrl;
        private _edit = _display displayCtrl 72833;
        private _name = ctrlText _edit;
        while { _name find " " == 0 } do { _name = _name select [1]; };
        while { count _name > 0 && { _name select [count _name - 1, 1] == " " } } do {
            _name = _name select [0, count _name - 1];
        };
        if (_name isEqualTo "") exitWith { ctrlSetFocus _edit; };
        private _names = +(_display getVariable ["RB205_MarkerShortcut_editNames", []]);
        private _key = toLower _name;
        private _exists = false;
        { if ((toLower _x) == _key) exitWith { _exists = true; }; } forEach _names;
        if (_exists) exitWith { ctrlSetFocus _edit; };
        _names pushBack _name;
        _display setVariable ["RB205_MarkerShortcut_editNames", _names];
        _edit ctrlSetText "";
        [_display] call RB205_MarkerShortcut_namesEditorRefresh;
        [_display] call RB205_MarkerShortcut_namesToggleDraw;
        ctrlSetFocus _edit;
    }];

    private _del = _display ctrlCreate ["RscButtonMenu", 72835];
    _del ctrlSetPosition [_px + _pad + _btnW + 0.008, _y + _btnY, _btnW, _btnH];
    _del ctrlSetText localize "STR_shadow_marker_delete";
    _del ctrlCommit 0;
    _del ctrlAddEventHandler ["ButtonClick", {
        params ["_ctrl"];
        private _display = ctrlParent _ctrl;
        private _list = _display displayCtrl 72832;
        private _sel = lbCurSel _list;
        if (_sel < 0) exitWith {};
        private _names = +(_display getVariable ["RB205_MarkerShortcut_editNames", []]);
        if (_sel >= count _names) exitWith {};
        _names deleteAt _sel;
        _display setVariable ["RB205_MarkerShortcut_editNames", _names];
        [_display] call RB205_MarkerShortcut_namesEditorRefresh;
        [_display] call RB205_MarkerShortcut_namesToggleDraw;
    }];

    [_display] call RB205_MarkerShortcut_namesEditorRefresh;
    {
        [_display, _x, "RB205_MarkerShortcut_editorCatches", 72890] call RB205_MarkerShortcut_catch;
    } forEach [
        [_px, _y + _titleH, _pad, _h - _titleH],
        [_px + _pw - _pad, _y + _titleH, _pad, _h - _titleH],
        [_px + _pad, _y + _titleH, _pw - (2 * _pad), _listY - _titleH],
        [_px + _pad, _y + _listY + _listH, _pw - (2 * _pad), _editY - (_listY + _listH)],
        [_px + _pad, _y + _editY + _editH, _pw - (2 * _pad), _btnY - (_editY + _editH)],
        [_px + _pad + _btnW, _y + _btnY, 0.008, _btnH],
        [_px + _pad, _y + _btnY + _btnH, _pw - (2 * _pad), _h - (_btnY + _btnH)]
    ];
    ctrlSetFocus _edit;
};

RB205_MarkerShortcut_namesPlace = {
    params ["_display", "_bg", "_title", "_list"];
    private _minX = 1e6;
    private _minY = 1e6;
    private _maxX = -1e6;
    private _maxY = -1e6;
    private _found = false;
    {
        private _idc = ctrlIDC _x;
        if (_idc >= 0 && { !(_idc in [72840, 72841, 72842]) } && { ctrlShown _x } && { ctrlType _x != 15 }) then {
            ([_x] call RB205_MarkerShortcut_absPos) params ["_x0", "_y0", "_w0", "_h0"];
            if (_w0 > 0.02 && { _h0 > 0.015 } && { _w0 < safeZoneW * 0.5 } && { _h0 < safeZoneH * 0.75 }) then {
                _found = true;
                _minX = _minX min _x0;
                _minY = _minY min _y0;
                _maxX = _maxX max (_x0 + _w0);
                _maxY = _maxY max (_y0 + _h0);
            };
        };
    } forEach allControls _display;
    if (!_found) then {
        private _edit = _display getVariable ["RB205_MarkerShortcut_edit", controlNull];
        if (!isNull _edit) then {
            ([_edit] call RB205_MarkerShortcut_absPos) params ["_x0", "_y0", "_w0", "_h0"];
            _minX = _x0;
            _minY = _y0 - 0.09;
            _maxX = _x0 + _w0;
            _maxY = _y0 + 0.46;
            _found = _w0 > 0.02;
        };
    };
    if (!_found) exitWith { false };

    private _gap = 0.006;
    private _panelW = 0.18;
    private _markerTitle = _display displayCtrl 1001;
    private _headerH = if (!isNull _markerTitle) then { (ctrlPosition _markerTitle) select 3 } else { 0 };
    if (_headerH < 0.02) then {
        _headerH = (((safezoneW / safezoneH) min 1.2) / 1.2) / 25;
    };
    private _panelX = _maxX + _gap;
    private _panelH = (_maxY - _minY) max 0.2;
    _bg ctrlSetPosition [_panelX, _minY, _panelW, _panelH];
    _bg ctrlCommit 0;
    _title ctrlSetPosition [_panelX, _minY, _panelW, _headerH];
    _title ctrlCommit 0;
    _list ctrlSetPosition [_panelX, _minY + _headerH, _panelW, (_panelH - _headerH) max 0.04];
    _list ctrlCommit 0;
    true
};

RB205_MarkerShortcut_namesEnsure = {
    params ["_display"];
    private _list = _display getVariable ["RB205_MarkerShortcut_nameList", controlNull];
    if (!isNull _list) exitWith { _list };

    private _bg = _display ctrlCreate ["RscText", 72842];
    _bg ctrlSetBackgroundColor [0, 0, 0, 0.7];
    _bg ctrlCommit 0;

    private _title = _display ctrlCreate ["RB205_MarkerShortcut_NameTitle", 72841];
    _title ctrlSetBackgroundColor [
        profileNamespace getVariable ["GUI_BCG_RGB_R", 0.77],
        profileNamespace getVariable ["GUI_BCG_RGB_G", 0.51],
        profileNamespace getVariable ["GUI_BCG_RGB_B", 0.08],
        profileNamespace getVariable ["GUI_BCG_RGB_A", 0.8]
    ];
    _title ctrlSetText (" " + localize "STR_shadow_marker_names");
    _title ctrlCommit 0;

    _list = _display ctrlCreate ["RB205_MarkerShortcut_NameList", 72840];
    _list ctrlShow false;
    _bg ctrlShow false;
    _title ctrlShow false;
    _list ctrlCommit 0;
    _list ctrlAddEventHandler ["LBSelChanged", {
        params ["_ctrl", "_idx"];
        if (_idx < 0) exitWith {};
        if (_ctrl getVariable ["RB205_MarkerShortcut_filling", false]) exitWith {};
        private _display = ctrlParent _ctrl;
        private _edit = _display getVariable ["RB205_MarkerShortcut_edit", controlNull];
        if (isNull _edit) exitWith {};
        private _name = _ctrl lbData _idx;
        if (_name isEqualTo "") exitWith {};
        private _typed = ctrlText _edit;
        private _key = (_typed splitString " ") param [0, ""];
        _edit ctrlSetText format ["%1 %2", _key, _name];
        ctrlSetFocus _edit;
    }];

    _display setVariable ["RB205_MarkerShortcut_nameList", _list];
    _display setVariable ["RB205_MarkerShortcut_nameBg", _bg];
    _display setVariable ["RB205_MarkerShortcut_nameTitle", _title];
    _list
};

RB205_MarkerShortcut_namesShow = {
    params ["_display", "_show"];
    {
        private _ctrl = _display getVariable [_x, controlNull];
        if (!isNull _ctrl) then { _ctrl ctrlShow _show; };
    } forEach ["RB205_MarkerShortcut_nameList", "RB205_MarkerShortcut_nameBg", "RB205_MarkerShortcut_nameTitle"];
};

RB205_MarkerShortcut_namesUpdate = {
    params ["_display"];
    [_display] call RB205_MarkerShortcut_bindDialog;
    if !(_display getVariable ["RB205_MarkerShortcut_bound", false]) exitWith {};
    private _edit = _display getVariable ["RB205_MarkerShortcut_edit", controlNull];
    if (isNull _edit) exitWith {};

    private _text = ctrlText _edit;
    private _rule = [_text] call RB205_MarkerShortcut_keyword;
    private _names = [_rule] call RB205_MarkerShortcut_namesForRule;
    if (count _names > 0 && { _rule param [7, false] isEqualType false } && { _rule param [7, false] }) then {
        private _taken = [_rule] call RB205_MarkerShortcut_takenNames;
        _names = _names select { !((toLower _x) in _taken) };
    };
    private _prefix = (_text splitString " ") param [0, ""];
    private _rest = "";
    if (_prefix != "" && { count _text > count _prefix }) then {
        _rest = _text select [count _prefix];
        while { _rest find " " == 0 } do { _rest = _rest select [1]; };
    };
    private _filter = toLower _rest;
    private _shown = _names select { (toLower _x) find _filter == 0 };

    if (_shown isEqualTo []) exitWith {
        [_display, false] call RB205_MarkerShortcut_namesShow;
    };

    private _list = [_display] call RB205_MarkerShortcut_namesEnsure;
    private _bg = _display getVariable ["RB205_MarkerShortcut_nameBg", controlNull];
    private _title = _display getVariable ["RB205_MarkerShortcut_nameTitle", controlNull];
    if !([_display, _bg, _title, _list] call RB205_MarkerShortcut_namesPlace) exitWith {
        [_display, false] call RB205_MarkerShortcut_namesShow;
    };
    [_display, true] call RB205_MarkerShortcut_namesShow;

    private _sig = _shown joinString "|";
    if (_sig == _list getVariable ["RB205_MarkerShortcut_sig", ""]) exitWith {};
    _list setVariable ["RB205_MarkerShortcut_filling", true];
    lbClear _list;
    {
        private _i = _list lbAdd _x;
        _list lbSetData [_i, _x];
    } forEach _shown;
    _list setVariable ["RB205_MarkerShortcut_sig", _sig];
    _list setVariable ["RB205_MarkerShortcut_filling", false];
};

RB205_MarkerShortcut_setByData = {
    params ["_combo", "_data"];
    private _idx = 0;
    for "_i" from 0 to ((lbSize _combo) - 1) do {
        if (_combo lbData _i == _data) exitWith { _idx = _i; };
    };
    _combo lbSetCurSel _idx;
};

RB205_MarkerShortcut_setMarker = {
    params ["_combo", "_class"];
    private _use = [_class] call RB205_MarkerShortcut_resolveMarker;
    private _idx = -1;
    for "_i" from 0 to ((lbSize _combo) - 1) do {
        if (_combo lbData _i == _use) exitWith { _idx = _i; };
    };
    if (_idx < 0) then {
        for "_i" from 0 to ((lbSize _combo) - 1) do {
            private _text = toLower (_combo lbText _i);
            if (_combo lbData _i == "mil_dot" || { _text find "dot" == 0 } || { _text find "punkt" == 0 }) exitWith { _idx = _i; };
        };
    };
    if (_idx >= 0) then { _combo lbSetCurSel _idx; };
};

RB205_MarkerShortcut_setByValue = {
    params ["_combo", "_value"];
    private _idx = 0;
    for "_i" from 0 to ((lbSize _combo) - 1) do {
        if (_combo lbValue _i == _value) exitWith { _idx = _i; };
    };
    _combo lbSetCurSel _idx;
};

RB205_MarkerShortcut_setChannel = {
    params ["_combo", "_channel"];
    if (_channel isEqualType 0) exitWith {
        [_combo, _channel] call RB205_MarkerShortcut_setByValue;
    };
    if !(_channel isEqualType "") exitWith {
        [_combo, -1] call RB205_MarkerShortcut_setByValue;
    };
    private _want = toLower _channel;
    private _compact = _want splitString " " joinString "";
    private _idx = -1;
    for "_i" from 0 to ((lbSize _combo) - 1) do {
        private _label = toLower (_combo lbText _i);
        private _key = _label splitString " " joinString "";
        if (_key == _compact || { _label == _want }) exitWith { _idx = _i; };
    };
    if (_idx >= 0) then {
        _combo lbSetCurSel _idx;
    } else {
        [_combo, -1] call RB205_MarkerShortcut_setByValue;
    };
};

RB205_MarkerShortcut_snapScale = {
    params ["_value", ["_shift", false]];
    private _step = if (_shift) then { 0.1 } else { 0.01 };
    private _snapped = round (_value / _step) * _step;
    _snapped = round (_snapped * 100) / 100;
    (0.5 max _snapped) min 2
};

RB205_MarkerShortcut_columns = [0, 0.08, 0.26, 0.54, 0.70, 0.82];

RB205_MarkerShortcut_loadRule = {
    params ["_display", "_rule"];
    _rule params ["_word", "_class", "_color"];
    private _scale = _rule param [3, 1];
    private _channel = _rule param [4, -1];
    private _names = _rule param [5, []];
    if !(_scale isEqualType 0) then { _scale = 1; };
    if !(_names isEqualType []) then { _names = []; };
    private _on = _rule param [6, count _names > 0];
    if !(_on isEqualType true) then { _on = count _names > 0; };
    private _hideUsed = _rule param [7, false];
    if !(_hideUsed isEqualType true) then { _hideUsed = false; };
    _display setVariable ["RB205_MarkerShortcut_editNames", +_names];
    _display setVariable ["RB205_MarkerShortcut_namesOn", _on];
    _display setVariable ["RB205_MarkerShortcut_hideUsed", _hideUsed];
    [_display] call RB205_MarkerShortcut_namesToggleDraw;
    [_display] call RB205_MarkerShortcut_namesEditorRefresh;
    (_display displayCtrl 72804) ctrlSetText _word;
    [_display displayCtrl 72806, _class] call RB205_MarkerShortcut_setMarker;
    [_display displayCtrl 72808, [_color] call RB205_MarkerShortcut_resolveColor] call RB205_MarkerShortcut_setByData;
    private _slider = _display displayCtrl 72814;
    _slider sliderSetPosition _scale;
    (_display displayCtrl 72813) ctrlSetText (_scale toFixed 2);
    [_display displayCtrl 72815, [_channel] call RB205_MarkerShortcut_resolveChannel] call RB205_MarkerShortcut_setChannel;
};

RB205_MarkerShortcut_refreshList = {
    params ["_display", ["_selectWord", ""]];
    private _list = _display displayCtrl 72802;
    if (isNull _list) exitWith {};
    _display setVariable ["RB205_MarkerShortcut_ignoreSel", true];
    lnbClear _list;
    _list lnbSetColumnsPos RB205_MarkerShortcut_columns;
    private _userIdx = [];
    private _defaultIdx = [];
    {
        if ([_x] call RB205_MarkerShortcut_isDefaultRule) then {
            _defaultIdx pushBack _forEachIndex;
        } else {
            _userIdx pushBack _forEachIndex;
        };
    } forEach RB205_MarkerShortcut_rules;
    private _addRow = {
        params ["_ruleIndex"];
        private _rule = RB205_MarkerShortcut_rules select _ruleIndex;
        _rule params ["_word", "_class", "_color"];
        private _scale = _rule param [3, 1];
        private _channel = [_rule param [4, -1]] call RB205_MarkerShortcut_resolveChannel;
        private _names = _rule param [5, []];
        if !(_scale isEqualType 0) then { _scale = 1; };
        if !(_names isEqualType []) then { _names = []; };
        private _shownClass = [_class] call RB205_MarkerShortcut_resolveMarker;
        private _shownColor = [_color] call RB205_MarkerShortcut_resolveColor;
        private _markerName = getText (configFile >> "CfgMarkers" >> _shownClass >> "name");
        if (_markerName find "$" == 0) then { _markerName = localize _markerName; };
        private _colorName = "-";
        if (_shownColor != "") then {
            _colorName = getText (configFile >> "CfgMarkerColors" >> _shownColor >> "name");
            if (_colorName find "$" == 0) then { _colorName = localize _colorName; };
        };
        private _row = _list lnbAddRow ["", toUpper _word, _markerName, _colorName, _scale toFixed 2, [_channel] call RB205_MarkerShortcut_channelLabel];
        _list lnbSetPicture [[_row, 0], getText (configFile >> "CfgMarkers" >> _shownClass >> "icon")];
        _list lnbSetData [[_row, 0], _word];
        _list lnbSetValue [[_row, 0], _ruleIndex];
        private _on = _rule param [6, count _names > 0];
        if !(_on isEqualType true) then { _on = count _names > 0; };
        private _tip = _word;
        if (_on && { count _names > 0 }) then {
            _tip = _word + " | " + (_names joinString ", ");
        };
        _list lnbSetTooltip [[_row, 1], _tip];
        _list lnbSetTooltip [[_row, 2], _markerName];
    };
    { [_x] call _addRow; } forEach _userIdx;
    private _line = format ["--%1-------------------", toUpper localize "STR_shadow_marker_defaults"];
    private _sep = _list lnbAddRow [_line, "", "", "", "", ""];
    _list lnbSetValue [[_sep, 0], -1];
    _list lnbSetData [[_sep, 0], ""];
    _list lnbSetColor [[_sep, 0], [1, 0.86, 0.45, 1]];
    { [_x] call _addRow; } forEach _defaultIdx;
    if (_selectWord != "") then {
        private _rows = lnbSize _list select 0;
        for "_i" from 0 to (_rows - 1) do {
            if (_list lnbData [_i, 0] == _selectWord) exitWith {
                _list lnbSetCurSelRow _i;
                _display setVariable ["RB205_MarkerShortcut_editIndex", _list lnbValue [_i, 0]];
            };
        };
    };
    _display setVariable ["RB205_MarkerShortcut_ignoreSel", false];
};

RB205_MarkerShortcut_closeUi = {
    params ["_display"];
    if (isNull _display) exitWith {};
    _display setVariable ["RB205_MarkerShortcut_uiopen", false];
    _display setVariable ["RB205_MarkerShortcut_editIndex", -1];
    {
        private _ctrl = _display displayCtrl _x;
        if (!isNull _ctrl) then {
            ctrlDelete _ctrl;
        };
    } forEach [72800, 72801, 72802, 72803, 72804, 72805, 72806, 72807, 72808, 72809, 72811, 72812, 72813, 72814, 72815, 72816, 72817, 72818, 72819, 72820, 72821, 72822, 72823, 72824, 72825, 72826, 72827, 72828, 72830, 72831, 72832, 72833, 72834, 72835];
    {
        ctrlDelete (_display displayCtrl _x);
    } forEach (_display getVariable ["RB205_MarkerShortcut_catches", []]);
    {
        ctrlDelete (_display displayCtrl _x);
    } forEach (_display getVariable ["RB205_MarkerShortcut_editorCatches", []]);
    _display setVariable ["RB205_MarkerShortcut_catches", []];
    _display setVariable ["RB205_MarkerShortcut_editorCatches", []];
};

RB205_MarkerShortcut_newRule = ["", "RB205_M_dot", "ColorBlack", 1, "side", [], false, false];

RB205_MarkerShortcut_catch = {
    params ["_display", "_rect", ["_bucket", "RB205_MarkerShortcut_catches"], ["_base", 72850]];
    _rect params ["_cx", "_cy", "_cw", "_ch"];
    if (_cw < 0.001 || { _ch < 0.001 }) exitWith {};
    private _ids = _display getVariable [_bucket, []];
    private _idc = _base + count _ids;
    if (_idc >= _base + 40) exitWith {};
    private _ctrl = _display ctrlCreate ["RB205_MarkerShortcut_Catch", _idc];
    _ctrl ctrlSetPosition [_cx, _cy, _cw, _ch];
    _ctrl ctrlCommit 0;
    _ids pushBack _idc;
    _display setVariable [_bucket, _ids];
};

RB205_MarkerShortcut_openUi = {
    params ["_map"];
    [_map] call RB205_MarkerShortcut_closeUi;
    private _display = _map;

    private _w = 0.72;
    private _h = 0.80;
    private _x = safeZoneX + (safeZoneW - _w) / 2;
    private _y = safeZoneY + (safeZoneH - _h) / 2;
    private _pad = 0.02;
    private _titleH = 0.045;
    private _headerH = 0.03;
    private _headerY = _titleH + _pad;
    private _listY = _headerY + _headerH;
    private _labelW = 0.14;
    private _fieldX = _pad + _labelW;
    private _fieldRight = _w - _pad;
    private _fieldW = _fieldRight - _fieldX;
    private _wordY = 0.445;
    private _markerY = 0.495;
    private _colorY = 0.545;
    private _scaleY = 0.595;
    private _namesY = 0.645;
    private _btnY = _h - _pad - 0.045;
    private _listH = _wordY - _pad - _listY;
    _display setVariable ["RB205_MarkerShortcut_panelPos", [_x, _y, _w, _h]];

    private _bg = _display ctrlCreate ["RB205_MarkerShortcut_Panel", 72800];
    _bg ctrlSetPosition [_x, _y, _w, _h];
    _bg ctrlCommit 0;

    private _title = _display ctrlCreate ["RB205_MarkerShortcut_Title", 72801];
    _title ctrlSetPosition [_x, _y, _w, _titleH];
    _title ctrlSetText (" " + localize "STR_shadow_marker_mod");
    _title ctrlCommit 0;

    _display setVariable ["RB205_MarkerShortcut_editIndex", -1];
    _display setVariable ["RB205_MarkerShortcut_ignoreSel", false];

    private _listX = _x + _pad;
    private _listW = _w - (2 * _pad);
    private _headers = [
        localize "STR_shadow_marker_shortcut",
        localize "STR_shadow_marker_symbol",
        localize "STR_shadow_marker_color",
        localize "STR_shadow_marker_size",
        localize "STR_shadow_marker_channel"
    ];
    {
        private _header = _display ctrlCreate ["RB205_MarkerShortcut_Label", 72819 + _forEachIndex];
        private _col = RB205_MarkerShortcut_columns select (_forEachIndex + 1);
        private _next = if (_forEachIndex + 2 < count RB205_MarkerShortcut_columns) then {
            RB205_MarkerShortcut_columns select (_forEachIndex + 2)
        } else {
            1
        };
        _header ctrlSetPosition [_listX + (_col * _listW), _y + _headerY, (_next - _col) * _listW, _headerH];
        _header ctrlSetText _x;
        _header ctrlSetTextColor [1, 0.86, 0.45, 1];
        _header ctrlCommit 0;
    } forEach _headers;

    private _list = _display ctrlCreate ["RB205_MarkerShortcut_List", 72802];
    _list ctrlSetPosition [_listX, _y + _listY, _listW, _listH];
    _list lnbSetColumnsPos RB205_MarkerShortcut_columns;
    _list ctrlCommit 0;
    _list ctrlAddEventHandler ["LBSelChanged", {
        params ["_ctrl", "_idx"];
        private _display = ctrlParent _ctrl;
        if (_display getVariable ["RB205_MarkerShortcut_ignoreSel", false]) exitWith {};
        if (_idx < 0) exitWith {};
        private _ruleIndex = _ctrl lnbValue [_idx, 0];
        if (_ruleIndex < 0 || { _ruleIndex >= count RB205_MarkerShortcut_rules } || { [RB205_MarkerShortcut_rules select _ruleIndex] call RB205_MarkerShortcut_isDefaultRule }) exitWith {
            _display setVariable ["RB205_MarkerShortcut_ignoreSel", true];
            private _edit = _display getVariable ["RB205_MarkerShortcut_editIndex", -1];
            private _back = -1;
            if (_edit >= 0) then {
                private _rows = lnbSize _ctrl select 0;
                for "_i" from 0 to (_rows - 1) do {
                    if (_ctrl lnbValue [_i, 0] == _edit) exitWith { _back = _i; };
                };
            };
            _ctrl lnbSetCurSelRow _back;
            _display setVariable ["RB205_MarkerShortcut_ignoreSel", false];
        };
        _display setVariable ["RB205_MarkerShortcut_editIndex", _ruleIndex];
        [_display, RB205_MarkerShortcut_rules select _ruleIndex] call RB205_MarkerShortcut_loadRule;
    }];

    private _wordLabel = _display ctrlCreate ["RB205_MarkerShortcut_Label", 72803];
    _wordLabel ctrlSetPosition [_x + _pad, _y + _wordY, _labelW, 0.04];
    _wordLabel ctrlSetText localize "STR_shadow_marker_shortcut";
    _wordLabel ctrlCommit 0;

    private _word = _display ctrlCreate ["RscEdit", 72804];
    _word ctrlSetPosition [_x + _fieldX, _y + _wordY, _fieldW, 0.04];
    _word ctrlCommit 0;

    private _markerLabel = _display ctrlCreate ["RB205_MarkerShortcut_Label", 72805];
    _markerLabel ctrlSetPosition [_x + _pad, _y + _markerY, _labelW, 0.04];
    _markerLabel ctrlSetText localize "STR_shadow_marker_symbol";
    _markerLabel ctrlCommit 0;

    private _markers = _display ctrlCreate ["RscCombo", 72806];
    _markers ctrlSetPosition [_x + _fieldX, _y + _markerY, _fieldW, 0.04];
    _markers ctrlCommit 0;

    private _entries = if (!isNil "ace_markers_MarkersCache") then {
        ace_markers_MarkersCache apply { [_x select 0, _x select 3, _x select 2] }
    } else {
        private _markerList = [];
        private _cfg = configFile >> "CfgMarkers";
        for "_i" from 0 to (count _cfg - 1) do {
            private _marker = _cfg select _i;
            if (getNumber (_marker >> "scope") isEqualTo 2) then {
                _markerList pushBack [getText (_marker >> "name"), configName _marker, getText (_marker >> "icon")];
            };
        };
        _markerList
    };
    {
        _x params ["_name", "_class", "_icon"];
        if (_name find "$" == 0) then { _name = localize _name; };
        private _idx = _markers lbAdd _name;
        _markers lbSetPicture [_idx, _icon];
        _markers lbSetData [_idx, _class];
    } forEach _entries;

    private _colorLabel = _display ctrlCreate ["RB205_MarkerShortcut_Label", 72807];
    _colorLabel ctrlSetPosition [_x + _pad, _y + _colorY, _labelW, 0.04];
    _colorLabel ctrlSetText localize "STR_shadow_marker_color";
    _colorLabel ctrlCommit 0;

    private _colors = _display ctrlCreate ["RscCombo", 72808];
    private _pairGap = 0.012;
    private _colorW = (_fieldW - _pairGap) * 0.46;
    private _chanLabW = 0.11;
    private _chanX = _fieldX + _colorW + _pairGap;
    _colors ctrlSetPosition [_x + _fieldX, _y + _colorY, _colorW, 0.04];
    _colors ctrlCommit 0;
    private _noneColor = _colors lbAdd localize "STR_shadow_marker_none";
    _colors lbSetData [_noneColor, ""];

    private _colorCfg = configFile >> "CfgMarkerColors";
    for "_i" from 0 to (count _colorCfg - 1) do {
        private _color = _colorCfg select _i;
        if (getNumber (_color >> "scope") >= 2) then {
            private _idx = _colors lbAdd getText (_color >> "name");
            _colors lbSetData [_idx, configName _color];
            _colors lbSetTooltip [_idx, configName _color];
        };
    };

    private _scaleLabel = _display ctrlCreate ["RB205_MarkerShortcut_Label", 72816];
    _scaleLabel ctrlSetPosition [_x + _pad, _y + _scaleY, _labelW, 0.04];
    _scaleLabel ctrlSetText localize "STR_shadow_marker_size";
    _scaleLabel ctrlCommit 0;

    private _slider = _display ctrlCreate ["RscXSliderH", 72814];
    private _valueW = 0.06;
    private _sliderGap = 0.008;
    _slider ctrlSetPosition [_x + _fieldX, _y + _scaleY + 0.005, _fieldW - _valueW - _sliderGap, 0.035];
    _slider sliderSetRange [0.5, 2];
    _slider sliderSetSpeed [0.01, 0.1];
    _slider sliderSetPosition 1;
    _slider ctrlCommit 0;

    private _scaleValue = _display ctrlCreate ["RB205_MarkerShortcut_Label", 72813];
    _scaleValue ctrlSetPosition [_x + _fieldRight - _valueW, _y + _scaleY, _valueW, 0.04];
    _scaleValue ctrlSetText "1.00";
    _scaleValue ctrlCommit 0;
    _slider ctrlAddEventHandler ["SliderPosChanged", {
        params ["_ctrl", "_value"];
        private _display = ctrlParent _ctrl;
        private _snapped = [_value, _display getVariable ["RB205_MarkerShortcut_shift", false]] call RB205_MarkerShortcut_snapScale;
        if (abs (sliderPosition _ctrl - _snapped) > 0.001) then {
            _ctrl sliderSetPosition _snapped;
        };
        (_display displayCtrl 72813) ctrlSetText (_snapped toFixed 2);
    }];

    if ((_display getVariable ["RB205_MarkerShortcut_shiftDown", -1]) < 0) then {
        private _down = _display displayAddEventHandler ["KeyDown", {
            params ["_display", "_key", "_shift"];
            private _handled = false;
            if (_key == 1) then {
                if (_display getVariable ["RB205_MarkerShortcut_uiopen", false]) then {
                    [_display] call RB205_MarkerShortcut_closeUi;
                    _display setVariable ["RB205_MarkerShortcut_swallowEsc", diag_tickTime];
                    _handled = true;
                } else {
                    private _at = _display getVariable ["RB205_MarkerShortcut_swallowEsc", -1];
                    _handled = _at > 0 && { diag_tickTime - _at < 0.3 };
                };
            } else {
                if (_key in [42, 54]) then {
                    _display setVariable ["RB205_MarkerShortcut_shift", true];
                } else {
                    _display setVariable ["RB205_MarkerShortcut_shift", _shift];
                };
            };
            _handled
        }];
        private _up = _display displayAddEventHandler ["KeyUp", {
            params ["_display", "_key", "_shift"];
            private _handled = false;
            if (_key == 1) then {
                private _at = _display getVariable ["RB205_MarkerShortcut_swallowEsc", -1];
                _display setVariable ["RB205_MarkerShortcut_swallowEsc", -1];
                _handled = _at > 0 && { diag_tickTime - _at < 0.3 };
            } else {
                if (_key in [42, 54]) then {
                    _display setVariable ["RB205_MarkerShortcut_shift", false];
                } else {
                    _display setVariable ["RB205_MarkerShortcut_shift", _shift];
                };
            };
            _handled
        }];
        _display setVariable ["RB205_MarkerShortcut_shiftDown", _down];
        _display setVariable ["RB205_MarkerShortcut_shiftUp", _up];
    };

    private _channelLabel = _display ctrlCreate ["RB205_MarkerShortcut_Label", 72817];
    _channelLabel ctrlSetPosition [_x + _chanX, _y + _colorY, _chanLabW, 0.04];
    _channelLabel ctrlSetText localize "STR_shadow_marker_channel";
    _channelLabel ctrlCommit 0;

    private _channelIds = [] call RB205_MarkerShortcut_usableChannels;
    private _rows = (1 + count _channelIds) min 10;
    private _channelClass = if (_rows <= 1) then {
        "RB205_MarkerShortcut_Channel"
    } else {
        format ["RB205_MarkerShortcut_Channel_%1", _rows]
    };
    private _channels = _display ctrlCreate [_channelClass, 72815];
    _channels ctrlSetPosition [_x + _chanX + _chanLabW, _y + _colorY, _fieldRight - (_chanX + _chanLabW), 0.04];
    _channels ctrlCommit 0;
    private _noChannel = _channels lbAdd localize "STR_shadow_marker_none";
    _channels lbSetValue [_noChannel, -1];
    {
        private _idx = _channels lbAdd ([_x] call RB205_MarkerShortcut_channelLabel);
        _channels lbSetValue [_idx, _x];
    } forEach _channelIds;

    private _namesLabel = _display ctrlCreate ["RB205_MarkerShortcut_Label", 72824];
    _namesLabel ctrlSetText localize "STR_shadow_marker_names";
    _namesLabel ctrlCommit 0;

    private _namesToggle = _display ctrlCreate ["RscButtonMenu", 72825];
    _namesToggle ctrlSetText localize "STR_shadow_marker_off";
    _namesToggle ctrlCommit 0;
    _namesToggle ctrlAddEventHandler ["ButtonClick", {
        params ["_ctrl"];
        private _display = ctrlParent _ctrl;
        private _on = !(_display getVariable ["RB205_MarkerShortcut_namesOn", false]);
        _display setVariable ["RB205_MarkerShortcut_namesOn", _on];
        [_display] call RB205_MarkerShortcut_namesToggleDraw;
    }];

    private _uniqueLabel = _display ctrlCreate ["RB205_MarkerShortcut_Label", 72827];
    _uniqueLabel ctrlSetText localize "STR_shadow_marker_unique";
    _uniqueLabel ctrlSetTooltip localize "STR_shadow_marker_uniqueHint";
    _uniqueLabel ctrlShow false;
    _uniqueLabel ctrlCommit 0;

    private _uniqueBtn = _display ctrlCreate ["RscButtonMenu", 72828];
    _uniqueBtn ctrlSetText localize "STR_shadow_marker_off";
    _uniqueBtn ctrlSetTooltip localize "STR_shadow_marker_uniqueHint";
    _uniqueBtn ctrlShow false;
    _uniqueBtn ctrlCommit 0;
    _uniqueBtn ctrlAddEventHandler ["ButtonClick", {
        params ["_ctrl"];
        private _display = ctrlParent _ctrl;
        private _on = !(_display getVariable ["RB205_MarkerShortcut_hideUsed", false]);
        _display setVariable ["RB205_MarkerShortcut_hideUsed", _on];
        [_display] call RB205_MarkerShortcut_namesToggleDraw;
    }];

    _display setVariable ["RB205_MarkerShortcut_namesGeom", [_x + _pad, _y + _namesY, 0.04]];

    private _namesEditBtn = _display ctrlCreate ["RscButtonMenu", 72826];
    _namesEditBtn ctrlSetText localize "STR_shadow_marker_editList";
    _namesEditBtn ctrlCommit 0;
    _namesEditBtn ctrlAddEventHandler ["ButtonClick", {
        params ["_ctrl"];
        [ctrlParent _ctrl] call RB205_MarkerShortcut_namesEditorOpen;
    }];

    private _btnGap = 0.012;
    private _btnW = ((_w - (2 * _pad)) - (3 * _btnGap)) / 4;
    private _btnX = {
        params ["_i"];
        _pad + (_i * (_btnW + _btnGap))
    };

    private _new = _display ctrlCreate ["RscButtonMenu", 72818];
    _new ctrlSetPosition [_x + ([0] call _btnX), _y + _btnY, _btnW, 0.045];
    _new ctrlSetText localize "STR_shadow_marker_new";
    _new ctrlCommit 0;
    _new ctrlAddEventHandler ["ButtonClick", {
        params ["_ctrl"];
        private _display = ctrlParent _ctrl;
        private _list = _display displayCtrl 72802;
        _display setVariable ["RB205_MarkerShortcut_editIndex", -1];
        _display setVariable ["RB205_MarkerShortcut_ignoreSel", true];
        try {
            if (lnbCurSelRow _list >= 0) then {
                _list lnbSetCurSelRow -1;
            };
        } catch {};
        _display setVariable ["RB205_MarkerShortcut_ignoreSel", false];
        [_display, RB205_MarkerShortcut_newRule] call RB205_MarkerShortcut_loadRule;
        ctrlSetFocus (_display displayCtrl 72804);
    }];

    private _save = _display ctrlCreate ["RscButtonMenu", 72809];
    _save ctrlSetPosition [_x + ([1] call _btnX), _y + _btnY, _btnW, 0.045];
    _save ctrlSetText localize "STR_shadow_marker_save";
    _save ctrlCommit 0;
    _save ctrlAddEventHandler ["ButtonClick", {
        params ["_ctrl"];
        private _display = ctrlParent _ctrl;
        private _words = [ctrlText (_display displayCtrl 72804)] call RB205_MarkerShortcut_splitWords;
        if (_words isEqualTo []) exitWith {};
        private _word = _words joinString ", ";

        private _markers = _display displayCtrl 72806;
        private _colors = _display displayCtrl 72808;
        private _channelBox = _display displayCtrl 72815;
        private _class = _markers lbData lbCurSel _markers;
        private _color = _colors lbData lbCurSel _colors;
        private _scale = [_display displayCtrl 72814, _display getVariable ["RB205_MarkerShortcut_shift", false]] call {
            params ["_slider", "_shift"];
            [sliderPosition _slider, _shift] call RB205_MarkerShortcut_snapScale
        };
        private _channel = _channelBox lbValue lbCurSel _channelBox;
        private _names = +(_display getVariable ["RB205_MarkerShortcut_editNames", []]);
        private _namesOn = _display getVariable ["RB205_MarkerShortcut_namesOn", false];
        private _hideUsed = _display getVariable ["RB205_MarkerShortcut_hideUsed", false];
        if (_class isEqualTo "") exitWith {};

        private _rule = [_word, _class, _color, _scale, _channel, _names, _namesOn, _hideUsed];
        private _own = [_rule] call RB205_MarkerShortcut_ownWords;
        if (_own isEqualTo []) exitWith {};
        _rule set [0, _own joinString ", "];
        _word = _rule select 0;
        private _edit = _display getVariable ["RB205_MarkerShortcut_editIndex", -1];
        if (_edit >= 0 && { _edit < count RB205_MarkerShortcut_rules } && { [RB205_MarkerShortcut_rules select _edit] call RB205_MarkerShortcut_isDefaultRule }) then {
            _edit = -1;
        };
        private _kept = [];
        {
            if ([_x] call RB205_MarkerShortcut_isDefaultRule) then {
                _kept pushBack ([_x] call RB205_MarkerShortcut_copyRule);
            } else {
                if (_forEachIndex == _edit) then {
                    _kept pushBack _rule;
                } else {
                    private _remain = [];
                    {
                        if !(_x in _words) then { _remain pushBack _x; };
                    } forEach ([_x select 0] call RB205_MarkerShortcut_splitWords);
                    if (count _remain > 0) then {
                        private _other = +_x;
                        _other set [0, _remain joinString ", "];
                        _kept pushBack _other;
                    };
                };
            };
        } forEach RB205_MarkerShortcut_rules;
        if (_edit < 0 || { _edit >= count RB205_MarkerShortcut_rules }) then {
            _kept pushBack _rule;
        };
        RB205_MarkerShortcut_rules = _kept;
        _display setVariable ["RB205_MarkerShortcut_editIndex", RB205_MarkerShortcut_rules findIf { (_x select 0) == _word }];
        call RB205_MarkerShortcut_save;
        [_display, _word] call RB205_MarkerShortcut_refreshList;
    }];

    private _remove = _display ctrlCreate ["RscButtonMenu", 72811];
    _remove ctrlSetPosition [_x + ([2] call _btnX), _y + _btnY, _btnW, 0.045];
    _remove ctrlSetText localize "STR_shadow_marker_delete";
    _remove ctrlCommit 0;
    _remove ctrlAddEventHandler ["ButtonClick", {
        params ["_ctrl"];
        private _display = ctrlParent _ctrl;
        private _list = _display displayCtrl 72802;
        private _sel = lnbCurSelRow _list;
        if (_sel < 0) exitWith {};
        private _ruleIndex = _list lnbValue [_sel, 0];
        if (_ruleIndex < 0 || { _ruleIndex >= count RB205_MarkerShortcut_rules }) exitWith {};
        if ([RB205_MarkerShortcut_rules select _ruleIndex] call RB205_MarkerShortcut_isDefaultRule) exitWith {};
        RB205_MarkerShortcut_rules deleteAt _ruleIndex;
        _display setVariable ["RB205_MarkerShortcut_editIndex", -1];
        call RB205_MarkerShortcut_save;
        [_display] call RB205_MarkerShortcut_refreshList;
    }];

    private _close = _display ctrlCreate ["RscButtonMenu", 72812];
    _close ctrlSetPosition [_x + ([3] call _btnX), _y + _btnY, _btnW, 0.045];
    _close ctrlSetText localize "STR_shadow_marker_close";
    _close ctrlCommit 0;
    _close ctrlAddEventHandler ["ButtonClick", {
        params ["_ctrl"];
        [ctrlParent _ctrl] call RB205_MarkerShortcut_closeUi;
    }];

    [_display, RB205_MarkerShortcut_newRule] call RB205_MarkerShortcut_loadRule;
    private _rowTops = [_wordY, _markerY, _colorY, _scaleY, _namesY];
    private _rects = [
        [_x, _y + _titleH, _pad, _h - _titleH],
        [_x + _w - _pad, _y + _titleH, _pad, _h - _titleH],
        [_x + _pad, _y + _titleH, _w - (2 * _pad), _headerY - _titleH],
        [_listX, _y + _headerY, (RB205_MarkerShortcut_columns select 1) * _listW, _headerH],
        [_x + _pad, _y + _listY + _listH, _w - (2 * _pad), _wordY - (_listY + _listH)],
        [_x + _fieldX + _colorW, _y + _colorY, _pairGap, 0.04],
        [_x + _fieldRight - _valueW - _sliderGap, _y + _scaleY, _sliderGap, 0.04],
        [_x + _pad, _y + _namesY + 0.04, _w - (2 * _pad), _btnY - (_namesY + 0.04)],
        [_x + _pad, _y + _btnY + 0.045, _w - (2 * _pad), _h - _btnY - 0.045]
    ];
    for "_i" from 0 to (count _rowTops - 2) do {
        _rects pushBack [
            _x + _pad,
            _y + (_rowTops select _i) + 0.04,
            _w - (2 * _pad),
            (_rowTops select (_i + 1)) - (_rowTops select _i) - 0.04
        ];
    };
    for "_i" from 0 to 2 do {
        _rects pushBack [
            _x + _pad + ((_i + 1) * _btnW) + (_i * _btnGap),
            _y + _btnY,
            _btnGap,
            0.045
        ];
    };
    {
        [_display, _x] call RB205_MarkerShortcut_catch;
    } forEach _rects;
    [_display] call RB205_MarkerShortcut_refreshList;
    _display setVariable ["RB205_MarkerShortcut_uiopen", true];
};

RB205_MarkerShortcut_addButton = {
    params ["_display"];

    private _paper = controlNull;
    private _bestX = -1000;
    {
        if (ctrlShown _x && { (toLower ctrlText _x) find "textures_ca.paa" > -1 }) then {
            private _p = [_x] call RB205_MarkerShortcut_absPos;
            if ((_p select 1) < (safeZoneY + safeZoneH * 0.12) && { (_p select 0) > _bestX }) then {
                _paper = _x;
                _bestX = _p select 0;
            };
        };
    } forEach allControls _display;

    if (isNull _paper) exitWith {};

    private _gridW = ((safezoneW / safezoneH) min 1.2) / 40;
    private _gridH = (((safezoneW / safezoneH) min 1.2) / 1.2) / 25;
    private _w = 1.1 * _gridW;
    private _h = 1.1 * _gridH;

    ([_paper] call RB205_MarkerShortcut_absPos) params ["_px", "_py", "_pw", "_ph"];
    private _bx = _px - _w - (0.1 * _gridW);
    private _by = _py + (_ph - _h) / 2;

    private _btn = _display ctrlCreate ["RB205_MarkerShortcut_IconButton", 72810];
    if (isNull _btn) exitWith {};
    _btn ctrlSetPosition [_bx, _by, _w, _h];
    _btn ctrlSetText "\RB205_MarkerShortcut\data\marker.paa";
    _btn ctrlSetTextColor [1, 1, 1, 1];
    _btn ctrlSetActiveColor [1, 1, 1, 1];
    _btn ctrlSetBackgroundColor [0, 0, 0, 0];
    _btn ctrlSetTooltip localize "STR_shadow_marker_mod";
    _btn ctrlCommit 0;
    _btn ctrlAddEventHandler ["MouseEnter", {
        params ["_ctrl"];
        _ctrl ctrlSetText "\RB205_MarkerShortcut\data\marker_hover.paa";
        _ctrl ctrlCommit 0;
    }];
    _btn ctrlAddEventHandler ["MouseExit", {
        params ["_ctrl"];
        _ctrl ctrlSetText "\RB205_MarkerShortcut\data\marker.paa";
        _ctrl ctrlCommit 0;
    }];
    _btn ctrlAddEventHandler ["ButtonClick", {
        params ["_ctrl"];
        [ctrlParent _ctrl] call RB205_MarkerShortcut_toggleUi;
    }];
};

RB205_MarkerShortcut_toggleUi = {
    params ["_display"];
    if (_display getVariable ["RB205_MarkerShortcut_uiopen", false]) then {
        [_display] call RB205_MarkerShortcut_closeUi;
    } else {
        [_display] call RB205_MarkerShortcut_openUi;
    };
};

call RB205_MarkerShortcut_load;

RB205_MarkerShortcut_enabled = {
    missionNamespace getVariable ["RB205_MarkerShortcut_settingEnabled", true]
};

RB205_MarkerShortcut_namesEnabled = {
    (call RB205_MarkerShortcut_enabled) && { missionNamespace getVariable ["RB205_MarkerShortcut_settingNames", true] }
};

RB205_MarkerShortcut_searchRank = {
    params ["_text"];
    private _word = toLower ((_text splitString " ") param [0, ""]);
    private _rank = 3;
    {
        _x params ["_key", "_n"];
        private _len = count _key;
        if (_len > 0 && { _word find _key == 0 }) then {
            private _next = if (count _word > _len) then { _word select [_len, 1] } else { "" };
            if (_next isEqualTo "" || { !(_next in ["a","b","c","d","e","f","g","h","i","j","k","l","m","n","o","p","q","r","s","t","u","v","w","x","y","z","0","1","2","3","4","5","6","7","8","9"]) }) then {
                _rank = _n;
            };
        };
    } forEach [["lz", 0], ["dz", 1], ["rp", 2]];
    _rank
};

RB205_MarkerShortcut_searchMap = {
    params ["_display"];
    private _map = _display displayCtrl 51;
    if (!isNull _map && { ctrlType _map == 101 }) exitWith { _map };
    private _found = controlNull;
    {
        if (ctrlType _x == 101) exitWith { _found = _x; };
    } forEach allControls _display;
    _found
};

RB205_MarkerShortcut_searchGo = {
    params ["_list", "_idx"];
    if (_idx < 0) exitWith {};
    if (_list getVariable ["RB205_MarkerShortcut_filling", false]) exitWith {};
    private _marker = _list lbData _idx;
    if (_marker isEqualTo "") exitWith {};
    private _display = ctrlParent _list;
    private _map = [_display] call RB205_MarkerShortcut_searchMap;
    if (isNull _map) exitWith {};
    private _zoom = [_map] call RB205_MarkerShortcut_searchZoom;
    _map ctrlMapAnimAdd [0.3, _zoom, markerPos _marker];
    ctrlMapAnimCommit _map;

    _list setVariable ["RB205_MarkerShortcut_filling", true];
    _list lbSetCurSel -1;
    _list setVariable ["RB205_MarkerShortcut_filling", false];
    _display setVariable ["RB205_MarkerShortcut_searchOpen", false];
    _display setVariable ["RB205_MarkerShortcut_searchHideAt", -1];
    _list ctrlShow false;
    ctrlSetFocus _map;
};

RB205_MarkerShortcut_searchZoom = {
    params ["_map"];
    private _meters = 1600;
    private _box = [_map] call RB205_MarkerShortcut_absPos;
    private _midY = (_box select 1) + ((_box select 3) / 2);
    private _left = _map ctrlMapScreenToWorld [_box select 0, _midY];
    private _right = _map ctrlMapScreenToWorld [(_box select 0) + (_box select 2), _midY];
    private _width = abs ((_right select 0) - (_left select 0));
    if (_width < 10) exitWith {
        ( _meters / (worldSize max _meters) ) min 1
    };
    private _scale = (ctrlMapScale _map) * (_meters / _width);
    (_scale max 0.001) min 1
};

RB205_MarkerShortcut_searchLabel = {
    params ["_marker"];
    if (markerAlpha _marker <= 0) exitWith { "" };
    if (markerShape _marker == "ICON" && { !isClass (configFile >> "CfgMarkers" >> markerType _marker) }) exitWith { "" };
    private _text = markerText _marker;
    private _drop = [9, 10, 13, 32, 160, 8203, 8204, 8205, 8239, 8288, 65279];
    private _chars = toArray _text;
    if (( _chars select { !(_x in _drop) } ) isEqualTo []) exitWith { "" };
    while { count _chars > 0 && { (_chars select 0) in _drop } } do {
        _chars deleteAt 0;
    };
    while { count _chars > 0 && { (_chars select (count _chars - 1)) in _drop } } do {
        _chars deleteAt (count _chars - 1);
    };
    toString _chars
};

RB205_MarkerShortcut_searchOnMap = {
    params ["_marker"];
    private _limit = worldSize;
    if (_limit <= 0) exitWith { true };
    private _pos = markerPos _marker;
    private _mx = _pos select 0;
    private _my = _pos select 1;
    _mx >= 0 && { _mx <= _limit } && { _my >= 0 } && { _my <= _limit }
};

RB205_MarkerShortcut_searchTextLeft = {
    params ["_ctrl"];
    private _p = [_ctrl] call RB205_MarkerShortcut_absPos;
    private _left = _p select 0;
    private _text = ctrlText _ctrl;
    if (_text != "" && { _text find ".paa" < 0 }) then {
        private _tw = ctrlTextWidth _ctrl;
        if (_tw > 0.01) then {
            private _slack = (_p select 2) - _tw;
            if (_slack > 0.03) then { _left = _left + _slack; };
        };
    };
    _left
};

RB205_MarkerShortcut_searchAnchor = {
    params ["_display"];
    private _topLimit = safeZoneY + safeZoneH * 0.12;
    private _rightHalf = safeZoneX + safeZoneW * 0.45;
    private _best = controlNull;
    private _textLeft = 0;
    private _textTop = 0;
    private _textH = 0;
    private _bestLeft = 999;

    {
        if (ctrlShown _x && { ctrlIDC _x < 72800 }) then {
            private _t = ctrlText _x;
            if (count _t == 8 && { _t select [2, 1] == ":" } && { _t select [5, 1] == ":" }) then {
                private _p = [_x] call RB205_MarkerShortcut_absPos;
                if ((_p select 1) < _topLimit && { (_p select 0) > _rightHalf } && { (_p select 3) < 0.08 }) then {
                    private _left = [_x] call RB205_MarkerShortcut_searchTextLeft;
                    if (_left < _bestLeft) then {
                        _best = _x;
                        _bestLeft = _left;
                        _textLeft = _left;
                        _textTop = _p select 1;
                        _textH = _p select 3;
                    };
                };
            };
        };
    } forEach allControls _display;

    if (isNull _best) then {
        private _who = toLower name player;
        private _bestRight = -1;
        if (_who != "") then {
            {
                if (ctrlShown _x && { ctrlIDC _x < 72800 }) then {
                    private _text = toLower ctrlText _x;
                    if (_text find ".paa" < 0 && { _text find _who >= 0 }) then {
                        private _p = [_x] call RB205_MarkerShortcut_absPos;
                        if ((_p select 1) < _topLimit && { (_p select 3) < 0.08 } && { (_p select 2) > 0.02 }) then {
                            private _right = (_p select 0) + (_p select 2);
                            if (_right > _bestRight) then {
                                _best = _x;
                                _bestRight = _right;
                                _textLeft = [_x] call RB205_MarkerShortcut_searchTextLeft;
                                _textTop = _p select 1;
                                _textH = _p select 3;
                            };
                        };
                    };
                };
            } forEach allControls _display;
        };
    };

    if (isNull _best) exitWith { [] };

    for "_pass" from 1 to 4 do {
        private _next = _textLeft;
        {
            private _t = ctrlText _x;
            private _isPicture = _t find ".paa" >= 0;
            private _blank = !_isPicture && { (((toArray _t) select { !(_x in [9, 10, 13, 32, 160, 8203, 8204, 8205, 8239, 8288, 65279]) }) isEqualTo []) };
            if (ctrlShown _x && { _x != _best } && { ctrlIDC _x < 72800 } && { !_blank }) then {
                private _q = [_x] call RB205_MarkerShortcut_absPos;
                if (abs((_q select 1) - _textTop) < 0.02 && { (_q select 3) < 0.08 } && { (_q select 2) > 0.005 }) then {
                    private _qLeft = [_x] call RB205_MarkerShortcut_searchTextLeft;
                    private _qRight = _qLeft;
                    if (!_isPicture) then {
                        private _tw = ctrlTextWidth _x;
                        if (_tw > 0.01) then { _qRight = _qLeft + _tw; };
                    } else {
                        _qRight = (_q select 0) + (_q select 2);
                    };
                    if (_qRight <= _next + 0.01 && { _next - _qRight < 0.05 } && { _qLeft < _next }) then {
                        _next = _qLeft;
                    };
                };
            };
        } forEach allControls _display;
        _textLeft = _next;
    };
    [_textLeft, _textTop, _textH]
};

RB205_MarkerShortcut_searchEnsure = {
    params ["_display"];
    private _edit = _display displayCtrl 72836;
    if (isNull _edit) then {
        _edit = _display ctrlCreate ["RB205_MarkerShortcut_SearchEdit", 72836];
        if (!isNull _edit) then {
            _edit ctrlSetTooltip (localize "STR_shadow_marker_search" + " - " + localize "STR_shadow_marker_searchHint");
            _edit ctrlAddEventHandler ["SetFocus", {
                params ["_ctrl"];
                private _parent = ctrlParent _ctrl;
                _parent setVariable ["RB205_MarkerShortcut_searchOpen", true];
                _parent setVariable ["RB205_MarkerShortcut_searchHideAt", -1];
            }];
            _edit ctrlAddEventHandler ["KillFocus", {
                params ["_ctrl"];
                private _parent = ctrlParent _ctrl;
                _parent setVariable ["RB205_MarkerShortcut_searchHideAt", diag_tickTime + 0.25];
            }];
            _edit ctrlAddEventHandler ["KeyDown", {
                params ["_ctrl", "_key"];
                if (_key == 1) then {
                    _ctrl ctrlSetText "";
                    private _parent = ctrlParent _ctrl;
                    _parent setVariable ["RB205_MarkerShortcut_searchOpen", false];
                    _parent setVariable ["RB205_MarkerShortcut_searchHideAt", -1];
                    private _map = [_parent] call RB205_MarkerShortcut_searchMap;
                    if (!isNull _map) then { ctrlSetFocus _map; };
                    true
                } else {
                    if (_key in [28, 156]) then {
                        private _parent = ctrlParent _ctrl;
                        private _list = _parent displayCtrl 72837;
                        private _idx = lbCurSel _list;
                        if (_idx < 0 && { lbSize _list > 0 }) then { _idx = 0; };
                        [_list, _idx] call RB205_MarkerShortcut_searchGo;
                        true
                    } else {
                        private _parent = ctrlParent _ctrl;
                        _parent setVariable ["RB205_MarkerShortcut_searchOpen", true];
                        _parent setVariable ["RB205_MarkerShortcut_searchHideAt", -1];
                        false
                    };
                };
            }];
        };
    };

    private _list = _display displayCtrl 72837;
    if (isNull _list) then {
        _list = _display ctrlCreate ["RB205_MarkerShortcut_SearchList", 72837];
        if (!isNull _list) then {
            _list ctrlShow false;
            _list ctrlAddEventHandler ["SetFocus", {
                params ["_ctrl"];
                private _parent = ctrlParent _ctrl;
                _parent setVariable ["RB205_MarkerShortcut_searchOpen", true];
                _parent setVariable ["RB205_MarkerShortcut_searchHideAt", -1];
            }];
            _list ctrlAddEventHandler ["KillFocus", {
                params ["_ctrl"];
                (ctrlParent _ctrl) setVariable ["RB205_MarkerShortcut_searchHideAt", diag_tickTime + 0.2];
            }];
            _list ctrlAddEventHandler ["MouseButtonDown", {
                params ["_ctrl"];
                private _parent = ctrlParent _ctrl;
                _parent setVariable ["RB205_MarkerShortcut_searchOpen", true];
                _parent setVariable ["RB205_MarkerShortcut_searchHideAt", -1];
            }];
            _list ctrlAddEventHandler ["LBSelChanged", {
                params ["_ctrl", "_idx"];
                [_ctrl, _idx] call RB205_MarkerShortcut_searchGo;
            }];
        };
    };
    [_edit, _list]
};

RB205_MarkerShortcut_searchFill = {
    params ["_display", "_edit", "_list"];
    private _hideAt = _display getVariable ["RB205_MarkerShortcut_searchHideAt", -1];
    if (_hideAt > 0 && { diag_tickTime > _hideAt }) then {
        _display setVariable ["RB205_MarkerShortcut_searchOpen", false];
        _display setVariable ["RB205_MarkerShortcut_searchHideAt", -1];
    };

    private _open = _display getVariable ["RB205_MarkerShortcut_searchOpen", false];
    if (!_open) exitWith {
        _list ctrlShow false;
        0
    };

    private _query = toLower ctrlText _edit;
    while { _query find " " == 0 } do { _query = _query select [1]; };
    while { count _query > 0 && { _query select [count _query - 1, 1] == " " } } do {
        _query = _query select [0, count _query - 1];
    };

    private _items = [];
    {
        private _text = [_x] call RB205_MarkerShortcut_searchLabel;
        if (_text != "" && { [_x] call RB205_MarkerShortcut_searchOnMap }) then {
            if (_query isEqualTo "" || { (toLower _text) find _query >= 0 }) then {
                _items pushBack [_x, _text];
            };
        };
    } forEach allMapMarkers;

    private _sorted = _items apply {
        _x params ["_marker", "_text"];
        [
            format ["%1|%2", [_text] call RB205_MarkerShortcut_searchRank, toLower _text],
            _marker,
            _text
        ]
    };
    _sorted sort true;
    _sorted = _sorted apply { [_x select 1, _x select 2] };

    private _parts = _sorted apply { (_x select 0) + "=" + (_x select 1) };
    private _sig = _query + "#" + (_parts joinString "|");
    if (_sig != _list getVariable ["RB205_MarkerShortcut_sig", ""]) then {
        _list setVariable ["RB205_MarkerShortcut_filling", true];
        lbClear _list;
        {
            _x params ["_marker", "_text"];
            private _i = _list lbAdd _text;
            private _type = markerType _marker;
            private _icon = getText (configFile >> "CfgMarkers" >> _type >> "icon");
            if (_icon != "") then {
                _list lbSetPicture [_i, _icon];
            };
            _list lbSetData [_i, _marker];
            _list lbSetTooltip [_i, _text];
        } forEach _sorted;
        _list setVariable ["RB205_MarkerShortcut_sig", _sig];
        _list setVariable ["RB205_MarkerShortcut_filling", false];
    };
    lbSize _list
};

RB205_MarkerShortcut_searchPlace = {
    params ["_display"];
    private _anchor = [_display] call RB205_MarkerShortcut_searchAnchor;
    if (_anchor isEqualTo []) exitWith {};
    (_anchor) params ["_textLeft", "_textTop", "_textH"];

    ([_display] call RB205_MarkerShortcut_searchEnsure) params ["_edit", "_list"];
    if (isNull _edit || { isNull _list }) exitWith {};

    private _h = _textH;
    if (_h < 0.026) then { _h = 0.026; };
    if (_h > 0.04) then { _h = 0.04; };
    private _top = _textTop + (_textH - _h) / 2;
    private _right = _textLeft - 0.008;
    private _w = 0.18;
    private _left = _right - _w;
    private _minLeft = safeZoneX + safeZoneW * 0.28;
    if (_left < _minLeft) then {
        _left = _minLeft;
        _w = (_right - _left) max 0.08;
    };

    private _cur = ctrlPosition _edit;
    if ((abs((_cur select 0) - _left) > 0.001) || { abs((_cur select 1) - _top) > 0.001 } || { abs((_cur select 2) - _w) > 0.001 } || { abs((_cur select 3) - _h) > 0.001 }) then {
        _edit ctrlSetPosition [_left, _top, _w, _h];
        _edit ctrlCommit 0;
    };

    private _rows = [_display, _edit, _list] call RB205_MarkerShortcut_searchFill;
    if (_rows <= 0) exitWith {
        _list ctrlShow false;
    };

    private _rowH = getNumber (configFile >> "RB205_MarkerShortcut_SearchList" >> "rowHeight");
    if (_rowH <= 0) then { _rowH = 0.04; };
    private _listH = (_rows min 5) * _rowH + (if (_rows <= 5) then { 0.006 } else { 0 });
    private _listY = _top + _h + 0.002;
    private _listCur = ctrlPosition _list;
    if ((abs((_listCur select 0) - _left) > 0.001) || { abs((_listCur select 1) - _listY) > 0.001 } || { abs((_listCur select 2) - _w) > 0.001 } || { abs((_listCur select 3) - _listH) > 0.001 }) then {
        _list ctrlSetPosition [_left, _listY, _w, _listH];
        _list ctrlCommit 0;
    };
    if (!ctrlShown _list) then { _list ctrlShow true; };
};

RB205_MarkerShortcut_pfhDialog = addMissionEventHandler ["EachFrame", {
    private _dialog = findDisplay 54;
    if (isNull _dialog) exitWith {};
    if (call RB205_MarkerShortcut_enabled) then {
        [_dialog] call RB205_MarkerShortcut_applyDialog;
    };
    if (call RB205_MarkerShortcut_namesEnabled) then {
        [_dialog] call RB205_MarkerShortcut_namesUpdate;
    } else {
        [_dialog, false] call RB205_MarkerShortcut_namesShow;
    };
}];

RB205_MarkerShortcut_pfh = addMissionEventHandler ["EachFrame", {
    private _enabled = call RB205_MarkerShortcut_enabled;
    {
        private _display = findDisplay _x;
        if (!isNull _display) then {
            private _btn = _display displayCtrl 72810;
            if (_enabled) then {
                if (isNull _btn) then {
                    [_display] call RB205_MarkerShortcut_addButton;
                };
                [_display] call RB205_MarkerShortcut_searchPlace;
            } else {
                if (!isNull _btn) then { ctrlDelete _btn; };
                private _searchEdit = _display displayCtrl 72836;
                if (!isNull _searchEdit) then { ctrlDelete _searchEdit; };
                private _searchList = _display displayCtrl 72837;
                if (!isNull _searchList) then { ctrlDelete _searchList; };
                if (_display getVariable ["RB205_MarkerShortcut_uiopen", false]) then {
                    [_display] call RB205_MarkerShortcut_closeUi;
                };
            };
        };
    } forEach [12, 37, 52, 53];
}];
