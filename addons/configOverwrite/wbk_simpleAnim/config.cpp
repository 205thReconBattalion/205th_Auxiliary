class CfgPatches
{
	class configOverwrite_wbk_simpleAnim
	{
		requiredAddons[] =
		{
			"WBK_Lovchy_Animations"
		};
        skipWhenMissingDependencies = 1;
		requiredVersion = 1.0;
        author = "205th Recon Battalion";
		units[] = {};
	};
};

class Extended_PostInit_EventHandlers
{
    class RB205_wbk_simpleAnim_PostInit
    {
        init = "call compile preprocessFileLineNumbers '\configOverwrite\wbk_simpleAnim\XEH_postInit.sqf'";
    };
};