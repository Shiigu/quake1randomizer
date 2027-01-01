
// prototypes
void () W_WeaponFrame;
void() W_SetCurrentAmmo;
void() player_pain;
void() player_stand1;
void (vector org) spawn_tfog;
void (vector org, entity death_owner) spawn_tdeath;
void(float item_bits, float health_bits,
    float armor_bits, float armor_type,
    float shell_bits, float nail_bits,
    float rocket_bits, float cell_bits,
    float lava_nail_bits, float multi_rocket_bits, float plasma_bits) EncodeParms;
void(float bag_seed, float bag_index, float difficulty_level) EncodeEndlessCastleFlags;

float	modelindex_eyes, modelindex_player, modelindex_hammer;

/*
=============================================================================

				LEVEL CHANGING / INTERMISSION

=============================================================================
*/

float	intermission_running;
float	intermission_exittime;

/*QUAKED info_intermission (1 0.5 0.5) (-16 -16 -16) (16 16 16)
This is the camera point for the intermission.
Use mangle instead of angle, so you can set pitch or roll as well as yaw.  'pitch roll yaw'
*/
void() info_intermission =
{
};



void() SetChangeParms =
{    
    float item_bits, kept_items, health_bits, armor_bits, armor_type;
    float shell_bits, nail_bits, rocket_bits, cell_bits;
    float lava_nail_bits, multi_rocket_bits, plasma_bits;
	float hasLaserCannon, hasMjolnir, hasProximityGun;
 
    if (self.health <= 0)
    {
        SetNewParms ();
        parm9 = self.steam;	// Capture the Flag: keep the team of the player
        return;
    }

	hasLaserCannon = self.items & IT_LASER_CANNON;
	hasMjolnir = self.items & IT_MJOLNIR;
	hasProximityGun = self.items & IT_PROXIMITY_GUN;

	// keep only bits 2 through 7. This works on a copy: .items itself must stay untouched in case this is
	// called while the player is still playing (a save, for instance), or the Shotgun, keys and powerups would be lost
    kept_items = self.items & 126;

	if(hasLaserCannon)
		kept_items = kept_items | 128;
	if(hasMjolnir)
		kept_items = kept_items | 256;
	if(hasProximityGun)
		kept_items = kept_items | 512;

    item_bits = kept_items * 0.5;

	if (IsRemastered() && skill == 3 && !deathmatch)
		self.max_health = 50;
	else
		self.max_health = 100;

	self.gravity = 1.0;

	// cap super health
	if (self.health > self.max_health)
	self.health = self.max_health;

	if (self.health < self.max_health / 2)
	self.health = self.max_health / 2;

	if (IsRemastered() && skill == 3 && !deathmatch)
    	health_bits = floor(self.health);
	else
    	health_bits = floor(self.health - 50);
    armor_bits = floor(self.armorvalue) & 255;
    armor_type = (self.armortype > 0) + (self.armortype > 0.3)
                 + (self.armortype > 0.6);
 
    if (self.ammo_standard_shells < 25)
        shell_bits = 25;
    else
        shell_bits = floor(self.ammo_standard_shells) & 127;
    nail_bits = floor(self.ammo_standard_nails) & 255;
    rocket_bits = floor(self.ammo_standard_rockets) & 127;
    cell_bits = floor(self.ammo_standard_cells) & 127;

	// Dissolution of Eternity: only the alternate ammo is kept between levels.
	// The Lava, Multi and Plasma weapons are not, DecodeLevelParms grants them
	// again from the base weapon plus its alternate ammo.
    lava_nail_bits = floor(self.ammo_lava_nails) & 255;
    multi_rocket_bits = floor(self.ammo_multi_rockets) & 127;
    plasma_bits = floor(self.ammo_plasma) & 127;

    EncodeParms(item_bits, health_bits, armor_bits, armor_type,
                shell_bits, nail_bits, rocket_bits, cell_bits,
                lava_nail_bits, multi_rocket_bits, plasma_bits);

    parm4 = self.weapon;
	parm5 = floor(SpawnedWeapons / 2);
	parm6 = EndlessCastleMapCount;
	
	EncodeEndlessCastleFlags(EndlessCastleBagSeed, EndlessCastleBagIndex, EndlessCastleDifficultyLevel);

	parm10 = EndlessCastleSeed;
	parm11 = EndlessCastleElapsedTime;
	parm12 = EndlessCastleTotalMonsters;
	parm13 = EndlessCastleDeadMonsters;
	parm14 = EndlessCastleTotalSecrets;
	parm15 = EndlessCastleFoundSecrets;

	teamplay = cvar("teamplay");
	if (deathmatch && teamplay >= TEAM_CTF)		// nothing is carried between levels in CTF
		SetNewParms ();
	parm9 = self.steam;		// the team of the player travels between levels in parm9
};

// Thanks to Tomeof Preach of providing a refactor for parms that leaves parm4 to parm16 empty.
// https://tomeofpreach.wordpress.com/2014/12/28/sending-values-between-levels/
void(float item_bits, float health_bits,
    float armor_bits, float armor_type,
    float shell_bits, float nail_bits,
    float rocket_bits, float cell_bits,
    float lava_nail_bits, float multi_rocket_bits, float plasma_bits) EncodeParms =
{
    parm1 = armor_bits + 256 * shell_bits + 256 * 128 * nail_bits;
    parm2 = health_bits + 64 * armor_type + 256 * rocket_bits
            + 256 * 128 * cell_bits;
    parm3 = item_bits;
    parm16 = lava_nail_bits + 256 * multi_rocket_bits + 256 * 128 * plasma_bits;
}

void(float bag_seed, float bag_index, float difficulty_level) EncodeEndlessCastleFlags =
{
    parm7 = bag_seed + 65536 * bag_index;  // 16 bits for the level bag's seed + 7 bits for how many levels were taken from it
    parm8 = difficulty_level & 7;  // 3 bits for difficulty level
    // parm9 is the team of the player (Capture the Flag), it is set in SetChangeParms and SetNewParms
};

void() SetNewParms =
{
    if (deathmatch && teamplay >= TEAM_CTF)
    {
        EncodeParms(0, 50, 50, 1, 25, 0, 0, 0, 0, 0, 0);	// Capture the Flag: the Axe, the Grapple and 50 green armor
        parm4 = IT_AXE;
    }
    else
        EncodeParms(0, 50, 0, 0, 25, 0, 0, 0, 0, 0, 0);
    parm9 = -1;		// Capture the Flag: reset the current team selection
};

void() DecodeLevelParms =
{
    float bits;
    if (serverflags)
    {
        if (world.model == "maps/start.bsp")
        {
			SetNewParms ();     // take away all stuff on starting new episode
			parm5 = 0; 			// SpawnedWeapons = 0
		}
    }

	// Dissolution of Eternity: the second half starts from scratch
	if (world.model == "maps/r2m1.bsp" && !deathmatch && parm6 == 0)	// not in the Endless Castle, parm6 is its level count
	{
		SetNewParms ();     // take away all stuff on starting new episode
		parm5 = 0; 			// SpawnedWeapons = 0
	}
 
    bits = parm1 & 255;
    self.armorvalue = bits;
    parm1 = (parm1 - bits) / 256;
 
    bits = parm1 & 127;
    self.ammo_standard_shells = bits;
    parm1 = (parm1 - bits) / 128;
 
    bits = parm1 & 255;
    self.ammo_standard_nails = bits;
 
    bits = parm2 & 63;
	
	if (IsRemastered() && skill == 3 && !deathmatch)
    	self.health = bits;
	else
    	self.health = bits + 50;

	// cap super health
	if (self.health > self.max_health)
		self.health = self.max_health;
	if (self.health < self.max_health / 2)
		self.health = self.max_health / 2;

    parm2 = (parm2 - bits) / 64;
 
    bits = parm2 & 3;
    if(bits == 1)
    {
        self.armortype = 0.3;
        self.items = IT_ARMOR1;
    }
    else if (bits == 2)
    {
        self.armortype = 0.6;
        self.items = IT_ARMOR2;
    }
    else if (bits == 3)
    {
        self.armortype = 0.8;
        self.items = IT_ARMOR3;
    }
    parm2 = (parm2 - bits) / 4;
 
    bits = parm2 & 127;
    self.ammo_standard_rockets = bits;
    parm2 = (parm2 - bits) / 128;
 
    bits = parm2 & 127;
    self.ammo_standard_cells = bits;
 
    bits = (parm3 & 1023) * 2;
	if(bits & 128)
		self.items = self.items | IT_LASER_CANNON;
	if(bits & 256)
		self.items = self.items | IT_MJOLNIR;
	if(bits & 512)
		self.items = self.items | IT_PROXIMITY_GUN;
	
	bits = parm3 & 127;

    self.items = self.items | (bits * 2) | IT_SHOTGUN | IT_AXE;

	self.items2 = 0; // Armagon powerups are never kept

    self.weapon = parm4;
    // cute bug, if the grapple was selected, it still would be on level change
    if (self.weapon == ROGW_GRAPPLE && !(deathmatch && teamplay >= TEAM_CTF))
        self.weapon = IT_AXE;

    SpawnedWeapons= parm5 * 2;
	EndlessCastleMapCount = parm6;
	
	bits = parm7 & 65535;
    EndlessCastleBagSeed = bits;
    EndlessCastleBagIndex = (parm7 - bits) / 65536;

    EndlessCastleDifficultyLevel = parm8 & 7;

	EndlessCastleSeed = parm10;
	EndlessCastleElapsedTime = parm11;
	EndlessCastleTotalMonsters = parm12;
	EndlessCastleDeadMonsters = parm13;
	EndlessCastleTotalSecrets = parm14;
	EndlessCastleFoundSecrets = parm15;

	bits = parm16 & 255;
	self.ammo_lava_nails = bits;
	parm16 = (parm16 - bits) / 256;

	bits = parm16 & 127;
	self.ammo_multi_rockets = bits;
	parm16 = (parm16 - bits) / 128;

	self.ammo_plasma = parm16 & 127;

	// Dissolution of Eternity combo weapons are granted by the base weapon plus its alternate ammo
	self.rog_items = 0;
	if (self.ammo_lava_nails > 0)
	{
		if (self.items & IT_NAILGUN)
			self.rog_items = self.rog_items | RIT_LAVA_NAILGUN;
		if (self.items & IT_SUPER_NAILGUN)
			self.rog_items = self.rog_items | RIT_LAVA_SUPER_NAILGUN;
	}
	if (self.ammo_multi_rockets > 0)
	{
		if (self.items & IT_GRENADE_LAUNCHER)
			self.rog_items = self.rog_items | RIT_MULTI_GRENADE;
		if (self.items & IT_ROCKET_LAUNCHER)
			self.rog_items = self.rog_items | RIT_MULTI_ROCKET;
	}
	if (self.ammo_plasma > 0 && (self.items & IT_LIGHTNING))
		self.rog_items = self.rog_items | RIT_PLASMA_GUN;

	W_SetCurrentAmmo ();	// Reads the alternate ammo, so it has to come after parm16

	// Capture the Flag: keep the team from the previous level
	if (TeamColorIsLegal(parm9))
	{
		self.steam = parm9;
		TeamSetSkin();
	}
};




