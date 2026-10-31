class CfgPatches
{
	class modCompats_ACE_sprayPaint
	{
		requiredAddons[] =
		{
			"ace_tagging"
		};
        skipWhenMissingDependencies = 1;
		requiredVersion = 1.0;
        author = "205th Recon Battalion";
		units[] =
		{
			"ACE_Item_SpraypaintMagenta",
			"ACE_Item_SpraypaintCyan"
		};
		weapons[] =
		{
			"ACE_SpraypaintMagenta",
			"ACE_SpraypaintCyan"
		};
	};
};

class CfgWeapons
{
	class ACE_SpraypaintBlack;
	class ACE_SpraypaintMagenta: ACE_SpraypaintBlack
	{
		displayName = "Spray Paint (Magenta)";
		ace_tagging_textColor = "FF00FFFE"; // RRGGBBAA, used by ace_tagging_fnc_addStencilTag
		picture = "\modCompats\ACE\sprayPaint\data\itemSpraypaintMagenta.paa";
		hiddenSelectionsTextures[] = {"modCompats\ACE\sprayPaint\data\spraycanMagenta_co.paa"};
	};
	class ACE_SpraypaintCyan: ACE_SpraypaintBlack
	{
		displayName = "Spray Paint (Cyan)";
		ace_tagging_textColor = "00FFFFFE";
		picture = "\modCompats\ACE\sprayPaint\data\itemSpraypaintCyan.paa";
		hiddenSelectionsTextures[] = {"modCompats\ACE\sprayPaint\data\spraycanCyan_co.paa"};
	};
};

// Ground holders for Eden / Zeus
class CfgVehicles
{
	class ACE_Item_SpraypaintBlack;
	class ACE_Item_SpraypaintMagenta: ACE_Item_SpraypaintBlack
	{
		displayName = "Spray Paint (Magenta)";
		class TransportItems
		{
			class _xx_ACE_SpraypaintMagenta
			{
				name = "ACE_SpraypaintMagenta";
				count = 1;
			};
		};
	};
	class ACE_Item_SpraypaintCyan: ACE_Item_SpraypaintBlack
	{
		displayName = "Spray Paint (Cyan)";
		class TransportItems
		{
			class _xx_ACE_SpraypaintCyan
			{
				name = "ACE_SpraypaintCyan";
				count = 1;
			};
		};
	};

	class Box_NATO_Support_F;
	class ACE_Box_Misc: Box_NATO_Support_F
	{
		class TransportItems
		{
			class _xx_ACE_SpraypaintMagenta
			{
				name = "ACE_SpraypaintMagenta";
				count = 5;
			};
			class _xx_ACE_SpraypaintCyan
			{
				name = "ACE_SpraypaintCyan";
				count = 5;
			};
		};
	};
};

