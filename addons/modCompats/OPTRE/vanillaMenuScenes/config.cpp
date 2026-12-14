class CfgPatches
{
	class modCompats_OPTRE_vanillaMenuScenes
	{
		requiredAddons[] =
		{
			"OPTRE_Core"
		};
		skipWhenMissingDependencies = 1;
		requiredVersion = 1.0;
		author = "205th Recon Battalion";
		units[] = {};
	};
};

// Die OPTRE-Hauptmenue-Szenen auf VR und Stratis spawnen Helikopter, deren HitPoints-Configs im Modset
// fehlerhaft sind. Die Fehlermeldungen blockieren das RB205-Hauptmenue, deshalb laufen dort wieder die
// Vanilla-Szenen (nur ein Soldat). Altis und Tanoa behalten die fehlerfreien OPTRE-Szenen.
class CfgWorlds
{
	class CAWorld;
	class Stratis: CAWorld
	{
		cutscenes[] = {"Stratis_intro1"};
	};
	class VR: CAWorld
	{
		cutscenes[] = {"Map_VR_anim01"};
	};
};