/*
============
FindIntermission

Returns the entity to view from
============
*/
entity() FindIntermission =
{
	local	entity spot;
	local	float cyc;

// look for info_intermission first
	spot = find (world, classname, "info_intermission");
	if (spot)
	{	// pick a random one
		cyc = random() * 4;
		while (cyc > 1)
		{
			spot = find (spot, classname, "info_intermission");
			if (!spot)
				spot = find (spot, classname, "info_intermission");
			cyc = cyc - 1;
		}
		return spot;
	}

// then look for the start position
	spot = find (world, classname, "info_player_start");
	if (spot)
		return spot;
	
// testinfo_player_start is only found in regioned levels
	spot = find (world, classname, "testplayerstart");
	if (spot)
		return spot;
	
	objerror ("FindIntermission: no spot");
	
	return world;
};


string nextmap;
void() GotoNextMap =
{
	if (cvar("samelevel"))	// if samelevel is set, stay on same level
		changelevel (mapname);
	else
		changelevel (nextmap);
};


void() ExitIntermission =
{
// skip any text in deathmatch or Endless Castle Mode
	if (deathmatch || EndlessCastleMapCount > 0)
	{
		GotoNextMap ();
		return;
	}
	
	intermission_exittime = time + 1;
	intermission_running = intermission_running + 1;

//
// run some text if at the end of an episode
//
	if (intermission_running == 2)
	{
		if (world.model == "maps/e1m7.bsp")
		{
			WriteByte (MSG_ALL, SVC_CDTRACK);
			WriteByte (MSG_ALL, 2);
			WriteByte (MSG_ALL, 3);
			if (!cvar("registered"))
			{
				WriteByte (MSG_ALL, SVC_FINALE);
				WriteString (MSG_ALL, "As the corpse of the monstrous entity\nChthon sinks back into the lava whence\nit rose, you grip the Rune of Earth\nMagic tightly. Now that you have\nconquered the Dimension of the Doomed,\nrealm of Earth Magic, you are ready to\ncomplete your task in the other three\nhaunted lands of Quake. Or are you? If\nyou don't register Quake, you'll never\nknow what awaits you in the Realm of\nBlack Magic, the Netherworld, and the\nElder World!");
			}
			else
			{
				WriteByte (MSG_ALL, SVC_FINALE);
				WriteString (MSG_ALL, "As the corpse of the monstrous entity\nChthon sinks back into the lava whence\nit rose, you grip the Rune of Earth\nMagic tightly. Now that you have\nconquered the Dimension of the Doomed,\nrealm of Earth Magic, you are ready to\ncomplete your task. A Rune of magic\npower lies at the end of each haunted\nland of Quake. Go forth, seek the\ntotality of the four Runes!");
			}
			return;
		}
		else if (world.model == "maps/e2m6.bsp")
		{
			WriteByte (MSG_ALL, SVC_CDTRACK);
			WriteByte (MSG_ALL, 2);
			WriteByte (MSG_ALL, 3);

			WriteByte (MSG_ALL, SVC_FINALE);
			WriteString (MSG_ALL, "The Rune of Black Magic throbs evilly in\nyour hand and whispers dark thoughts\ninto your brain. You learn the inmost\nlore of the Hell-Mother; Shub-Niggurath!\nYou now know that she is behind all the\nterrible plotting which has led to so\nmuch death and horror. But she is not\ninviolate! Armed with this Rune, you\nrealize that once all four Runes are\ncombined, the gate to Shub-Niggurath's\nPit will open, and you can face the\nWitch-Goddess herself in her frightful\notherworld cathedral.");
			return;
		}
		else if (world.model == "maps/e3m6.bsp")
		{
			WriteByte (MSG_ALL, SVC_CDTRACK);
			WriteByte (MSG_ALL, 2);
			WriteByte (MSG_ALL, 3);

			WriteByte (MSG_ALL, SVC_FINALE);
			WriteString (MSG_ALL, "The charred viscera of diabolic horrors\nbubble viscously as you seize the Rune\nof Hell Magic. Its heat scorches your\nhand, and its terrible secrets blight\nyour mind. Gathering the shreds of your\ncourage, you shake the devil's shackles\nfrom your soul, and become ever more\nhard and determined to destroy the\nhideous creatures whose mere existence\nthreatens the souls and psyches of all\nthe population of Earth.");
			return;
		}
		else if (world.model == "maps/e4m7.bsp")
		{
			WriteByte (MSG_ALL, SVC_CDTRACK);
			WriteByte (MSG_ALL, 2);
			WriteByte (MSG_ALL, 3);

			WriteByte (MSG_ALL, SVC_FINALE);
			WriteString (MSG_ALL, "Despite the awful might of the Elder\nWorld, you have achieved the Rune of\nElder Magic, capstone of all types of\narcane wisdom. Beyond good and evil,\nbeyond life and death, the Rune\npulsates, heavy with import. Patient and\npotent, the Elder Being Shub-Niggurath\nweaves her dire plans to clear off all\nlife from the Earth, and bring her own\nfoul offspring to our world! For all the\ndwellers in these nightmare dimensions\nare her descendants! Once all Runes of\nmagic power are united, the energy\nbehind them will blast open the Gateway\nto Shub-Niggurath, and you can travel\nthere to foil the Hell-Mother's plots\nin person.");
			return;
		}//HIPNOTIC
		else if (world.model == "maps/hip1m4.bsp")
		{
			WriteByte (MSG_ALL, SVC_CDTRACK);
			WriteByte (MSG_ALL, 6);
			WriteByte (MSG_ALL, 3);
			WriteByte (MSG_ALL, SVC_FINALE);
	/*
			**************************************
			Deep within the bowels of the
			Research Facility, you discover the
			passage that the followers of Quake
			have used to enter our world.
			The bastards used some type of
			gigantic teleporter to overload
			one of our own slipgates!  As long as
			this portal exists, Earth will never
			be safe from Quake's cruel minions.

			If you can find the source of the
			portal's power, you can shut it
			down--possibly forever!  With only a
			moment's consideration for your own
			safety, you re-enter the dark domain,
			knowing Hell would be a better fate
			than experiencing the reign of Quake.
	*/
			WriteString (MSG_ALL, "Deep within the bowels of the\nResearch Facility, you discover the\npassage that the followers of Quake\nhave used to enter our world.\nThe bastards used some type of\ngigantic teleporter to overload\none of our own slipgates!  As long as\nthis portal exists, Earth will never\nbe safe from Quake's cruel minions." );
			//WriteString (MSG_ALL, "If you can find the source of the\nportal's power, you can shut it\ndown--possibly forever!  With only a\nmoment's consideration for your own\nsafety, you re-enter the dark domain,\nknowing Hell would be a better fate\nthan experiencing the reign of Quake." );
			return;
		}
		else if (world.model == "maps/hip2m5.bsp")
			{
	/*
			**************************************
			After destroying the power generator,
			you pass beyond the gate of Mortum's
			Keep.  A wave of nausea suddenly flows
			over you and you find yourself cast
			out into a liquid void.  You float
			lifelessly, yet aware, in a lavender
			sea of energy.

			After what seems like an eternity,
			you feel the presence of a diabolical
			intelligence.  You are held helpless
			for a moment as your mind is open to
			that of Armagon--Quake's General and
			master of this realm.  Recognizing
			you as the one who foiled his
			attempt to conquer Earth, a hellish
			howl fills your mind and blots out
			all consciousness.  When you awake,
			you find yourself on the shores of
			reality, but in a time and place
			unknown to you.
	*/
			WriteByte (MSG_ALL, SVC_CDTRACK);
			WriteByte (MSG_ALL, 6);
			WriteByte (MSG_ALL, 3);

			WriteByte (MSG_ALL, SVC_FINALE);
			WriteString (MSG_ALL, "After destroying the power generator,\nyou pass beyond the gate of Mortum's\nKeep.  A wave of nausea suddenly flows\nover you and you find yourself cast\nout into a liquid void.  You float\nlifelessly, yet aware, in a lavender\nsea of energy." );
			//WriteString (MSG_ALL, "After what seems like an eternity,\nyou feel the presence of a diabolical\nintelligence.  You are held helpless\nfor a moment as your mind is open to\nthat of Armagon--Quake's General and\nmaster of this realm.  Recognizing\nyou as the one who foiled his\nattempts to conquer Earth, a hellish\nhowl fills your mind and blots out\nall consciousness.  When you awake,\nyou find yourself on the shores of\nreality, but in a time and place\nunknown to you." );
			return;
		}
		else if (world.model == "maps/hipend.bsp")
		{
	/*
			**************************************
			After the last echoes of Armagon's
			death yell fade away, you breathe a
			heavy sigh of relief.  With the loss
			of his magic, Armagon's fortress
			begins to collapse.  The rift he
			created to send his grisly troops
			through time slowly closes and seals
			itself forever.  In the chaos that
			ensues, a wall collapses, revealing
			one remaining time portal.  With your
			chances to escape rapidly growing
			slim, you race for the portal,
			mindless of your destination.  In a
			flash of light, you find yourself
			back at Command HQ, safe and sound.

			Congratulations!  You are victorious!
			The minions of Quake have once again
			fallen before your mighty hand.
			Is this the last you will see of
			Quake's hellions?

			Only time will tell...
	*/
			WriteByte (MSG_ALL, SVC_CDTRACK);
			WriteByte (MSG_ALL, 2);
			WriteByte (MSG_ALL, 3);

			WriteByte (MSG_ALL, SVC_FINALE);
			WriteString (MSG_ALL, "After the last echoes of Armagon's\ndeath yell fade away, you breathe a\nheavy sigh of relief.  With the loss\nof his magic, Armagon's fortress\nbegins to collapse.  The rift he\ncreated to send his grisly troops\nthrough time slowly closes and seals\nitself forever.  In the chaos that\nensues, a wall collapses, revealing\none remaining time portal.  With your\nchances to escape rapidly growing\nslim, you race for the portal,\nmindless of your destination.  In a\nflash of light, you find yourself\nback at Command HQ, safe and sound." );
			//WriteString (MSG_ALL, "Congratulations!  You are victorious!\nThe minions of Quake have once again\nfallen before your mighty hand.\nIs this the last you will see of\nQuake's hellions?\n\nOnly time will tell..." );
			//intermission_exittime = time + 10000000;  // never allow exit
			return;
		}
		else if (world.model == "maps/r1m7.bsp")
		{
			// Dissolution of Eternity
			WriteByte (MSG_ALL, SVC_FINALE);
			WriteString (MSG_ALL, "Victory! The Overlord's mangled\nremains are the evidence.  His evil\nWrath army?  Cast out to wander\naimlessly throughout time.\n\nAs the Slipgate fog surrounds you,\nthoughts rage into your consciousness:\nHas Quake's oppressive reign ended?\nIs it Salvation, or Damnation, which\nwaits beyond the Vortex?\n\nAnother thought, not quite your own,\nrazors through the haze.  \"Forgiveness\ncan yet be granted; Our Master remains\nto absolve your sins against his Chosen.\nFall down upon your knees-pray for\nQuake's mercy.\"");
			return;
		}
		GotoNextMap();
	}
	
	if (intermission_running == 3)
	{
		if (!cvar("registered"))
		{	// shareware episode has been completed, go to sell screen
			WriteByte (MSG_ALL, SVC_SELLSCREEN);
			return;
		}
		
		if ( (serverflags&15) == 15)
		{
			WriteByte (MSG_ALL, SVC_FINALE);
			WriteString (MSG_ALL, "Now, you have all four Runes. You sense\ntremendous invisible forces moving to\nunseal ancient barriers. Shub-Niggurath\nhad hoped to use the Runes Herself to\nclear off the Earth, but now instead,\nyou will use them to enter her home and\nconfront her as an avatar of avenging\nEarth-life. If you defeat her, you will\nbe remembered forever as the savior of\nthe planet. If she conquers, it will be\nas if you had never been born.");
			return;
		}

		//HIPNOTIC
		if (world.model == "maps/hip1m4.bsp")
		{
			WriteByte (MSG_ALL, SVC_FINALE);
			WriteString (MSG_ALL, "If you can find the source of the\nportal's power, you can shut it\ndown--possibly forever!  With only a\nmoment's consideration for your own\nsafety, you re-enter the dark domain,\nknowing Hell would be a better fate\nthan experiencing the reign of Quake." );
			return;
		}
		else if (world.model == "maps/hip2m5.bsp")
		{
			WriteByte (MSG_ALL, SVC_FINALE);
			WriteString (MSG_ALL, "After what seems like an eternity,\nyou feel the presence of a diabolical\nintelligence.  You are held helpless\nfor a moment as your mind is open to\nthat of Armagon--Quake's General and\nmaster of this realm.  Recognizing\nyou as the one who foiled his\nattempt to conquer Earth, a hellish\nhowl fills your mind and blots out\nall consciousness.  When you awake,\nyou find yourself on the shores of\nreality, but in a time and place\nunknown to you." );
			return;
		}
		else if (world.model == "maps/hipend.bsp")
		{
			WriteByte (MSG_ALL, SVC_FINALE);
			WriteString (MSG_ALL, "Congratulations!  You are victorious!\nThe minions of Quake have once again\nfallen before your mighty hand.\nIs this the last you will see of\nQuake's hellions?\n\nOnly time will tell..." );
			intermission_exittime = time + 10000000;  // never allow exit
			return;
		}
		
	}

	GotoNextMap();
};