// Tags shown in the ACE self interaction (Tag >> Spray Paint (Color) >> ...) and used by Quick Tag.
// Same set as ACE: random X plus 11 symbols per color, textures in data\tags\<color>
// Written out without macros: the config.cpp is preprocessed by the game, which does not resolve ## inside nested macro arguments.
class ACE_Tags
{
	// Magenta
	class ACE_Magenta
	{
		displayName = "$STR_ACE_Tagging_x";
		requiredItem = "ACE_SpraypaintMagenta";
		textures[] = {"\modCompats\ACE\sprayPaint\data\tags\magenta\0.paa", "\modCompats\ACE\sprayPaint\data\tags\magenta\1.paa", "\modCompats\ACE\sprayPaint\data\tags\magenta\2.paa"};
		icon = "\modCompats\ACE\sprayPaint\data\tags\magenta\0.paa";
	};
	class ACE_arrow_up_magenta
	{
		displayName = "$STR_ACE_Tagging_arrow_up";
		requiredItem = "ACE_SpraypaintMagenta";
		textures[] = {"\modCompats\ACE\sprayPaint\data\tags\magenta\arrow_up.paa"};
		icon = "\modCompats\ACE\sprayPaint\data\tags\magenta\arrow_up.paa";
	};
	class ACE_arrow_down_magenta
	{
		displayName = "$STR_ACE_Tagging_arrow_down";
		requiredItem = "ACE_SpraypaintMagenta";
		textures[] = {"\modCompats\ACE\sprayPaint\data\tags\magenta\arrow_down.paa"};
		icon = "\modCompats\ACE\sprayPaint\data\tags\magenta\arrow_down.paa";
	};
	class ACE_arrow_left_magenta
	{
		displayName = "$STR_ACE_Tagging_arrow_left";
		requiredItem = "ACE_SpraypaintMagenta";
		textures[] = {"\modCompats\ACE\sprayPaint\data\tags\magenta\arrow_left.paa"};
		icon = "\modCompats\ACE\sprayPaint\data\tags\magenta\arrow_left.paa";
	};
	class ACE_arrow_right_magenta
	{
		displayName = "$STR_ACE_Tagging_arrow_right";
		requiredItem = "ACE_SpraypaintMagenta";
		textures[] = {"\modCompats\ACE\sprayPaint\data\tags\magenta\arrow_right.paa"};
		icon = "\modCompats\ACE\sprayPaint\data\tags\magenta\arrow_right.paa";
	};
	class ACE_circle_magenta
	{
		displayName = "$STR_ACE_Tagging_circle";
		requiredItem = "ACE_SpraypaintMagenta";
		textures[] = {"\modCompats\ACE\sprayPaint\data\tags\magenta\circle.paa"};
		icon = "\modCompats\ACE\sprayPaint\data\tags\magenta\circle.paa";
	};
	class ACE_cross_magenta
	{
		displayName = "$STR_ACE_Tagging_cross";
		requiredItem = "ACE_SpraypaintMagenta";
		textures[] = {"\modCompats\ACE\sprayPaint\data\tags\magenta\cross.paa"};
		icon = "\modCompats\ACE\sprayPaint\data\tags\magenta\cross.paa";
	};
	class ACE_diamond_magenta
	{
		displayName = "$STR_ACE_Tagging_diamond";
		requiredItem = "ACE_SpraypaintMagenta";
		textures[] = {"\modCompats\ACE\sprayPaint\data\tags\magenta\diamond.paa"};
		icon = "\modCompats\ACE\sprayPaint\data\tags\magenta\diamond.paa";
	};
	class ACE_square_magenta
	{
		displayName = "$STR_ACE_Tagging_square";
		requiredItem = "ACE_SpraypaintMagenta";
		textures[] = {"\modCompats\ACE\sprayPaint\data\tags\magenta\square.paa"};
		icon = "\modCompats\ACE\sprayPaint\data\tags\magenta\square.paa";
	};
	class ACE_square_filled_magenta
	{
		displayName = "$STR_ACE_Tagging_square_filled";
		requiredItem = "ACE_SpraypaintMagenta";
		textures[] = {"\modCompats\ACE\sprayPaint\data\tags\magenta\square_filled.paa"};
		icon = "\modCompats\ACE\sprayPaint\data\tags\magenta\square_filled.paa";
	};
	class ACE_triangle_magenta
	{
		displayName = "$STR_ACE_Tagging_triangle";
		requiredItem = "ACE_SpraypaintMagenta";
		textures[] = {"\modCompats\ACE\sprayPaint\data\tags\magenta\triangle.paa"};
		icon = "\modCompats\ACE\sprayPaint\data\tags\magenta\triangle.paa";
	};
	class ACE_triangle_inverted_magenta
	{
		displayName = "$STR_ACE_Tagging_triangle_inverted";
		requiredItem = "ACE_SpraypaintMagenta";
		textures[] = {"\modCompats\ACE\sprayPaint\data\tags\magenta\triangle_inverted.paa"};
		icon = "\modCompats\ACE\sprayPaint\data\tags\magenta\triangle_inverted.paa";
	};

