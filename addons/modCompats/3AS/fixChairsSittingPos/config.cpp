class CfgPatches
{
	class modCompats_3AS_fixChairsSittingPos
	{
		requiredAddons[] =
		{
			"3AS_Prop_Furniture" // 3AS Terrains: 3AS_Props.pbo\Furniture
		};
        skipWhenMissingDependencies = 1;
		requiredVersion = 1.0;
        author = "205th Recon Battalion";
		units[] = {};
	};
};

/*
	ACE sitting values for 3AS furniture.

	Coordinates are model space [x (right), y (forward), z (up)] relative to the model center.
	sitPosition is where the unit's FEET (unit origin) are placed, the ACE sit animations expect
	the seat surface about 0.45 - 0.55 m above that point.
	sitDirection 180 = unit faces model -Y, 90 = unit faces model +X.

	Values derived from the binarized models (3AS_Props.pbo) and calibrated against ACE's own
	values for vanilla chairs:
	- Objects WITHOUT roadway LOD (chairs, stool, corner couch): z = floor height.
	- Objects WITH roadway LOD (single/double/triple couch): z ~1 m below the walkable seat surface
	  (same approach as ACE uses for Land_Bench_F / Land_RattanChair_01_F), otherwise the engine
	  puts the unit on top of the seat. The unit then snaps up to the floor.
	- y: max. ~0.22 m in front of the backrest and max. ~0.35 m behind the seat front edge
	  (deep seats otherwise push the lower legs through the cushion).

	Child classes (_blue, _orange) inherit these values.
*/

class CfgVehicles
{
	class ThingX;

	// ---------------------------------------------------------------- chairs (no roadway)

	// floor -0.58 | seat top -0.12 | seat front -0.33 | backrest +0.17
	class 3AS_chair_s: ThingX
	{
		acex_sitting_sitDirection = 180;
		acex_sitting_sitPosition[] = {0, -0.05, -0.6};
		acex_sitting_interactPosition[] = {0, -0.1, 0.2};
	};

	// same frame as 3AS_chair_s, plus armrests
	class 3AS_chair_sr: ThingX
	{
		acex_sitting_sitDirection = 180;
		acex_sitting_sitPosition[] = {0, -0.05, -0.6};
		acex_sitting_interactPosition[] = {0, -0.1, 0.2};
	};

	// floor -0.65 | bucket seat -0.30 (rim -0.20) | seat front -0.40 | backrest +0.20
	class 3AS_chair_t: ThingX
	{
		acex_sitting_sitDirection = 180;
		acex_sitting_sitPosition[] = {0, -0.05, -0.7};
		acex_sitting_interactPosition[] = {0, -0.1, 0.05};
	};

	// floor -0.28 | seat top +0.27 | round seat, radius 0.21 | no backrest
	class 3AS_stool: ThingX
	{
		acex_sitting_sitDirection = 180;
		acex_sitting_sitPosition[] = {0, -0.1, -0.3};
		acex_sitting_interactPosition[] = {0, 0, 0.55};
	};

	// ---------------------------------------------------------------- couches (with roadway LOD)
	// floor -0.86 | seat top (roadway) -0.26 | seat front -0.45 | backrest +0.30

	class 3AS_couch_single: ThingX
	{
		acex_sitting_sitDirection = 180;
		acex_sitting_sitPosition[] = {0, -0.1, -1.3};
		acex_sitting_interactPosition[] = {0, -0.1, 0.05};
	};

	// original config had broken arrays -> no interaction at all
	class 3AS_couch_triple: ThingX
	{
		acex_sitting_sitDirection = 180;
		acex_sitting_sitPosition[] =
		{
			{-1.02, -0.1, -1.3},
			{0,     -0.1, -1.3},
			{1.02,  -0.1, -1.3}
		};
		acex_sitting_interactPosition[] =
		{
			{-1.02, -0.1, 0.05},
			{0,     -0.1, 0.05},
			{1.02,  -0.1, 0.05}
		};
	};

	// same broken arrays as the triple couch
	class 3AS_couch_double: ThingX
	{
		acex_sitting_sitDirection = 180;
		acex_sitting_sitPosition[] =
		{
			{-0.51, -0.1, -1.3},
			{0.51,  -0.1, -1.3}
		};
		acex_sitting_interactPosition[] =
		{
			{-0.51, -0.1, 0.05},
			{0.51,  -0.1, 0.05}
		};
	};

	// ---------------------------------------------------------------- corner couch (no roadway)
	// L-shape 3.06 x 3.06 m | floor -0.86 | seat top -0.26
	// back part:  backrest along +Y, seat front at y +0.61 -> seats face -Y (180)
	// left part:  backrest along -X, seat front at x -0.61 -> seats face +X (90)
	// corner seat in between, facing diagonally (135)
	class 3AS_couch_corner: ThingX
	{
		acex_sitting_sitDirection[] = {180, 180, 90, 90, 135};
		acex_sitting_sitPosition[] =
		{
			{0,     0.97, -0.86},	// back, middle
			{1.0,   0.97, -0.86},	// back, end
			{-0.97, 0,    -0.86},	// left, middle
			{-0.97, -1.0, -0.86},	// left, end
			{-0.9,  0.9,  -0.86}	// corner
		};
		acex_sitting_interactPosition[] =
		{
			{0,     0.97, 0.05},
			{1.0,   0.97, 0.05},
			{-0.97, 0,    0.05},
			{-0.97, -1.0, 0.05},
			{-0.95, 0.95, 0.05}
		};
	};
};