/*
============
IntermissionThink

When the player presses attack or jump, change to the next level
============
*/
void() IntermissionThink =
{
	if (time < intermission_exittime)
		return;

	if (!self.button0 && !self.button1 && !self.button2)
		return;
	
	ExitIntermission ();
};

void() execute_changelevel =
{
	local entity	pos;
	
	if(FixedSeed <= 0 && !deathmatch && !coop)
	{
		if(RandomizeMonsters || RandomizeWeaponsAndAmmo || RandomizeHealthAndArmor || RandomizePowerups)
		{
			LogRandomizerResults();
		}
	}

	if(EndlessCastleMapCount > 0)
	{
		PrintCurrentLevelCycle();
	}

	intermission_running = 1;
	
// enforce a wait time before allowing changelevel
	if (deathmatch)
		intermission_exittime = time + 5;
	else
		intermission_exittime = time + 2;

	WriteByte (MSG_ALL, SVC_CDTRACK);
	WriteByte (MSG_ALL, 3);
	WriteByte (MSG_ALL, 3);
	
	pos = FindIntermission ();

	other = find (world, classname, "player");
	while (other != world)
	{
		other.view_ofs = '0 0 0';
		other.angles = other.v_angle = pos.mangle;
		other.fixangle = TRUE;		// turn this way immediately
		other.nextthink = time + 0.5;
		other.takedamage = DAMAGE_NO;
		other.solid = SOLID_NOT;
		other.movetype = MOVETYPE_NONE;
		other.modelindex = 0;
		setorigin (other, pos.origin);
		other = find (other, classname, "player");
	}	

	WriteByte (MSG_ALL, SVC_INTERMISSION);
};


void() changelevel_touch =
{
	local entity	pos;

	if (other.classname != "player")
		return;

	if ((cvar("noexit") == 1) || ((cvar("noexit") == 2) && (mapname != "start")))
	{
		T_Damage (other, self, self, 50000);
		return;
	}

	if (coop || deathmatch)
	{
		bprint (other.netname);
		bprint (" exited the level\n");
	}
	
	if(EndlessCastleMapCount > 0)
	{
		EndlessCastleElapsedTime = EndlessCastleElapsedTime + GetElapsedTime();
		EndlessCastleTotalMonsters = EndlessCastleTotalMonsters + total_monsters;
		EndlessCastleTotalSecrets = EndlessCastleTotalSecrets + total_secrets;
		EndlessCastleMapCount = EndlessCastleMapCount + 1;
	}	
		
	nextmap = self.map;

	SUB_UseTargets ();

	if ((self.spawnflags & 1) && (deathmatch == 0))
	{	// NO_INTERMISSION
		GotoNextMap();
		return;
	}
	
	self.touch = SUB_Null;

// we can't move people right now, because touch functions are called
// in the middle of C movement code, so set a think time to do it
	self.think = execute_changelevel;
	self.nextthink = time + 0.1;
};

