class CfgPatches {
    class RB205_MarkerShortcut {
        name = "$STR_shadow_marker_mod";
        author = "Only_a_Shadow";
        units[] = {};
        weapons[] = {};
        requiredVersion = 2.06;
        requiredAddons[] = {"cba_main", "ace_markers"};
        version = "1.0.0";
        versionStr = "1.0.0";
        versionAr[] = {1, 0, 0};
    };
};

class RscActiveText;
class RscButton;
class RscCombo;
class RscEdit;
class RscText;
class RscListBox;
class RscListNBox;
class RscTitle;

class RB205_MarkerShortcut_Hit: RscButton {
    style = 0;
    shadow = 0;
    font = "RobotoCondensed";
    sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 1)";
    period = 0;
    periodFocus = 0;
    periodOver = 0;
    borderSize = 0;
    colorBorder[] = {0, 0, 0, 0};
    colorShadow[] = {0, 0, 0, 0};
    colorDisabled[] = {1, 1, 1, 1};
    offsetX = 0;
    offsetY = 0;
    offsetPressedX = 0;
    offsetPressedY = 0;
    soundEnter[] = {"", 0, 1};
    soundPush[] = {"", 0, 1};
    soundClick[] = {"", 0, 1};
    soundEscape[] = {"", 0, 1};
};
class RB205_MarkerShortcut_Panel: RscText {
    text = "";
    shadow = 0;
    colorText[] = {0, 0, 0, 0};
    colorBackground[] = {0.07, 0.07, 0.07, 0.96};
};
class RB205_MarkerShortcut_Catch: RB205_MarkerShortcut_Hit {
    text = "";
    colorText[] = {0, 0, 0, 0};
    colorBackground[] = {0.07, 0.07, 0.07, 0.96};
    colorBackgroundActive[] = {0.07, 0.07, 0.07, 0.96};
    colorBackgroundDisabled[] = {0.07, 0.07, 0.07, 0.96};
    colorFocused[] = {0.07, 0.07, 0.07, 0.96};
};
class RB205_MarkerShortcut_Title: RB205_MarkerShortcut_Hit {
    shadow = 1;
    colorText[] = {1, 1, 1, 1};
    colorBackground[] = {0.55, 0.38, 0.05, 1};
    colorBackgroundActive[] = {0.55, 0.38, 0.05, 1};
    colorBackgroundDisabled[] = {0.55, 0.38, 0.05, 1};
    colorFocused[] = {0.55, 0.38, 0.05, 1};
};
class RB205_MarkerShortcut_Label: RB205_MarkerShortcut_Hit {
    shadow = 1;
    colorText[] = {1, 1, 1, 1};
    colorBackground[] = {0, 0, 0, 0};
    colorBackgroundActive[] = {0, 0, 0, 0};
    colorBackgroundDisabled[] = {0, 0, 0, 0};
    colorFocused[] = {0.07, 0.07, 0.07, 0.96};
};

class RB205_MarkerShortcut_Channel: RscCombo {
    rowHeight = 0.04;
    wholeHeight = 0.04;
};
class RB205_MarkerShortcut_Channel_2: RB205_MarkerShortcut_Channel { wholeHeight = 0.08; };
class RB205_MarkerShortcut_Channel_3: RB205_MarkerShortcut_Channel { wholeHeight = 0.12; };
class RB205_MarkerShortcut_Channel_4: RB205_MarkerShortcut_Channel { wholeHeight = 0.16; };
class RB205_MarkerShortcut_Channel_5: RB205_MarkerShortcut_Channel { wholeHeight = 0.20; };
class RB205_MarkerShortcut_Channel_6: RB205_MarkerShortcut_Channel { wholeHeight = 0.24; };
class RB205_MarkerShortcut_Channel_7: RB205_MarkerShortcut_Channel { wholeHeight = 0.28; };
class RB205_MarkerShortcut_Channel_8: RB205_MarkerShortcut_Channel { wholeHeight = 0.32; };
class RB205_MarkerShortcut_Channel_9: RB205_MarkerShortcut_Channel { wholeHeight = 0.36; };
class RB205_MarkerShortcut_Channel_10: RB205_MarkerShortcut_Channel { wholeHeight = 0.40; };

class RB205_MarkerShortcut_NameTitle: RscTitle {
    colorBackground[] = {0.77, 0.51, 0.08, 1};
    colorText[] = {1, 1, 1, 1};
    shadow = 0;
};
class RB205_MarkerShortcut_NameList: RscListBox {
    colorBackground[] = {0, 0, 0, 0};
    colorSelect[] = {1, 1, 1, 1};
    colorSelect2[] = {1, 1, 1, 1};
    colorSelectBackground[] = {1, 1, 1, 0.15};
    colorSelectBackground2[] = {1, 1, 1, 0.15};
    colorText[] = {1, 1, 1, 1};
    colorDisabled[] = {1, 1, 1, 0.25};
    colorShadow[] = {0, 0, 0, 0};
    shadow = 1;
    period = 0;
};

class RB205_MarkerShortcut_List: RscListNBox {
    w = 0.68;
    h = 0.28;
};

class RB205_MarkerShortcut_IconButton: RscActiveText {
    style = 0x30 + 0x800;
    shadow = 0;
    text = "\RB205_MarkerShortcut\data\marker.paa";
    color[] = {1, 1, 1, 1};
    colorText[] = {1, 1, 1, 1};
    colorActive[] = {1, 1, 1, 1};
    colorFocused[] = {1, 1, 1, 1};
    colorBackground[] = {0, 0, 0, 0};
    colorBackgroundActive[] = {0, 0, 0, 0};
    colorDisabled[] = {1, 1, 1, 0.25};
    period = 0;
};

class RB205_MarkerShortcut_SearchEdit: RscEdit {
    sizeEx = "0.65 * ((((safezoneW / safezoneH) min 1.2) / 1.2) / 25)";
    colorBackground[] = {0.05, 0.05, 0.05, 0.9};
    colorText[] = {1, 1, 1, 1};
    shadow = 0;
};

class RB205_MarkerShortcut_SearchList: RscListBox {
    rowHeight = 0.04;
    sizeEx = "0.75 * ((((safezoneW / safezoneH) min 1.2) / 1.2) / 25)";
    colorBackground[] = {0.05, 0.05, 0.05, 0.95};
    colorSelect[] = {1, 1, 1, 1};
    colorSelect2[] = {1, 1, 1, 1};
    colorSelectBackground[] = {1, 1, 1, 0.2};
    colorSelectBackground2[] = {1, 1, 1, 0.2};
    colorText[] = {1, 1, 1, 1};
    period = 0;
    shadow = 1;
};

class Extended_PreInit_EventHandlers {
    class RB205_MarkerShortcut {
        init = "call compile preprocessFileLineNumbers '\RB205_MarkerShortcut\XEH_preInit.sqf'";
    };
};

class Extended_PostInit_EventHandlers {
    class RB205_MarkerShortcut {
        init = "call compile preprocessFileLineNumbers '\RB205_MarkerShortcut\XEH_postInit.sqf'";
    };
};
