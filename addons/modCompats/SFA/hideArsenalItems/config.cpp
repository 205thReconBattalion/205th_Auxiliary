class CfgPatches
{
	class modCompats_SFA_hideArsenalItems
	{
		requiredAddons[] =
		{
			"SFA_Boosts"
		};
        skipWhenMissingDependencies = 1;
		requiredVersion = 1.0;
        author = "205th Recon Battalion";
		units[] = {};
	};
};

class CfgWeapons
{
	class ACE_ItemCore;

	class SFA_AdvancedKoltoStim: ACE_ItemCore {
		ace_arsenal_hide = 1;
		ACE_isMedicalItem = 0;
	};
	class SFA_AdvancedReflexStim: ACE_ItemCore {
		ace_arsenal_hide = 1;
		ACE_isMedicalItem = 0;
	};
	class SFA_EnergizedKoltoStim: ACE_ItemCore {
		ace_arsenal_hide = 1;
		ACE_isMedicalItem = 0;
	};
};