/*QUAKED trigger_changelevel (0.5 0.5 0.5) ? NO_INTERMISSION
When the player touches this, he gets sent to the map listed in the "map" variable.  Unless the NO_INTERMISSION flag is set, the view will go to the info_intermission spot and display stats.
*/
void() trigger_changelevel =
{
	if (!self.map)
		objerror ("changelevel trigger doesn't have map");
	
	InitTrigger ();
	self.touch = changelevel_touch;
};


/*
=============================================================================

				PLAYER GAME EDGE FUNCTIONS

=============================================================================
*/

void() set_suicide_frame;

// called by ClientKill and DeadThink
void() respawn =
{
	if (coop)
	{
		// make a copy of the dead body for appearances sake
		CopyToBodyQue (self);
		// get the spawn parms as they were at level start
		setspawnparms (self);
		// respawn		
		PutClientInServer ();
	}
	else if (deathmatch)
	{
		// make a copy of the dead body for appearances sake
		CopyToBodyQue (self);
		// set default spawn parms
		SetNewParms ();
		// respawn
		PutClientInServer ();
		// set the skin correctly
		TeamSetSkin();
	}
	else
	{
		if(Centertime != 0)
		{
			SetCentertime(Centertime);
			Centertime = 0;
		}
		localcmd ("restart\n");
	}
};


/*
============
ClientKill

Player entered the suicide command
============
*/
void() ClientKill =
{
	if ((intermission_running)&&((coop)||(deathmatch)))  // not allowed during intermission
		return;
    IsDeveloper = cvar("developer");
	if(EndlessCastleMapCount == 0)
	{
		if (deathmatch)
		{
			if (self.suicide_count > 3)
			{
				sprint(self, "You have suicided too much already.\n");
				return;
			}
			self.suicide_count = self.suicide_count + 1;
		}
		TeamDropFlagOfPlayer(self);

		if (tag_token_owner == self)
		{
			self.health = 0;
			self.solid = SOLID_NOT;
			tag_token_drop();
		}

		bprint (self.netname);
		bprint (" suicides\n");
		set_suicide_frame ();
		self.modelindex = modelindex_player;
		self.frags = self.frags - 2;	// extra penalty
		respawn ();
	}
	else if (IsDeveloper == FALSE)
	{
		bprint("Dark forces prevent your manipulation of the Endless Castle.\n");
		localcmd("map start\n");
	}
};

float(vector v) CheckSpawnPoint =
{
	return FALSE;
};

/*
============
SelectSpawnPoint

Returns the entity to spawn at
============
*/
entity() SelectSpawnPoint =
{
	local	entity spot;
	local	entity thing;
	local	float  pcount;
	local	entity startspot;
	local	float  t;

// testinfo_player_startis only found in regioned levels
	spot = find (world, classname, "testplayerstart");
	if (spot)
		return spot;
		
// choose a info_player_deathmatch point
	if (coop)
	{
		lastspawn = find(lastspawn, classname, "info_player_coop");
		if (lastspawn == world)
			lastspawn = find (lastspawn, classname, "info_player_start");
		if (lastspawn != world)
			return lastspawn;
	}
	else if (deathmatch)
	{
		startspot = spot = lastspawn;
		t = 0;
		// Capture the Flag: each team spawns at its own info_player_teamN points (not right after dying,
		// then it is a base respawn), and falls back to the deathmatch ones if the level has none
		if (!self.ctf_killed && teamplay >= TEAM_CTF)
		{
			if (self.steam == TEAM1)
			{
				startspot = spot = team1_lastspawn;
				t = TEAM1;
			}
			else if (self.steam == TEAM2)
			{
				startspot = spot = team2_lastspawn;
				t = TEAM2;
			}
		}

		while (1)
		{
			if (t == TEAM1)
				spot = find(spot, classname, "info_player_team1");
			else if (t == TEAM2)
				spot = find(spot, classname, "info_player_team2");
			else
				spot = find(spot, classname, "info_player_deathmatch");

			if (spot != world)
			{
				if (spot == startspot)
					return startspot;
				pcount = 0;
				thing = findradius(spot.origin, 32);
				while(thing)
				{
					if (thing.classname == "player")
						pcount = pcount + 1;
					thing = thing.chain;
				}
				if (pcount == 0)
				{
					if (t == TEAM1)
						team1_lastspawn = spot;
					else if (t == TEAM2)
						team2_lastspawn = spot;
					else
						lastspawn = spot;
					return spot;
				}
			}
			else
				t = 0;		// no team spawn points in this level
		}
	}

	if (serverflags)
	{	// return with a rune to start
		spot = find (world, classname, "info_player_start2");
		if (spot)
			return spot;
	}
	
	spot = find (world, classname, "info_player_start");
	if (!spot)
		error ("PutClientInServer: no info_player_start on level");
	
	return spot;
};

/*
===========
PutClientInServer

called each time a player is spawned
============
*/
void() DecodeLevelParms;
void() PlayerDie;

void() PutClientInServer =
{
	startTime = time;
	local	entity spot;
    RandomMode= cvar("savedgamecfg");
	self.classname = "player";

	if (IsRemastered() && skill == 3 && !deathmatch)
		self.health = 50;
	else
		self.health = 100;
	self.takedamage = DAMAGE_AIM;
	self.solid = SOLID_SLIDEBOX;
	self.movetype = MOVETYPE_WALK;
	self.show_hostile = 0;	
	self.max_health = self.health;
	self.flags = FL_CLIENT;
	self.air_finished = time + 12;
	self.dmg = 2;   		// initial water damage
	self.super_damage_finished = 0;
	self.radsuit_finished = 0;
	self.invisible_finished = 0;
	self.invincible_finished = 0;
	self.effects = 0;
	self.invincible_time = 0;
	//JIM
	self.wetsuit_finished = 0;
	//MED
	self.empathy_finished = 0;
	//Dissolution of Eternity
	self.shield_finished = 0;
	self.antigrav_finished = 0;
	//MED
	self.items2 = 0;
	self.gravity = 1.0;

	// Capture the Flag
	self.ctf_lastreturnedflag = -10;
	self.ctf_lastfraggedcarrier = -10;
	self.ctf_flagsince = -10;
	self.ctf_lasthurtcarrier = -10;

    IsDeveloper = cvar("developer");

	DecodeLevelParms ();

	// the spawn point has to be chosen after DecodeLevelParms because of the team
	spot = SelectSpawnPoint ();

	if(EndlessCastleMapCount == -1 && IsDeveloper == FALSE)
	{
		bprint("Dark forces prevent your manipulation of the Endless Castle.\n");
		localcmd("map start\n");
	}

	if(SpawnedWeapons == 0)
	{
		SpawnedWeapons = (self.items & IT_SUPER_SHOTGUN) | 
        (self.items & IT_NAILGUN) | 
        (self.items & IT_SUPER_NAILGUN) | 
        (self.items & IT_GRENADE_LAUNCHER) | 
        (self.items & IT_ROCKET_LAUNCHER) | 
        (self.items & IT_LIGHTNING) | 
        (self.items & IT_PROXIMITY_GUN) | 
        (self.items & IT_LASER_CANNON) | 
        (self.items & IT_MJOLNIR);
	}

	playerPosition = spot.origin;

	local float currentCenterTime;	
    currentCenterTime = cvar("scr_centertime");

	if(currentCenterTime == 100000)
		SetCentertime(2);


	if(IsSeedCalculated == 0 && IsWorldFrozen == 0)
	{
		dprint("Calculating seed...\n");
		CurrentFrameForEntropy = 0;
		IsWorldFrozen = 1;
		seed_calculator = spawn();
		seed_calculator.think = CalculateSeed;
		seed_calculator.nextthink = time + 0.1;
	}

	W_SetCurrentAmmo ();

	self.attack_finished = time;
	self.th_pain = player_pain;
	self.th_die = PlayerDie;

	self.deadflag = DEAD_NO;
	// paustime is set by teleporters to keep the player from moving a while
	self.pausetime = 0;

	//   spot = SelectSpawnPoint ();
	
	setorigin(self, spot.origin + '0 0 1');

	self.angles = spot.angles;
	self.fixangle = TRUE;		// turn this way immediately

	//JIM
	// Clear out velocity so you're not launched into the air
	// when you respawn.
	self.velocity = '0 0 0';

	// oh, this is a hack!
	setmodel (self, "progs/playham.mdl");
	modelindex_hammer = self.modelindex;

	setmodel (self, "progs/eyes.mdl");
	modelindex_eyes = self.modelindex;

	setmodel (self, "progs/player.mdl");
	modelindex_player = self.modelindex;

	setsize (self, VEC_HULL_MIN, VEC_HULL_MAX);

	self.view_ofs = '0 0 22';

	player_stand1 ();

	if (deathmatch || coop)
	{
		makevectors(self.angles);
		spawn_tfog (self.origin + v_forward*20);
	}

	// Grapple
	self.on_hook = FALSE;
	self.hook_out = FALSE;

	spawn_tdeath (self.origin, self);
};


/*
=============================================================================

				QUAKED FUNCTIONS

=============================================================================
*/