	// Cyan
	class ACE_Cyan
	{
		displayName = "$STR_ACE_Tagging_x";
		requiredItem = "ACE_SpraypaintCyan";
		textures[] = {"\modCompats\ACE\sprayPaint\data\tags\cyan\0.paa", "\modCompats\ACE\sprayPaint\data\tags\cyan\1.paa", "\modCompats\ACE\sprayPaint\data\tags\cyan\2.paa"};
		icon = "\modCompats\ACE\sprayPaint\data\tags\cyan\0.paa";
	};
	class ACE_arrow_up_cyan
	{
		displayName = "$STR_ACE_Tagging_arrow_up";
		requiredItem = "ACE_SpraypaintCyan";
		textures[] = {"\modCompats\ACE\sprayPaint\data\tags\cyan\arrow_up.paa"};
		icon = "\modCompats\ACE\sprayPaint\data\tags\cyan\arrow_up.paa";
	};
	class ACE_arrow_down_cyan
	{
		displayName = "$STR_ACE_Tagging_arrow_down";
		requiredItem = "ACE_SpraypaintCyan";
		textures[] = {"\modCompats\ACE\sprayPaint\data\tags\cyan\arrow_down.paa"};
		icon = "\modCompats\ACE\sprayPaint\data\tags\cyan\arrow_down.paa";
	};
	class ACE_arrow_left_cyan
	{
		displayName = "$STR_ACE_Tagging_arrow_left";
		requiredItem = "ACE_SpraypaintCyan";
		textures[] = {"\modCompats\ACE\sprayPaint\data\tags\cyan\arrow_left.paa"};
		icon = "\modCompats\ACE\sprayPaint\data\tags\cyan\arrow_left.paa";
	};
	class ACE_arrow_right_cyan
	{
		displayName = "$STR_ACE_Tagging_arrow_right";
		requiredItem = "ACE_SpraypaintCyan";
		textures[] = {"\modCompats\ACE\sprayPaint\data\tags\cyan\arrow_right.paa"};
		icon = "\modCompats\ACE\sprayPaint\data\tags\cyan\arrow_right.paa";
	};
	class ACE_circle_cyan
	{
		displayName = "$STR_ACE_Tagging_circle";
		requiredItem = "ACE_SpraypaintCyan";
		textures[] = {"\modCompats\ACE\sprayPaint\data\tags\cyan\circle.paa"};
		icon = "\modCompats\ACE\sprayPaint\data\tags\cyan\circle.paa";
	};
	class ACE_cross_cyan
	{
		displayName = "$STR_ACE_Tagging_cross";
		requiredItem = "ACE_SpraypaintCyan";
		textures[] = {"\modCompats\ACE\sprayPaint\data\tags\cyan\cross.paa"};
		icon = "\modCompats\ACE\sprayPaint\data\tags\cyan\cross.paa";
	};
	class ACE_diamond_cyan
	{
		displayName = "$STR_ACE_Tagging_diamond";
		requiredItem = "ACE_SpraypaintCyan";
		textures[] = {"\modCompats\ACE\sprayPaint\data\tags\cyan\diamond.paa"};
		icon = "\modCompats\ACE\sprayPaint\data\tags\cyan\diamond.paa";
	};
	class ACE_square_cyan
	{
		displayName = "$STR_ACE_Tagging_square";
		requiredItem = "ACE_SpraypaintCyan";
		textures[] = {"\modCompats\ACE\sprayPaint\data\tags\cyan\square.paa"};
		icon = "\modCompats\ACE\sprayPaint\data\tags\cyan\square.paa";
	};
	class ACE_square_filled_cyan
	{
		displayName = "$STR_ACE_Tagging_square_filled";
		requiredItem = "ACE_SpraypaintCyan";
		textures[] = {"\modCompats\ACE\sprayPaint\data\tags\cyan\square_filled.paa"};
		icon = "\modCompats\ACE\sprayPaint\data\tags\cyan\square_filled.paa";
	};
	class ACE_triangle_cyan
	{
		displayName = "$STR_ACE_Tagging_triangle";
		requiredItem = "ACE_SpraypaintCyan";
		textures[] = {"\modCompats\ACE\sprayPaint\data\tags\cyan\triangle.paa"};
		icon = "\modCompats\ACE\sprayPaint\data\tags\cyan\triangle.paa";
	};
	class ACE_triangle_inverted_cyan
	{
		displayName = "$STR_ACE_Tagging_triangle_inverted";
		requiredItem = "ACE_SpraypaintCyan";
		textures[] = {"\modCompats\ACE\sprayPaint\data\tags\cyan\triangle_inverted.paa"};
		icon = "\modCompats\ACE\sprayPaint\data\tags\cyan\triangle_inverted.paa";
	};
};
