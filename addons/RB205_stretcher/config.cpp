// RB205_stretcher
// Basiert auf "RR Stretcher Mod" (Comunista_CZ, ASmallDinosaur, vurtual, Rismarck).
// Sichtbares Modell: 3AS_Medical_Stretcher aus "3AS Terrains (Beta)", per Proxy in stretcher.p3d eingebunden.

class CfgPatches
{
	class RB205_stretcher
	{
		name = "205th Recon Battalion - Stretcher";
		author = "205th Recon Battalion";
		requiredAddons[] =
		{
			"cba_common",
			"cba_xeh",
			"ace_common",
			"ace_interact_menu",
			"ace_interaction",
			"ace_dragging",
			"3AS_stretcher"
		};
		skipWhenMissingDependencies = 1;
		requiredVersion = 2.02; // compileScript
		units[] =
		{
			"RB205_Stretcher",
			"RB205_Stretcher_Bag"
		};
		weapons[] =
		{
			"RB205_Stretcher_Item"
		};
	};
};

class Extended_PreInit_EventHandlers
{
	class RB205_stretcher
	{
		init = "call compileScript ['\RB205_stretcher\functions.sqf']";
	};
};

class Extended_PostInit_EventHandlers
{
	class RB205_stretcher
	{
		init = "['CBA_settingsInitialized', {[] spawn compileScript ['\RB205_stretcher\init.sqf']}] call CBA_fnc_addEventHandler;";
	};
};

// Ersetzt die eigene "class EventHandlers" des Originals, die CBA XEH auf der Klasse ausgehebelt hat.
class Extended_Init_EventHandlers
{
	class RB205_Stretcher
	{
		class RB205_stretcher_dragging
		{
			init = "[_this select 0] call ace_dragging_fnc_initObject;";
		};
	};
};

class CfgMovesBasic
{
	class ManActions
	{
		rb205_stretcher_patient = "rb205_stretcher_patient";
		rb205_stretcher_medic = "rb205_stretcher_medic";
		rb205_stretcher_front[] = {"rb205_stretcher_front", "Gesture"};
		rb205_stretcher_rear[] = {"rb205_stretcher_rear", "Gesture"};
	};
};

class CfgGesturesMale
{
	skeletonName = "OFP2_ManSkeleton";
	class Default {};
	class States
	{
		class GestureNo;
		class rb205_stretcher_front: GestureNo
		{
			file = "RB205_stretcher\anim\front.rtm";
			speed = 1.5;
			mask = "rb205_stretcher";
			looped = 1;
			interpolationSpeed = 3;
			leftHandIKCurve[] = {1};
			rightHandIKCurve[] = {1};
		};
		class rb205_stretcher_rear: rb205_stretcher_front
		{
			file = "RB205_stretcher\anim\rear.rtm";
		};
	};
	class BlendAnims
	{
		rb205_stretcher[] =
		{
			"head", 1, "neck1", 1, "neck", 1,
			"LeftShoulder", 1, "LeftArm", 1, "LeftArmRoll", 1, "LeftForeArm", 1, "LeftForeArmRoll", 1, "LeftHand", 1,
			"LeftHandRing", 1, "LeftHandPinky1", 1, "LeftHandPinky2", 1, "LeftHandPinky3", 1,
			"LeftHandRing1", 1, "LeftHandRing2", 1, "LeftHandRing3", 1,
			"LeftHandMiddle1", 1, "LeftHandMiddle2", 1, "LeftHandMiddle3", 1,
			"LeftHandIndex1", 1, "LeftHandIndex2", 1, "LeftHandIndex3", 1,
			"LeftHandThumb1", 1, "LeftHandThumb2", 1, "LeftHandThumb3", 1,
			"RightShoulder", 1, "RightArm", 1, "RightArmRoll", 1, "RightForeArm", 1, "RightForeArmRoll", 1, "RightHand", 1,
			"RightHandRing", 1, "RightHandPinky1", 1, "RightHandPinky2", 1, "RightHandPinky3", 1,
			"RightHandRing1", 1, "RightHandRing2", 1, "RightHandRing3", 1,
			"RightHandMiddle1", 1, "RightHandMiddle2", 1, "RightHandMiddle3", 1,
			"RightHandIndex1", 1, "RightHandIndex2", 1, "RightHandIndex3", 1,
			"RightHandThumb1", 1, "RightHandThumb2", 1, "RightHandThumb3", 1,
			"Spine", 1, "Spine1", 1, "Spine2", 1, "Spine3", 1,
			"pelvis", "MaskStart"
		};
	};
};

class CfgMovesMaleSdr: CfgMovesBasic
{
	class States
	{
		class Crew;
		class rb205_stretcher_patient: Crew
		{
			file = "RB205_stretcher\anim\TH014stretcherE.rtm";
			interpolateTo[] = {};
			leftHandIKCurve[] = {};
			rightHandIKCurve[] = {};
		};
		class rb205_stretcher_medic: rb205_stretcher_patient
		{
			file = "a3\anims_f_epa\data\anim\sdr\cts\custom\a_m01\acts_treatingwounded01.rtm";
			interpolateTo[] = {"Unconscious", 0.02};
			speed = 0.1887;
		};
	};
};