/*QUAKED info_player_start (1 0 0) (-16 -16 -24) (16 16 24)
The normal starting point for a level.
*/
void() info_player_start =
{
};


/*QUAKED info_player_start2 (1 0 0) (-16 -16 -24) (16 16 24)
Only used on start map for the return point from an episode.
*/
void() info_player_start2 =
{
};


/*
saved out by quaked in region mode
*/
void() testplayerstart =
{
};

/*QUAKED info_player_deathmatch (1 0 1) (-16 -16 -24) (16 16 24)
potential spawning position for deathmatch games
*/
void() info_player_deathmatch =
{
	SpawnRunes();
};

/*QUAKED info_player_coop (1 0 1) (-16 -16 -24) (16 16 24)
potential spawning position for coop games
*/
void() info_player_coop =
{
};

/*
===============================================================================

RULES

===============================================================================
*/

/*
go to the next level for deathmatch
only called if a time or frag limit has expired
*/
void() NextLevel =
{
	local entity o;

	if (mapname == "start")
	{
		if (!cvar("registered"))
		{
			mapname = "e1m1";
		}
		else if (!(serverflags & 1))
		{
			mapname = "e1m1";
			serverflags = serverflags | 1;
		}
		else if (!(serverflags & 2))
		{
			mapname = "e2m1";
			serverflags = serverflags | 2;
		}
		else if (!(serverflags & 4))
		{
			mapname = "e3m1";
			serverflags = serverflags | 4;
		}
		else if (!(serverflags & 8))
		{
			mapname = "e4m1";
			serverflags = serverflags - 7;
		}

		o = spawn();
		o.map = mapname;
	}
	else
	{
		// find a trigger changelevel
		o = find(world, classname, "trigger_changelevel");

		// go back to start if no trigger_changelevel
		if (!o)
		{
			mapname = "start";
			o = spawn();
			o.map = mapname;
		}
	}

	nextmap = o.map;
	gameover = TRUE;
	
	if (o.nextthink < time)
	{
		o.think = execute_changelevel;
		o.nextthink = time + 0.1;
	}
};

/*
============
CheckRules

Exit deathmatch games upon conditions
============
*/
void() CheckRules =
{
	local	float		timelimit;
	local	float		fraglimit;
	
	if (gameover)	// someone else quit the game already
		return;
		
	timelimit = cvar("timelimit") * 60;
	fraglimit = cvar("fraglimit");
	
//	if (timelimit && time >= timelimit)
	if (deathmatch && timelimit && time >= timelimit)	// 1998-07-27 Timelimit/Fraglimit fix by Maddes
	{
		NextLevel ();
		return;
	}
	
//	if (fraglimit && self.frags >= fraglimit)
	if (deathmatch && fraglimit && self.frags >= fraglimit)	// 1998-07-27 Timelimit/Fraglimit fix by Maddes
	{
		NextLevel ();
		return;
	}

	// update team scores
	TeamCheckUpdate();
};

//============================================================================

void() PlayerDeathThink =
{
	if(EndlessCastleMapCount == -1 && InRandomMenu)
	{
		if (self.impulse)
			ImpulseCommands ();
		return;
	}

	local entity	old_self;
	local float		forward;

	if ((self.flags & FL_ONGROUND))
	{
		forward = vlen (self.velocity);
		forward = forward - 20;
		if (forward <= 0)
			self.velocity = '0 0 0';
		else	
			self.velocity = forward * normalize(self.velocity);
	}

// wait for all buttons released
	if (self.deadflag == DEAD_DEAD)
	{
		if (self.button2 || self.button1 || self.button0)
			return;
		self.deadflag = DEAD_RESPAWNABLE;
		return;
	}

// wait for any button down
	if (!self.button2 && !self.button1 && !self.button0)
		return;

	self.button0 = 0;
	self.button1 = 0;
	self.button2 = 0;
	respawn();
};


void() PlayerJump =
{
	local vector start, end;
	
	if (self.flags & FL_WATERJUMP || ((!IsSeedCalculated || IsWorldFrozen) && (EndlessCastleMapCount == 0 || EndlessCastleSeed == 0) && FixedSeed <= 0))
		return;
	
	if (self.waterlevel >= 2)
	{
		if (self.watertype == CONTENT_WATER)
			self.velocity_z = 100;
		else if (self.watertype == CONTENT_SLIME)
			self.velocity_z = 80;
		else
			self.velocity_z = 50;

// play swiming sound
		if (self.swim_flag < time)
		{
			self.swim_flag = time + 1;
			if (random() < 0.5)
				sound (self, CHAN_BODY, "misc/water1.wav", 1, ATTN_NORM);
			else
				sound (self, CHAN_BODY, "misc/water2.wav", 1, ATTN_NORM);
		}

		return;
	}

	if (!(self.flags & FL_ONGROUND))
		return;

	if ( !(self.flags & FL_JUMPRELEASED) )
		return;		// don't pogo stick

	self.flags = self.flags - (self.flags & FL_JUMPRELEASED);

	self.flags = self.flags - FL_ONGROUND;	// don't stairwalk
	
	self.button2 = 0;
// player jumping sound
	sound (self, CHAN_BODY, "player/plyrjmp8.wav", 1, ATTN_NORM);
	self.velocity_z = self.velocity_z + 270;
};


/*
===========
WaterMove

============
*/
.float	dmgtime;

void() WaterMove =
{
//dprint (ftos(self.waterlevel));
	if (self.movetype == MOVETYPE_NOCLIP)
		return;
	if (self.health < 0)
		return;

	if (self.waterlevel != 3)
	{
		if (self.air_finished < time)
			sound (self, CHAN_VOICE, "player/gasp2.wav", 1, ATTN_NORM);
		else if (self.air_finished < time + 9)
			sound (self, CHAN_VOICE, "player/gasp1.wav", 1, ATTN_NORM);
		self.air_finished = time + 12;
		self.dmg = 2;
	}
	else if (self.air_finished < time)
	{	// drown!
		if (self.pain_finished < time)
		{
			self.dmg = self.dmg + 2;
			if (self.dmg > 15)
				self.dmg = 10;
			T_Damage (self, world, world, self.dmg);
			self.pain_finished = time + 1;
		}
	}
	
	if (!self.waterlevel)
	{
		if (self.flags & FL_INWATER)
		{	
			// play leave water sound
			sound (self, CHAN_BODY, "misc/outwater.wav", 1, ATTN_NORM);
			self.flags = self.flags - FL_INWATER;
		}
		return;
	}

	if (self.watertype == CONTENT_LAVA)
	{	// do damage
		if (self.dmgtime < time)
		{
			if (self.radsuit_finished > time)
				self.dmgtime = time + 1;
			else
				self.dmgtime = time + 0.2;

			T_Damage (self, world, world, 10*self.waterlevel);
		}
	}
	else if (self.watertype == CONTENT_SLIME)
	{	// do damage
		if (self.dmgtime < time && self.radsuit_finished < time)
		{
			self.dmgtime = time + 1;
			T_Damage (self, world, world, 4*self.waterlevel);
		}
	}
	
	if ( !(self.flags & FL_INWATER) )
	{	

// player enter water sound

		if (self.watertype == CONTENT_LAVA)
			sound (self, CHAN_BODY, "player/inlava.wav", 1, ATTN_NORM);
		if (self.watertype == CONTENT_WATER)
			sound (self, CHAN_BODY, "player/inh2o.wav", 1, ATTN_NORM);
		if (self.watertype == CONTENT_SLIME)
			sound (self, CHAN_BODY, "player/slimbrn2.wav", 1, ATTN_NORM);

		self.flags = self.flags + FL_INWATER;
		self.dmgtime = 0;
	}
	
	if (! (self.flags & FL_WATERJUMP) )
		self.velocity = self.velocity - 0.8*self.waterlevel*frametime*self.velocity;
};

void() CheckWaterJump =
{
	local vector start, end;

// check for a jump-out-of-water
	makevectors (self.angles);
	start = self.origin;
	start_z = start_z + 8; 
	v_forward_z = 0;
	normalize(v_forward);
	end = start + v_forward*24;
	traceline (start, end, TRUE, self);
	if (trace_fraction < 1)
	{	// solid at waist
		start_z = start_z + self.maxs_z - 8;
		end = start + v_forward*24;
		self.movedir = trace_plane_normal * -50;
		traceline (start, end, TRUE, self);
		if (trace_fraction == 1)
		{	// open at eye level
			self.flags = self.flags | FL_WATERJUMP;
			self.velocity_z = 225;
			self.flags = self.flags - (self.flags & FL_JUMPRELEASED);
			self.teleport_time = time + 2;	// safety net
			return;
		}
	}
};


/*
================
PlayerPreThink

Called every frame before physics are run
================
*/
void(float num_bubbles) DeathBubbles;
void() PlayerPreThink =
{
	local	float	mspeed, aspeed;
	local	float	r;

    IsDeveloper = cvar("developer");
	
	if (EndlessCastleMapCount > 0 && (self.flags & FL_GODMODE || self.flags & FL_NOTARGET || self.movetype & MOVETYPE_NOCLIP) && IsDeveloper == FALSE)
	{
		bprint("Dark forces prevent your manipulation of the Endless Castle.\n");
		localcmd("map start\n");
		return;
	}

	if((!IsSeedCalculated || IsWorldFrozen) && (EndlessCastleMapCount == 0 || EndlessCastleSeed == 0) && FixedSeed <= 0)
	{
        self.velocity = '0 0 0';
        self.avelocity = '0 0 0';
        self.angles = '0 0 0';
		return;
	}

	if (intermission_running)
	{
		earthquake_prethink();
		IntermissionThink ();   // otherwise a button could be missed between
		return;					// the think tics
	}

	if (self.view_ofs == '0 0 0')
		return;		// intermission or finale

//JIM
   // Kill player on Edge of Oblivion
   if ( ( self.origin_z < -1300 ) && (world.model == "maps/hipdm1.bsp") &&
      ( self.health > 0 ) )
      {
      self.deathtype = "falling";

      if (self.invincible_finished >= time)
         {
         self.invincible_finished = 0;
         self.items = self.items - (self.items & IT_INVULNERABILITY);
         self.invincible_time = 0;
			self.invincible_finished = 0;
         self.effects = self.effects - (self.effects & EF_DIMLIGHT);
         }
      T_Damage( self, self, world, self.health + 1000 );
      }

	//JIM
//   if (!deathmatch)
//      {
      earthquake_prethink();
//      }

	// Dissolution of Eternity: a level-wide earthquake shakes the player (Hipnotic's earthquakes are the ones above)
	if (earthquake_active)
	{
		if ( self.flags & FL_ONGROUND )
		{
			self.velocity_x = self.velocity_x +
								(random() * earthquake_intensity * 2) -
								earthquake_intensity;
			self.velocity_y = self.velocity_y +
								(random() * earthquake_intensity * 2) -
								earthquake_intensity;
			self.velocity_z = self.velocity_z +
								(random() * earthquake_intensity * 2) -
								earthquake_intensity;
		}
	}

	makevectors (self.v_angle);		// is this still used

	// TeamCheckLock performs all the team locking checks (CTF) and the actions they need
	TeamCheckLock();

	CheckMOTD();
	CheckRules ();
	WaterMove ();

	if(PrintedEndlessCastleSplash== 0 && EndlessCastleMapCount > 0)
	{
		centerprint (self, "=== Endless Castle ===\n\n", world.message, "\n\nWelcome to Level ", ftos(EndlessCastleMapCount), ".\nDifficulty Level is ", ftos(EndlessCastleMapDifficulty), ".");
		PrintedEndlessCastleSplash = 1;
	}
	//JIM
	//WETSUIT
	if (self.wetsuit_finished > time)
		{
			mspeed = cvar("sv_maxspeed");
		if (self.waterlevel==2)
			{
				self.velocity = self.velocity * 1.25;
			}
		if (self.waterlevel==3)
			{
				self.velocity = self.velocity * 1.5;
			}
		if(self.waterlevel == 2 || self.waterlevel == 3)
		{ if(self.velocity_x > mspeed)
				self.velocity_x = mspeed;
			if(self.velocity_y > mspeed)
				self.velocity_y = mspeed;
			if(self.velocity_z > mspeed)
				self.velocity_z = mspeed;	
		}
      	if (self.waterlevel >= 2)
         {
         // play scuba sound
         if (self.swim_flag < time)
            {
            self.swim_flag = time + 7;
            sound (self, CHAN_BODY, "misc/wetsuit.wav", 1, ATTN_NORM);
            }
         //MED 01/17/97
         else
            {
            if (fabs(self.swim_flag - time - 6)<0.04)
               {
               DeathBubbles(1);
               }
            else if (fabs(self.swim_flag - time - 5.5)<0.04)
               {
               DeathBubbles(1);
               }
            else if (fabs(self.swim_flag - time - 5)<0.04)
               {
               DeathBubbles(1);
               }
            }
         }
     }

	if (self.waterlevel == 2)
		CheckWaterJump ();

	if (self.deadflag >= DEAD_DEAD)
	{
		PlayerDeathThink ();
		return;
	}

	if (self.deadflag == DEAD_DYING)
		return;	// dying, so do nothing

	if (self.button2)
	{
		PlayerJump ();
	}
	else
		self.flags = self.flags | FL_JUMPRELEASED;

// teleporters can force a non-moving pause time
	if (time < self.pausetime)
		self.velocity = '0 0 0';

// Dissolution of Eternity: the Anti-Grav Belt pings every few seconds
	if (self.rog_items & RIT_ANTIGRAV)
	{
		if ( time > self.AGping )
		{
			sound ( self, CHAN_AUTO, "belt/use.wav", 0.4, ATTN_NORM);
			self.AGping = time + 3;
			if(self.AGping >= (self.antigrav_finished - 3))
				self.AGping = self.antigrav_finished + 3;
		}
	}

   	if(time > self.attack_finished && self.currentammo == 0 && self.weapon != IT_AXE && self.weapon != IT_MJOLNIR && self.weapon != ROGW_GRAPPLE)
	{
		self.weapon = W_BestWeapon ();
		W_SetCurrentAmmo ();
	}

	RuneApplyElder(self); // regeneration rune

	// Track the grapple
	if (self.hook_out)
		GrappleService();
};
	
/*
================
CheckPowerups

Check for turning off powerups
================
*/
void() CheckPowerups =
{
	if (self.health <= 0)
		return;

// invisibility
	if (self.invisible_finished)
	{
// sound and screen flash when items starts to run out
		if (self.invisible_sound < time)
		{
			sound (self, CHAN_AUTO, "items/inv3.wav", 0.5, ATTN_IDLE);
			self.invisible_sound = time + ((random() * 3) + 1);
		}


		if (self.invisible_finished < time + 3)
		{
			if (self.invisible_time == 1)
			{
				sprint (self, "Ring of Shadows magic is fading\n");
				stuffcmd (self, "bf\n");
				sound (self, CHAN_AUTO, "items/inv2.wav", 1, ATTN_NORM);
				self.invisible_time = time + 1;
			}

			if (self.invisible_time < time)
			{
				self.invisible_time = time + 1;
				stuffcmd (self, "bf\n");
			}
		}

		if (self.invisible_finished < time)
		{	// just stopped
			self.items = self.items - IT_INVISIBILITY;
			self.invisible_finished = 0;
			self.invisible_time = 0;
		}

	// use the eyes
		self.frame = 0;
		self.modelindex = modelindex_eyes;
	}
//MED 12/04/96 added mjolnir stuff
   else if (self.weapon == IT_MJOLNIR)
      self.modelindex = modelindex_hammer;   // don't use eyes
   else
		self.modelindex = modelindex_player;	// don't use eyes

// invincibility
	if (self.invincible_finished)
	{
// sound and screen flash when items starts to run out
		if (self.invincible_finished < time + 3)
		{
			if (self.invincible_time == 1)
			{
				sprint (self, "Protection is almost burned out\n");
				stuffcmd (self, "bf\n");
				sound (self, CHAN_AUTO, "items/protect2.wav", 1, ATTN_NORM);
				self.invincible_time = time + 1;
			}

			if (self.invincible_time < time)
			{
				self.invincible_time = time + 1;
				stuffcmd (self, "bf\n");
			}
		}

		if (self.invincible_finished < time)
		{	// just stopped
			self.items = self.items - IT_INVULNERABILITY;
			self.invincible_time = 0;
			self.invincible_finished = 0;
		}
		if (self.invincible_finished > time)
			self.effects = self.effects | EF_DIMLIGHT;
		else
			self.effects = self.effects - (self.effects & EF_DIMLIGHT);
	}

// super damage
	if (self.super_damage_finished)
	{

// sound and screen flash when items starts to run out

		if (self.super_damage_finished < time + 3)
		{
			if (self.super_time == 1)
			{
				sprint (self, "Quad Damage is wearing off\n");
				stuffcmd (self, "bf\n");
				sound (self, CHAN_AUTO, "items/damage2.wav", 1, ATTN_NORM);
				self.super_time = time + 1;
			}

			if (self.super_time < time)
			{
				self.super_time = time + 1;
				stuffcmd (self, "bf\n");
			}
		}

		if (self.super_damage_finished < time)
		{	// just stopped
			self.items = self.items - IT_QUAD;
			self.super_damage_finished = 0;
			self.super_time = 0;
		}
		if (self.super_damage_finished > time)
			self.effects = self.effects | EF_DIMLIGHT;
		else
			self.effects = self.effects - (self.effects & EF_DIMLIGHT);
	}

// suit
	if (self.radsuit_finished)
	{
		self.air_finished = time + 12;		// don't drown

// sound and screen flash when items starts to run out
		if (self.radsuit_finished < time + 3)
		{
			if (self.rad_time == 1)
			{
				sprint (self, "Air supply in Biosuit expiring\n");
				stuffcmd (self, "bf\n");
				sound (self, CHAN_AUTO, "items/suit2.wav", 1, ATTN_NORM);
				self.rad_time = time + 1;
			}

			if (self.rad_time < time)
			{
				self.rad_time = time + 1;
				stuffcmd (self, "bf\n");
			}
		}

		if (self.radsuit_finished < time)
		{	// just stopped
			self.items = self.items - IT_SUIT;
			self.rad_time = 0;
			self.radsuit_finished = 0;
		}
	}

//JIM
// wetsuit
	if (self.wetsuit_finished)
	{
	self.air_finished = time + 12;		// don't drown

	// sound and screen flash when items starts to run out
	if (self.wetsuit_finished < time + 3)
		{
			if (self.wetsuit_time == 1)
			{
				sprint (self, "Air supply in Wetsuit is running out\n");
				stuffcmd (self, "bf\n");
				sound (self, CHAN_AUTO, "items/suit2.wav", 1, ATTN_NORM);
				self.wetsuit_time = time + 1;
			}

			if (self.wetsuit_time < time)
			{
				self.wetsuit_time = time + 1;
				stuffcmd (self, "bf\n");
			}
		}

		if (self.wetsuit_finished < time)
		{	// just stopped
//MED
         self.items2 = self.items2 - HIP_IT_WETSUIT;
			self.wetsuit_time = 0;
			self.wetsuit_finished = 0;
		}
	}

//MED
// empathy shields
   if (self.empathy_finished)
	{
      // sound and screen flash when items starts to run out
      if (self.empathy_finished < time + 3)
		{
         if (self.empathy_time == 1)
			{
            sprint (self, "Empathy Shields are running out\n");
				stuffcmd (self, "bf\n");
				sound (self, CHAN_AUTO, "items/suit2.wav", 1, ATTN_NORM);
            self.empathy_time = time + 1;
			}

         if (self.empathy_time < time)
			{
            self.empathy_time = time + 1;
				stuffcmd (self, "bf\n");
			}
		}

      if (self.empathy_finished < time)
		{	// just stopped
//MED
         self.items2 = self.items2 - HIP_IT_EMPATHY_SHIELDS;
         self.empathy_time = 0;
         self.empathy_finished = 0;
		}
//MED
      if (self.empathy_finished > time)
			self.effects = self.effects | EF_DIMLIGHT;
		else
			self.effects = self.effects - (self.effects & EF_DIMLIGHT);
   }

// Dissolution of Eternity: Power Shield
	if(self.shield_finished)
	{
		if ( self.shield_finished < time + 3)
		{
			if (self.shield_time == 1)
			{
				sprint (self, "Shield failing...\n");
				sound (self, CHAN_AUTO, "shield/fadeout.wav", 1, ATTN_NORM);
				self.shield_time = 0;
			}
			if (self.shield_time < time)
			{
				self.shield_time = time + 1;
				stuffcmd (self, "bf\n");
			}
		}

		if ( self.shield_finished < time)
		{
			sprint (self, "Shield Lost.\n");
			self.shield_finished = 0;
			self.rog_items = self.rog_items - (self.rog_items & RIT_SHIELD);
		}
	}

// Dissolution of Eternity: Anti-Grav Belt
	if(self.antigrav_finished)
	{
		if ( self.antigrav_finished < time + 3)
		{
			if (self.antigrav_time == 1)
			{
				sprint (self, "Antigrav failing...\n");
				self.antigrav_time = 0;
				sound (self, CHAN_AUTO, "belt/fadeout.wav", 1, ATTN_NORM);
			}
			if (self.antigrav_time < time)
			{
				self.antigrav_time = time + 1;
				stuffcmd (self, "bf\n");
			}
		}

		if ( self.antigrav_finished < time)
		{
			sprint (self, "Antigrav Lost.\n");
			self.antigrav_finished = 0;
			self.rog_items = self.rog_items - (self.rog_items & RIT_ANTIGRAV);
			self.gravity = 1.0;
		}
	}
};