class CfgVehicles
{
	class Tank_F;
	class RB205_Stretcher: Tank_F
	{
		author = "205th Recon Battalion";
		displayName = "$STR_RB205_Stretcher_Name";
		model = "\RB205_stretcher\stretcher.p3d";
		scope = 2;
		scopeCurator = 2;
		side = 3;
		faction = "CIV_F";
		crew = "C_man_1";
		editorForceEmpty = 1;
		editorSubcategory = "edSubcat_Storage";
		vehicleClass = "static";
		icon = "iconObject_1x1";
		nameSound = "veh_static_s";
		unitInfoType = "RscUnitInfoStatic";

		simulation = "tankX";
		hasDriver = 0;
		numberPhysicalWheels = 0;
		fuelCapacity = 0;
		fuelExplosionPower = 0;
		explosionEffect = "";
		destrType = "destructDefault";
		armor = 20;
		accuracy = 0.001;
		camouflage = 10;
		irTarget = 0;
		allowTabLock = 0;
		explosionShielding = 0;
		crewVulnerable = 1;
		crewExplosionProtection = 0;

		// Cargo: Sitz 0 = Patient (liegend), Sitz 1 = Medic (kniend)
		transportSoldier = 2;
		cargoAction[] = {"rb205_stretcher_patient", "rb205_stretcher_medic"};
		memoryPointsGetInCargo = "pos cargo";
		memoryPointsGetInCargoDir = "pos cargo dir";
		hideWeaponsCargo = 1;
		ejectDeadCargo = 0;
		hideProxyInCombat = 0;

		maximumLoad = 0;
		transportMaxBackpacks = 0;
		transportMaxMagazines = 64;
		slingLoadCargoMemoryPoints[] =
		{
			"SlingLoadCargo1",
			"SlingLoadCargo2",
			"SlingLoadCargo3",
			"SlingLoadCargo4"
		};

		TFAR_hasIntercom = 0;
		tf_isolatedAmount = 0;
		ace_cargo_canLoad = 0;
		ace_cargo_hasCargo = 0;
		ace_cookoff_probability = 0;
		ace_medical_treatment_patientSeats[] = {0}; // ACE legt Patienten direkt auf den Patientensitz
		ace_medical_treatment_patientReverseFill = 0;
		ace_dragging_canDrag = 1;
		ace_dragging_canCarry = 1;
		ace_dragging_dragPosition[] = {0, 1.7, 0};
		ace_dragging_carryPosition[] = {0, 1.7, 0};
		ace_dragging_dragDirection = 0;
		ace_dragging_carryDirection = 0;

		class VehicleTransport
		{
			class Cargo
			{
				parachuteClass = "B_Parachute_02_F";
				parachuteHeightLimit = 5;
				canBeTransported = 1;
				dimensions[] = {"VTV_Cargo_Base", "VTV_Cargo_Corner"};
			};
		};
		class Damage
		{
			tex[] = {};
			mat[] = {};
		};
		class Turrets {};
		class AnimationSources {};
		class DestructionEffects {};
	};

	class Weapon_Bag_Base;
	class RB205_Stretcher_Bag: Weapon_Bag_Base
	{
		author = "205th Recon Battalion";
		scope = 2;
		scopeCurator = 2;
		displayName = "$STR_RB205_Stretcher_BagName";
		picture = "\RB205_stretcher\gui\stretcher.paa";
		editorCategory = "EdCat_Equipment";
		editorSubcategory = "EdSubcat_DismantledWeapons";
		mass = 60;
		class assembleInfo
		{
			displayName = "$STR_RB205_Stretcher_Name";
			assembleTo = "RB205_Stretcher";
			base = "";
			primary = 1;
			dissasembleTo[] = {};
		};
	};

	class Man;
	class CAManBase: Man
	{
		class ACE_SelfActions
		{
			class ACE_Equipment
			{
				class RB205_stretcher_deploy
				{
					displayName = "$STR_RB205_Stretcher_Unfold";
					icon = "\RB205_stretcher\gui\deploy.paa";
					condition = "[ACE_player] call RB205_fnc_stretcher_canDeploy";
					statement = "[ACE_player] call RB205_fnc_stretcher_deploy";
				};
			};
		};
	};
};

class CfgWeapons
{
	class CBA_MiscItem;
	class CBA_MiscItem_ItemInfo;
	class RB205_Stretcher_Item: CBA_MiscItem
	{
		author = "205th Recon Battalion";
		scope = 2;
		displayName = "$STR_RB205_Stretcher_ItemName";
		descriptionShort = "$STR_RB205_Stretcher_ItemDesc";
		picture = "\RB205_stretcher\gui\stretcher.paa";
		model = "\RB205_stretcher\stretcher_item.p3d";
		class ItemInfo: CBA_MiscItem_ItemInfo
		{
			mass = 10;
		};
	};
};