/*
================
PlayerPostThink

Called every frame after physics are run
================
*/
void() PlayerPostThink =
{
	local	float	mspeed, aspeed;
	local	float	r;

	if (self.view_ofs == '0 0 0')
      {
      earthquake_postthink();
      return;     // intermission or finale
      }

	//JIM
	//WETSUIT
	if (self.wetsuit_finished > time)
		{
		if (self.waterlevel==2)
			{
			self.velocity = self.velocity * 0.8;
			}
		if (self.waterlevel==3)
			{
			self.velocity = self.velocity * 0.66;
			}
      }

	//JIM
//   if (!deathmatch)
//      {
      earthquake_postthink();
//      }

	if (self.deadflag)
		return;

	// Dissolution of Eternity: the ending cutscene
	if (cutscene_running)
		xpackEnding ();

// do weapon stuff

	W_WeaponFrame ();

// check to see if player landed and play landing sound
	if ((self.jump_flag < -300) && (self.flags & FL_ONGROUND) && (self.health > 0))
	{
		if (self.watertype == CONTENT_WATER)
			sound (self, CHAN_BODY, "player/h2ojump.wav", 1, ATTN_NORM);
		else if (self.jump_flag < -650)
		{
			T_Damage (self, world, world, 5);
			sound (self, CHAN_VOICE, "player/land2.wav", 1, ATTN_NORM);
			self.deathtype = "falling";
		}
		else
			sound (self, CHAN_VOICE, "player/land.wav", 1, ATTN_NORM);

		self.jump_flag = 0;
	}

	if (!(self.flags & FL_ONGROUND))
		self.jump_flag = self.velocity_z;

	CheckPowerups ();

	// Dissolution of Eternity: last thing of the frame, so the status bar gets the final ammo of the frame
	UpdateAmmoCounts (self);
};


/*
===========
ClientConnect

called when a player connects to a server
============
*/
void() ClientConnect =
{
	bprint (self.netname);
	bprint (" entered the game\n");

	self.suicide_count = 0;
	self.ctf_killed = 0;

	SetMOTD();

	// If this is our first connection, parm9 is < 0: choose the team of the player
	if (parm9 < 0 && teamplay > 0)
	{
		if (cvar("gamecfg") & GAMECFG_USE_COLOR)
			self.steam = self.team; // accept joining players color if legal
		else
			self.steam = -50; // always reassign
		TeamCheckLock();
	}

// a client connectingduring an intermission can cause problems
	if (intermission_running)
		ExitIntermission ();
};


/*
===========
ClientDisconnect

called when a player disconnects from a server
============
*/
void() ClientDisconnect =
{
	if (gameover)
		return;
	// if the level end trigger has been activated, just return
	// since they aren't *really* leaving

	// let everyone else know
	bprint (self.netname);
	bprint (" left the game with ");
	bprint (ftos(self.frags));
	bprint (" frags\n");
	sound (self, CHAN_BODY, "player/tornoff2.wav", 1, ATTN_NONE);

	if (tag_token_owner == self)
		tag_token_drop();

	TeamDropFlagOfPlayer(self);
	self.steam = -50;
	self.team = 0;

	set_suicide_frame ();
};

/*
===========
ClientObituary

called when a player dies
============
*/
void(entity targ, entity attacker) ClientObituary =
{
	local	float rnum;
	local	string deathstring, deathstring2;
	rnum = random();

	if (targ.classname == "player")
	{
		TeamResetCarrier(targ);

		if(FixedSeed <= 0 && !deathmatch && !coop)
		{
			if(RandomizeMonsters|| RandomizeWeaponsAndAmmo || RandomizeHealthAndArmor || RandomizePowerups)
			{
				LogRandomizerResults();
				bprint("\n=== List of randomized objects has been printed to console ===\n\n");
			}
		}

		if(EndlessCastleMapCount > 0)
		{
			EndlessCastleElapsedTime = EndlessCastleElapsedTime + GetElapsedTime();
			EndlessCastleTotalMonsters = EndlessCastleTotalMonsters + total_monsters;
			EndlessCastleTotalSecrets = EndlessCastleTotalSecrets + total_secrets;
			Centertime = cvar("scr_centertime");
			SetCentertime(100000); 					// Make display time look almost permanent
			EndedEndlessCastleMenu();
			PrintEndlessCastleStats();
			EndlessCastleSeed = 0;
			EndlessCastleMapCount = -1;
		}

		if (attacker.classname == "teledeath")
		{
			bprint (targ.netname);
			bprint (" was telefragged by ");
			bprint (attacker.owner.netname);
			bprint ("\n");

			attacker.owner.frags = attacker.owner.frags + 1;
			return;
		}

		if (attacker.classname == "teledeath2")
		{
			bprint ("Satan's power deflects ");
			bprint (targ.netname);
			bprint ("'s telefrag\n");

			targ.frags = targ.frags - 1;
			return;
		}

		if (attacker.classname == "player")
		{
			if (targ == attacker)
			{
				// killed self
				attacker.frags = attacker.frags - 1;
				bprint (targ.netname);

				if (targ.weapon == 64 && targ.waterlevel > 1)
				{
					bprint (" discharges into the water.\n");
					return;
				}
            	if (targ.weapon == IT_GRENADE_LAUNCHER)
					bprint (" tries to put the pin back in\n");//JIM
				// gibbed for changing teams
				else if (teamplay && (targ.team != targ.steam))
				{
					if (cvar("gamecfg") & GAMECFG_ALLOW_CHG)
						bprint(" changed teams\n");
					else
						bprint(" tried to change teams\n");
				}
            	else if (rnum > 0.4 )
					bprint (" becomes bored with life\n");
				else
					bprint (" checks if his weapon is loaded\n");
				return;
			}
         else if ( (teamplay == 2) && (targ.team > 0)&&(targ.team == attacker.team) )
			{
				if (rnum < 0.25)
					deathstring = " mows down a teammate\n";
				else if (rnum < 0.50)
					deathstring = " checks his glasses\n";
				else if (rnum < 0.75)
					deathstring = " gets a frag for the other team\n";
				else
					deathstring = " loses another friend\n";
				bprint (attacker.netname);
				bprint (deathstring);
				attacker.frags = attacker.frags - 1;
				return;
			}
         else
			{
				if (teamplay == TEAM_DMATCH_TAG)
					dmatch_score (targ, attacker);
				else
				{
					attacker.frags = attacker.frags + 1;
					TeamAssists(targ, attacker);
				}
//MED 01/19/97
            if (empathyused == 1)
               {
               bprint (targ.netname);
               if (random()<0.5)
                  bprint (" shares ");
               else
                  bprint (" feels ");
               bprint (attacker.netname);
               bprint ("'s pain\n");
               return;
               }

//MED 11/18/96
            if (targ.dmg_inflictor.classname == "proximity_grenade")
               {
               bprint (targ.netname);
               if (random()<0.5)
                  bprint (" got too friendly with ");
               else
                  bprint (" did the rhumba with ");
               bprint (attacker.netname);
               bprint ("'s bomb\n");
               return;
               }
            rnum = attacker.weapon;
				if (rnum == IT_AXE)
				{
					deathstring = " was ax-murdered by ";
					deathstring2 = "\n";
				}
				if (rnum == ROGW_GRAPPLE)
				{
					deathstring = " was grappled by ";
					deathstring2 = "\n";
				}
if (rnum == IT_SHOTGUN)
				{
					deathstring = " chewed on ";
					deathstring2 = "'s boomstick\n";
				}
				if (rnum == IT_SUPER_SHOTGUN)
				{
					deathstring = " ate 2 loads of ";
					deathstring2 = "'s buckshot\n";
				}
				if (rnum == IT_NAILGUN)
				{
					deathstring = " was nailed by ";
					deathstring2 = "\n";
				}
				if (rnum == IT_SUPER_NAILGUN)
				{
					deathstring = " was punctured by ";
					deathstring2 = "\n";
				}
				if (rnum == IT_GRENADE_LAUNCHER)
				{
					deathstring = " eats ";
					deathstring2 = "'s pineapple\n";
					if (targ.health < -40)
					{
						deathstring = " was gibbed by ";
						deathstring2 = "'s grenade\n";
					}
				}
				if (rnum == IT_ROCKET_LAUNCHER)
				{
					deathstring = " rides ";
					deathstring2 = "'s rocket\n";
					if (targ.health < -40)
					{
						deathstring = " was gibbed by ";
						deathstring2 = "'s rocket\n" ;
					}
				}
				if (rnum == IT_LIGHTNING)
				{
					deathstring = " accepts ";
					if (attacker.waterlevel > 1)
						deathstring2 = "'s discharge\n";
					else
						deathstring2 = "'s shaft\n";
				}
//MED
            if (rnum == IT_LASER_CANNON)
				{
               if (random()<0.5)
                  {
                  deathstring = " was toasted by ";
                  }
               else
                  {
                  deathstring = " was radiated by ";
                  }
               deathstring2 = "'s laser\n";
				}
//MED
            if (rnum == IT_MJOLNIR)
				{
               deathstring = " was slammed by ";
               deathstring2 = "'s hammer\n";
				}
//Dissolution of Eternity
				if (rnum == ROGW_LAVA_NAILGUN || rnum == ROGW_LAVA_SUPER_NAILGUN)
				{
					deathstring = " was burned by ";
					deathstring2 = "\n";
				}
				if (rnum == ROGW_PLASMA_GUN)
				{
					deathstring = " was fused by ";
					deathstring2 = "\n";
				}
				if (rnum == ROGW_MULTI_GRENADE || rnum == ROGW_MULTI_ROCKET)
				{
					deathstring = " was blasted to bits by ";
					deathstring2 = "\n";
				}
            bprint (targ.netname);
				bprint (deathstring);
				bprint (attacker.netname);
				bprint (deathstring2);
			}
			return;
		}
		else
		{
			targ.frags = targ.frags - 1;		// killed self
			rnum = targ.watertype;

			bprint (targ.netname);

//JIM
         if ( attacker.deathtype )
            {
            bprint( " " );
            bprint ( attacker.deathtype );
            bprint( "\n" );
            return;
            }

			if (rnum == -3)
			{
				if (random() < 0.5)
					bprint (" sleeps with the fishes\n");
				else
					bprint (" sucks it down\n");
				return;
			}
			else if (rnum == -4)
			{
				if (random() < 0.5)
					bprint (" gulped a load of slime\n");
				else
					bprint (" can't exist on slime alone\n");
				return;
			}
			else if (rnum == -5)
			{
				if (targ.health < -15)
				{
					bprint (" burst into flames\n");
					return;
				}
				if (random() < 0.5)
					bprint (" turned into hot slag\n");
				else
					bprint (" visits the Volcano God\n");
				return;
			}

			if (attacker.flags & FL_MONSTER)
			{
				if (attacker.classname == "monster_army")
					bprint (" was shot by a Grunt\n");
				if (attacker.classname == "monster_demon1")
					bprint (" was eviscerated by a Fiend\n");
				if (attacker.classname == "monster_dog")
					bprint (" was mauled by a Rottweiler\n");
				if (attacker.classname == "monster_dragon")
					bprint (" was annihilated by the Dragon\n");
				if (attacker.classname == "monster_dragon_dead")
					bprint (" was squashed by the Dragon\n");
				if (attacker.classname == "monster_enforcer")
					bprint (" was blasted by an Enforcer\n");
				if (attacker.classname == "monster_fish")
					bprint (" was fed to the Rotfish\n");
				if (attacker.classname == "monster_hell_knight")
					bprint (" was slain by a Death Knight\n");
				if (attacker.classname == "monster_knight")
					bprint (" was slashed by a Knight\n");
				if (attacker.classname == "monster_ogre")
					bprint (" was destroyed by an Ogre\n");
				if (attacker.classname == "monster_oldone")
					bprint (" became one with Shub-Niggurath\n");
				if (attacker.classname == "monster_shalrath")
					bprint (" was exploded by a Vore\n");
				if (attacker.classname == "monster_shambler")
					bprint (" was smashed by a Shambler\n");
				if (attacker.classname == "monster_tarbaby")
					bprint (" was slimed by a Spawn\n");
				if (attacker.classname == "monster_vomit")
					bprint (" was vomited on by a Vomitus\n");
				if (attacker.classname == "monster_wizard")
					bprint (" was scragged by a Scrag\n");
				if (attacker.classname == "monster_zombie")
					bprint (" joins the Zombies\n");
//MED
            if (attacker.classname == "monster_gremlin")
               bprint (" was outsmarted by a Gremlin\n");
//MED
            if (attacker.classname == "monster_scourge")
               bprint (" was stung by a Centroid\n");
//MED
			if (attacker.classname == "trap_spike_mine")
				bprint (" was blasted by a spike mine\n");
//MED
            if (attacker.classname == "monster_armagon")
               bprint (" was outgunned by Armagon\n");
//Dissolution of Eternity
			if (attacker.classname == "monster_eel")
				bprint (" was electrified by an Eel\n");
			if (attacker.classname == "monster_wrath")
				bprint (" was disintegrated by a Wrath\n");
			if (attacker.classname == "monster_super_wrath")
				bprint (" was obliterated by an Overlord\n");
			if (attacker.classname == "monster_lava_man")
				bprint (" fries in Hephaestus' fury\n");
			if (attacker.classname == "monster_morph")
				bprint (" was crushed by a Guardian\n");
			if (attacker.classname == "monster_mummy")
				bprint (" was mummified\n");
			if (attacker.classname == "monster_sword")
				bprint (" was slit open by a Phantom Swordsman\n");
				return;
			}
			if (attacker.classname == "explo_box")
			{
				bprint (" blew up\n");
				return;
			}
			if (attacker.solid == SOLID_BSP && attacker != world)
			{
				bprint (" was squished\n");
				return;
			}
			if (targ.deathtype == "falling")
			{
				targ.deathtype = "";
				bprint (" fell to his death\n");
				return;
			}
			if (attacker.classname == "trap_shooter" || attacker.classname == "trap_spikeshooter")
			{
				bprint (" was spiked\n");
				return;
			}
			if (attacker.classname == "fireball")
			{
				bprint (" ate a lavaball\n");
				return;
			}
			if (attacker.classname == "ltrail_start" || attacker.classname == "ltrail_relay")
			{
				bprint (" rode the lightning\n");
				return;
			}
			if (attacker.classname == "pendulum")
			{
				bprint (" was cleaved in two\n");
				return;
			}
			if (attacker.classname == "buzzsaw")
			{
				bprint (" was sliced to pieces\n");
				return;
			}
			if (attacker.classname == "plasma")
			{
				bprint (" was turned to plasma\n");
				return;
			}
			if (attacker.classname == "trigger_changelevel")
			{
				bprint (" tried to leave\n");
				return;
			}

			// hell if I know; he's just dead!!!
			bprint (" died\n");
		}
	}
};
