// Bot Warfare 2.4.1-XenonSE: entry script of the CodXe (Modern Warfare 3, Xbox 360, TU24) port of IW5 Bot Warfare
// by INeedGames / INeedBots: https://github.com/ineedbots/iw5_bot_warfare
// Based on the first Xbox 360 port, 2.4.1-xenon, by Michael Oliver (codxenon):
// https://github.com/codxenon/iw5-bot-warfare-xenon
// License: the original has no license file; its README allows using, hosting, modifying and merging the code
// with credit. All credit for Bot Warfare goes to INeedGames and the people named in its README.
//
// This file is the port's own. It takes the place of the port's earlier start-up, which replaced the stock
// callback script (308) and used the four scripts scripts/mp/bots, bots_adapter_codxe, bots_menu and
// bots_wp_editor:
// - CodXe calls init() of every script under scripts/ in mod.ff after the game mode has started, at each map
//   start, fast_restart and round switch, so no stock script is replaced;
// - the adapter (Bot Warfare's builtins on CodXe's script functions) is the one of bots_adapter_codxe, unchanged;
// - port: a line in the message feed when the map has no waypoints;
// - port: less script work per bot and server frame (bots_port_perf, xenon.4 and xenon.5), by replacing whole
//   functions of Bot Warfare with replacefunc;
// - port: realistic names, ranks, prestige, titles, emblems (port_set_identity) and clan tags (CodXe);
// - port: the host menu (port_menu_*): two pages, four themes, presets, fill lobby (also 6v6 and 9v9), humans vs
//   bots, rebalance, freeze, kick a chosen bot, names on or off, save as default.
// Bot Warfare's own scripts (maps/mp/bots/...) are in the same mod.ff, unchanged.

init()
{
	// port: once per level (level is new at every map start and fast_restart)
	if ( isdefined( level.bw_codxe_started ) )
		return;

	level.bw_codxe_started = true;

	level.bot_builtins = [];
	level.bot_builtins[ "printconsole" ] = ::do_printconsole;
	level.bot_builtins[ "fileexists" ] = ::do_fileexists;
	level.bot_builtins[ "fs_fopen" ] = ::do_fs_fopen;
	level.bot_builtins[ "fs_fclose" ] = ::do_fs_fclose;
	level.bot_builtins[ "fs_readline" ] = ::do_fs_readline;
	level.bot_builtins[ "fs_writeline" ] = ::do_fs_writeline;
	level.bot_builtins[ "botaction" ] = ::do_botaction;
	level.bot_builtins[ "botstop" ] = ::do_botstop;
	level.bot_builtins[ "botmovement" ] = ::do_botmovement;
	level.bot_builtins[ "botmeleeparams" ] = ::do_botmeleeparams;
	level.bot_builtins[ "botremoteangles" ] = ::do_botremoteangles;
	level.bot_builtins[ "botangles" ] = ::do_botangles;

	// port: Bot Warfare hands out the names of botnames.txt in file order and keeps its place in this dvar, which
	// is empty after every launch. Start at a random place, so a launch does not always bring the same first names.
	if ( getdvar( "temp_dvar_bot_name_cursor" ) == "" )
		setdvar( "temp_dvar_bot_name_cursor", randomint( 30000 ) );

	// port: Bot Warfare's default gives every bot the prestige of the first player; -2 is its own "random" setting.
	if ( getdvar( "bots_loadout_prestige" ) == "" )
		setdvar( "bots_loadout_prestige", -2 );

	// port (xenon.7): 1 the port's rank, prestige, title and emblem for each bot (port_set_identity); 0 Bot Warfare's.
	if ( getdvar( "bots_port_identity" ) == "" )
		setdvar( "bots_port_identity", 1 );

	// port: less script work per bot (replacefunc, CodXe function number 0x9E). Read at each map start.
	// 0 Bot Warfare as shipped; 1 the target thread spread over the server frames (port_target); 2 and the cheap
	// checks first (port_target_loop); 3 and the replacements of port_init_perf3 that bots_port_perf_mask selects
	// (one bit each, see there). xenon.5 and xenon.6 made 3 the default and the server stopped at the first bot join
	// on the console, so 2 stays the default until the console has proven 3.
	if ( getdvar( "bots_port_perf" ) == "" )
		setdvar( "bots_port_perf", 2 );

	if ( getdvar( "bots_port_perf_mask" ) == "" )
		setdvar( "bots_port_perf_mask", 6399 );

	// port (xenon.8): bots_port_opt, one bit each, read at map start with bots_port_perf 1 or more (0 is Bot Warfare
	// as shipped, with none of them):
	//   1 the target search asks CodXe for the players in the bot's view (botcandidates) and looks only at those and
	//     the targets it already tracks (needs bots_port_perf 2 and a CodXe with botnative 1; else the full loop)
	//   2 bot_lookat -> port_lookat: the look aim_loop starts every frame done by CodXe (botlookat: the same maths,
	//     the steps taken after each think, no waiting script thread); without it, or in third person, Bot Warfare's
	//     own look (port_lookat_script)
	//   4 the vest box list (auditmodels, every frame for the level, bots or not) twice a second
	//   8 the open Bot Warfare menu rebuilds its option texts four times a second instead of every frame
	//  16 (xenon.9) the team and class polls of _bot_script (every frame for every bot, alive or dead, for the whole
	//     match) look twice a second once the team and class are set (port_teamwatch, port_classwatch; level 3 mask
	//     bits 32 and 64 since xenon.5, run on the console with xenon.6b)
	//  64 (xenon.9) the bone tests of the target search done by CodXe in one call per player (botcansee: tag
	//     positions, sight trace, then bullet trace, as port_checktraceforbone; needs CodXe botnative 2)
	// 128 (xenon.9) the movement, aim and last stand threads of each bot as one thread (level 3 mask bits 1, 2 and 4,
	//     port_bot_thread: the same work in the same frames with fewer thread wakes; run on the console with
	//     xenon.6b); not with bots_port_perf 3, where the mask decides
	if ( getdvar( "bots_port_opt" ) == "" )
		setdvar( "bots_port_opt", 223 );

	level.bw_port_perf = getdvarint( "bots_port_perf" );
	level.bw_port_opt = 0;
	level.bw_port_native = -1;
	level.bw_port_native_bones = 0;
	level.bw_port_ncand = 0;
	level.bw_port_v0 = port_vec( 0, 0, 0 );

	if ( level.bw_port_perf > 0 )
	{
		level.bw_port_opt = getdvarint( "bots_port_opt" );
		_func_09E( maps\mp\bots\_bot_internal::target, ::port_target );
	}

	if ( port_bit( level.bw_port_opt, 2 ) || level.bw_port_perf > 2 )
		port_init_look_dvars();

	if ( level.bw_port_perf > 2 )
		port_init_perf3( getdvarint( "bots_port_perf_mask" ) );

	port_init_opt( level.bw_port_opt );

	// port (2.4.1-XenonSE): the menu's own settings. bots_port_addn the number "Add bots" adds (1); bots_port_fill
	// Fill lobby 0-5 (Off, 4, 6, 8, 6v6, 9v9); bots_port_hvb humans vs bots (0); bots_port_freeze bots held still
	// (0, not saved); bots_port_names names and clan tags (1). Then the settings saved with "Save as default", once
	// per launch, before Bot Warfare sets its own defaults.
	if ( getdvar( "bots_port_menu" ) == "" )
		setdvar( "bots_port_menu", 1 );

	if ( getdvar( "bots_menu_theme" ) == "" )
		setdvar( "bots_menu_theme", 0 );

	if ( getdvar( "bots_port_addn" ) == "" )
		setdvar( "bots_port_addn", 1 );

	if ( getdvar( "bots_port_fill" ) == "" )
		setdvar( "bots_port_fill", 0 );

	if ( getdvar( "bots_port_hvb" ) == "" )
		setdvar( "bots_port_hvb", 0 );

	if ( getdvar( "bots_port_freeze" ) == "" )
		setdvar( "bots_port_freeze", 0 );

	if ( getdvar( "bots_port_names" ) == "" )
		setdvar( "bots_port_names", 1 );

	port_load_defaults();
	port_names_apply();

	// port (2.4.1-XenonSE): Bot Warfare's add_bot, with plain names and no clan tag when bots_port_names is 0
	_func_09E( maps\mp\bots\_bot::add_bot, ::port_add_bot );

	level thread maps\mp\bots\_bot::init();
	// port (2.4.1-XenonSE): Freeze bots and Humans vs bots
	level thread port_bots_loop();

	// port (xenon.16): the port's host menu (port_menu_*), with themes (bots_menu_theme). bots_port_menu 0 (read at
	// map start) gives Bot Warfare's own menu.
	if ( getdvarint( "bots_port_menu" ) )
		level thread port_menu_init();
	else
		level thread maps\mp\bots\_menu::init();

	level thread maps\mp\bots\_wp_editor::init();

	level thread note_missing_waypoints();
	level thread show_bot_ranks();
}

// port: the game shows the rank and prestige a player had when he connected (stock _rank, onPlayerConnect). With
// CodXe's addtestclient a bot has connected before Bot Warfare gives it its rank and prestige, so the scoreboard
// would show every bot with the rank of an empty profile. Once Bot Warfare has set them, they are put on show.
show_bot_ranks()
{
	for ( ;; )
	{
		level waittill( "connected", player );

		player thread show_bot_rank();
	}
}

show_bot_rank()
{
	self endon( "disconnect" );

	// xenon.14: at the end of the connect frame, not a second later. Bot Warfare's add_bot marks the bot and sets
	// its rank in that frame; the scoreboard's record of a bot (party member record, 0x8218E360) is filled from
	// the client info only once, while its name is empty, from the first snapshot that has the bot. With "wait 1"
	// it kept the rank and prestige the bot had in that first snapshot, whatever setrank gave later.
	waittillframeend;

	if ( !isdefined( self.pers[ "isBot" ] ) || !self.pers[ "isBot" ] )
		return;

	// port (xenon.7): once per bot (pers stays over map changes), a rank, prestige, title and emblem like a real
	// player's in place of Bot Warfare's. bots_port_identity 0 keeps Bot Warfare's.
	if ( !isdefined( self.pers[ "bw_port_identity" ] ) && getdvarint( "bots_port_identity" ) )
	{
		self.pers[ "bw_port_identity" ] = 1;
		self port_set_identity();
	}

	xp = self getplayerdata( "experience" );
	rank = self maps\mp\gametypes\_rank::getrankforxp( xp );
	prestige = self getplayerdata( "prestige" );

	if ( isdefined( self.pers[ "rank" ] ) && self.pers[ "rank" ] == rank && isdefined( self.pers[ "prestige" ] ) && self.pers[ "prestige" ] == prestige )
		return;

	self.pers[ "rankxp" ] = xp;
	self.pers[ "rank" ] = rank;
	self.pers[ "prestige" ] = prestige;
	self setrank( rank, prestige );
}

// port (xenon.7): Bot Warfare gives a bot a rank around the players' (normal distribution, so at a host of level 80
// nearly every bot is 70 to 80), a prestige from 0 to 11 with the same chance each, and a title and an emblem from
// every row of the tables, the ones no player of that rank can have among them. This takes the place of those four.
// Prestige: u*u spread over 0 to 10 (xenon.15: no prestige above 10), so about one bot in four is
// prestige 0. Level: prestige 0 from 15 to 80, a prestiged player anywhere from 1 to 80, the middle levels most
// likely. 10 bots in 100 go straight to prestige 10 level 80, and level 80 is taken by 20 in 100 at prestige 0, 30
// in 100 when prestiged and 80 in 100 at prestige 10: prestige 10 level 80 about 13 bots in 100 (1 to 3 in a lobby
// of 17), level 80 about 37 in 100. Called once per bot at the end of its connect frame; a few table lookups.
port_set_identity()
{
	max_prestige = 10;

	if ( isdefined( level.maxprestige ) && level.maxprestige < 10 )
		max_prestige = level.maxprestige;

	top = randomint( 100 ) < 10;
	u = randomfloat( 1 );
	prestige = int( ( max_prestige + 1 ) * u * u );

	if ( top || prestige > max_prestige )
		prestige = max_prestige;

	max_rank = 79;

	if ( isdefined( level.maxrank ) )
		max_rank = level.maxrank;

	at_top = 20;

	if ( prestige > 0 )
		at_top = 30;

	if ( prestige > 0 && prestige == max_prestige )
		at_top = 80;

	// rank is the table row: level - 1
	if ( top || randomint( 100 ) < at_top )
		rank = max_rank;
	else if ( prestige == 0 )
		rank = 14 + int( ( max_rank - 14 + 1 ) * ( randomfloat( 1 ) + randomfloat( 1 ) ) / 2 );
	else
		rank = int( ( max_rank + 1 ) * ( randomfloat( 1 ) + randomfloat( 1 ) ) / 2 );

	if ( rank > max_rank )
		rank = max_rank;

	self setplayerdata( "experience", maps\mp\gametypes\_rank::getrankinfominxp( rank ) );
	self setplayerdata( "prestige", prestige );
	self setplayerdata( "cardTitle", port_pick_title( rank + 1, prestige ) );
	self setplayerdata( "cardIcon", port_pick_icon( rank + 1, prestige ) );
}

// A title row a player of this level and prestige can have, from mp/cardTitleTable.csv (column 0 name, 6 the
// challenge that unlocks it, 7 its group). Up to ten random rows are tried; else the default title (row 0).
port_pick_title( level_num, prestige )
{
	for ( i = 0; i < 10; i++ )
	{
		row = randomint( 520 );
		name = tablelookupbyrow( "mp/cardTitleTable.csv", row, 0 );

		if ( name.size < 11 || getsubstr( name, 0, 10 ) != "cardtitle_" )
			continue;

		challenge = tablelookupbyrow( "mp/cardTitleTable.csv", row, 6 );
		group = tablelookupbyrow( "mp/cardTitleTable.csv", row, 7 );

		if ( port_card_allowed( name, 10, challenge, group, level_num, prestige ) )
			return row;
	}

	return 0;
}

// An emblem row a player of this level and prestige can have, from mp/cardIconTable.csv (column 0 name, 1 the
// image, 2 the challenge). A prestiged bot shows its own prestige emblem one time in three, as many players do.
port_pick_icon( level_num, prestige )
{
	if ( prestige > 0 && randomint( 3 ) == 0 )
	{
		row = tablelookuprownum( "mp/cardIconTable.csv", 0, "cardicon_mw3_prestige" + prestige );

		if ( isdefined( row ) && row > 0 )
			return row;
	}

	for ( i = 0; i < 10; i++ )
	{
		row = randomint( 360 );
		name = tablelookupbyrow( "mp/cardIconTable.csv", row, 0 );

		if ( name.size < 10 || getsubstr( name, 0, 9 ) != "cardicon_" )
			continue;

		challenge = tablelookupbyrow( "mp/cardIconTable.csv", row, 2 );
		group = "";

		// rank emblems (image rank_...) come with the ranks: rows 1 to 22 cover the 80 levels in order
		image = tablelookupbyrow( "mp/cardIconTable.csv", row, 1 );

		if ( challenge == "" && image.size > 5 && getsubstr( image, 0, 5 ) == "rank_" )
		{
			if ( prestige > 0 || row * 80 <= level_num * 22 )
				return row;

			continue;
		}

		if ( port_card_allowed( name, 9, challenge, group, level_num, prestige ) )
			return row;
	}

	return 0;
}

// Whether a player of this level and prestige can have a title or emblem with this challenge and group.
port_card_allowed( name, prefix, challenge, group, level_num, prestige )
{
	// Elite titles and the like (challenge "# ..."), except weapon level titles
	if ( challenge != "" && getsubstr( challenge, 0, 1 ) == "#" )
		return challenge == "# weapon" && ( prestige > 0 || level_num >= 20 );

	// ch_prestige, ch_prestige_2, ...: that prestige; ch_prPurchase_...: bought with prestige tokens
	if ( challenge == "ch_prestige" )
		return prestige >= 1;

	if ( challenge.size > 12 && getsubstr( challenge, 0, 12 ) == "ch_prestige_" )
		return prestige >= int( getsubstr( challenge, 12 ) );

	if ( challenge.size > 13 && getsubstr( challenge, 0, 13 ) == "ch_prPurchase" )
		return prestige >= 1;

	if ( group == "LEVEL UP" )
	{
		// cardtitle_20 ... cardtitle_70 at that level; cardtitle_20a ... in the first prestige
		if ( getsubstr( name, name.size - 1 ) == "a" )
			return prestige >= 1;

		return prestige > 0 || level_num >= int( getsubstr( name, prefix ) );
	}

	if ( group == "11 - Prestige" )
		return prestige >= 1;

	if ( group == "9 - Elite" || group == "99 - Secret" )
		return prestige > 0 || level_num >= 40;

	if ( challenge != "" )
		return prestige > 0 || level_num >= 10;

	return true;
}

// port: Bot Warfare reports missing waypoints on the PC console only; the Xbox has none.
note_missing_waypoints()
{
	level endon( "game_ended" );

	wait 15;

	if ( !getdvarint( "bots_main" ) || getdvarint( "bots_main_debug" ) )
		return;

	if ( isdefined( level.waypoints ) && level.waypoints.size )
		return;

	for ( i = 0; i < 3; i++ )
	{
		iprintln( "^3Bot Warfare: no waypoints for this map. Bots will not find their way." );
		wait 30;
	}
}

// port: Bot Warfare starts one target thread per bot at spawn. Each wakes every level.bots_target_update_interval
// (0.2 s by default, dvar bots_main_awareness_quality) and traces to every enemy. Bots that spawn in the same frame
// (the start of a match or round) then all trace in the same server frame: one long frame in every four. This thread
// takes its place (replacefunc in init): each bot wakes in the frame of its own client number, so the bots are spread
// evenly over the frames of one interval. A bot is still updated exactly once per interval.
port_target()
{
	self endon( "disconnect" );
	self endon( "spawned_player" );

	slot = self getentitynumber();

	for ( ;; )
	{
		frames = int( level.bots_target_update_interval * 20 + 0.5 );

		if ( frames < 1 )
			frames = 1;

		// frames to wait until the next frame whose number is this bot's
		frame_wait = ( slot % frames ) - ( int( gettime() / 50 ) % frames );

		if ( frame_wait <= 0 )
			frame_wait += frames;

		wait 0.05 * frame_wait;

		if ( !isalive( self ) )
			return;

		if ( self maps\mp\_flashgrenades::isflashbanged() )
			continue;

		if ( level.bw_port_perf > 1 )
			self port_target_loop();
		else
			self maps\mp\bots\_bot_internal::target_loop();
	}
}

// port: Bot Warfare's checkTraceForBone with the sight trace first. The same answer; the bullet trace (and the
// array it returns) is left out when the sight trace already fails.
port_checktraceforbone( eye, bone )
{
	origin = self gettagorigin( bone );

	if ( !isdefined( origin ) )
		return 0;

	if ( !sighttracepassed( eye, origin, 0, undefined ) )
		return 0;

	trace = bullettrace( eye, origin, 0, undefined );
	return trace["fraction"] >= 1.0 || trace["surfacetype"] == "glass";
}

// port: Bot Warfare's target_loop, from gsc-tool's listing of the shipped Xbox script
// (_bot_internal, target_loop), with one change: for a player the three conditions of "can be targeted" are tested in
// the order field of view (or already tracked), smoke (or close), bone traces, where Bot Warfare tests the bone traces
// first. The conditions have no side effects, so the result is the same; an enemy outside the field of view that is
// not tracked costs no trace at all instead of up to six.
// xenon.8 (bots_port_opt 1, CodXe botcandidates): the players looked at are those CodXe finds in the bot's view
// cone (the same field-of-view test, made in the engine for all players at once), the players the bot already
// tracks, and the target given for this frame, instead of every player. A player outside these three is neither
// tracked nor in view, so Bot Warfare's loop did nothing with him (all its conditions fail and it continues). While
// the bot uses a remote the field of view is not tested, and the loop runs over every player as before.
port_target_loop()
{
	var_0 = self geteye();

	if ( isdefined( self.remoteuav ) )
		var_0 = self.remoteuav gettagorigin( "tag_origin" );

	var_1 = gettime();
	var_2 = self getplayerangles();
	var_3 = self.pers["bots"]["skill"]["fov"];
	var_4 = [];
	var_5 = 2147483647;
	var_6 = self.pers["bots"]["skill"]["remember_time"];
	var_7 = self.pers["bots"]["skill"]["init_react_time"];
	var_8 = isdefined( self.bot.target );
	var_9 = self maps\mp\_utility::isusingremote();
	var_10 = issubstr( self getcurrentweapon(), "_thermal" );
	var_11 = undefined;
	var_12 = self playerads();
	var_13 = self.pers["bots"]["skill"]["ads_fov_multi"];

	if ( var_9 )
	{
		if ( isdefined( level._id_18CC ) && level._id_18CC == self )
			var_11 = level.ac130.planemodel;

		if ( isdefined( level._id_18CD ) && isdefined( level._id_18CD.gunner ) && level._id_18CD.gunner == self )
			var_11 = level._id_18CD;
	}

	if ( var_12 > 0 )
		var_3 = var_3 * ( 1 - var_13 * var_12 );

	if ( var_8 && !isdefined( self.bot.target.entity ) )
	{
		self.bot.target = undefined;
		var_8 = 0;
	}

	var_31 = level.players;
	// the first var_32 players of var_31 are in the view cone (CodXe's test), so the script's cone test is left out
	// for them
	var_32 = 0;

	if ( level.bw_port_native < 0 )
		self port_native();

	if ( level.bw_port_native_targets && !var_9 && level.bw_port_native > 0 )
	{
		var_31 = self port_target_list( var_3 );
		var_32 = level.bw_port_ncand;
	}

	var_14 = var_31.size;

	for ( var_15 = -1; var_15 < var_14; var_15++ )
	{
		var_16 = undefined;

		if ( var_15 == -1 )
		{
			if ( !isdefined( self.bot.script_target ) )
				continue;

			var_17 = self.bot.script_target;
			var_18 = var_17 getentitynumber() + "";
			var_19 = distancesquared( self.origin, var_17.origin );
			var_16 = self.bot.targets[var_18];
			var_20 = isdefined( var_16 );
			var_21 = var_17.origin;

			if ( isdefined( self.bot.script_target_offset ) )
				var_21 = var_21 + self.bot.script_target_offset;

			if ( var_10 || maps\mp\bots\_bot_utility::smoketrace( var_0, var_21, level.smokeradius ) && bullettracepassed( var_0, var_21, 0, var_17 ) )
			{
				if ( !var_20 )
				{
					var_16 = self maps\mp\bots\_bot_internal::createtargetobj( var_17, var_1 );
					var_16.offset = self.bot.script_target_offset;
					self.bot.targets[var_18] = var_16;
				}

				self maps\mp\bots\_bot_internal::targetobjupdatetraced( var_16, var_19, var_17, var_1, 1, var_9 );
			}
			else
			{
				if ( !var_20 )
					continue;

				self maps\mp\bots\_bot_internal::targetobjupdatenotrace( var_16 );

				if ( var_16.no_trace_time > var_6 )
				{
					self.bot.targets[var_18] = undefined;
					continue;
				}
			}
		}
		else
		{
			var_22 = var_31[var_15];

			if ( var_22 == self )
				continue;

			var_18 = var_22 getentitynumber() + "";
			var_16 = self.bot.targets[var_18];
			var_19 = distancesquared( self.origin, var_22.origin );

			if ( var_9 )
				var_19 = 0;

			var_20 = isdefined( var_16 );

			if ( level._id_26D9 && self.team == var_22.team || var_22.sessionstate != "playing" || !maps\mp\_utility::isreallyalive( var_22 ) )
			{
				if ( var_20 )
					self.bot.targets[var_18] = undefined;

				continue;
			}

			var_23 = 0;

			// port: in the second case the order of the three conditions (see the comment above the function)
			if ( var_9 )
				var_23 = bullettracepassed( var_0, var_22 gettagorigin( "j_head" ), 0, var_11 ) && !var_22 maps\mp\_utility::_id_27AF( "specialty_blindeye" );
			else
				var_23 = ( var_15 < var_32 || maps\mp\bots\_bot_utility::getconedot( var_22.origin, self.origin, var_2 ) >= var_3 || var_20 && var_16.trace_time ) && ( var_10 || maps\mp\bots\_bot_utility::smoketrace( var_0, var_22.origin, level.smokeradius ) || var_19 < level.bots_maxknifedistance * 4 ) && self port_bones_seen( var_0, var_22 );

			if ( isdefined( self.bot.target_this_frame ) && self.bot.target_this_frame == var_22 )
			{
				self.bot.target_this_frame = undefined;
				var_23 = 1;
			}

			if ( isdefined( self.remoteuav ) && isdefined( var_22._id_2C8B ) )
				var_23 = 0;

			if ( var_23 )
			{
				if ( !var_20 )
				{
					var_16 = self maps\mp\bots\_bot_internal::createtargetobj( var_22, var_1 );
					self.bot.targets[var_18] = var_16;
				}

				self maps\mp\bots\_bot_internal::targetobjupdatetraced( var_16, var_19, var_22, var_1, 0, var_9 );
			}
			else
			{
				if ( !var_20 )
					continue;

				self maps\mp\bots\_bot_internal::targetobjupdatenotrace( var_16 );

				if ( var_16.no_trace_time > var_6 )
				{
					self.bot.targets[var_18] = undefined;
					continue;
				}
			}
		}

		if ( !isdefined( var_16 ) )
			continue;

		if ( var_1 - var_16.time < var_7 )
			continue;

		var_24 = var_1 - var_16.trace_time_time;

		if ( var_24 < var_5 )
		{
			var_4 = [];
			var_5 = var_24;
		}

		if ( var_24 == var_5 )
			var_4[var_18] = var_16;
	}

	if ( var_8 && isdefined( var_4[self.bot.target.entity getentitynumber() + ""] ) )
		return;

	var_25 = 2147483647;
	var_26 = undefined;
	var_27 = getarraykeys( var_4 );

	for ( var_15 = var_27.size - 1; var_15 >= 0; var_15-- )
	{
		var_28 = var_4[var_27[var_15]].dist;

		if ( var_28 > var_25 )
			continue;

		var_25 = var_28;
		var_26 = var_4[var_27[var_15]];
	}

	var_29 = -1;
	var_30 = -1;

	if ( var_8 && isdefined( self.bot.target.entity ) )
		var_29 = self.bot.target.entity getentitynumber();

	if ( isdefined( var_26 ) && isdefined( var_26.entity ) )
		var_30 = var_26.entity getentitynumber();

	if ( var_29 != var_30 )
	{
		self.bot.target = var_26;
		self notify( "new_enemy" );
	}
}

// The players port_target_loop looks at with CodXe's botcandidates: the players in view (in client number order),
// then the tracked players and the target of this frame that are not in view.
port_target_list( var_0 )
{
	var_1 = self getviewmodel( "botcandidates", var_0 );
	level.bw_port_ncand = var_1.size;
	var_2 = getarraykeys( self.bot.targets );

	for ( var_3 = 0; var_3 < var_2.size; var_3++ )
	{
		var_4 = self.bot.targets[var_2[var_3]].entity;

		if ( isdefined( var_4 ) && isplayer( var_4 ) )
			var_1 = port_list_add( var_1, var_4 );
	}

	if ( isdefined( self.bot.target_this_frame ) && isplayer( self.bot.target_this_frame ) )
		var_1 = port_list_add( var_1, self.bot.target_this_frame );

	return var_1;
}

// Bot Warfare's three bone tests of the target search (head, left ankle, right ankle; the first one seen ends them):
// with bit 64, CodXe's botcansee does them in one call (the same tag positions and traces as
// port_checktraceforbone), else port_checktraceforbone for each.
port_bones_seen( var_0, var_1 )
{
	if ( level.bw_port_native_bones )
		return self getviewmodel( "botcansee", var_0, var_1 getentitynumber(), "j_head", "j_ankle_le", "j_ankle_ri" );

	return var_1 port_checktraceforbone( var_0, "j_head" ) || var_1 port_checktraceforbone( var_0, "j_ankle_le" ) || var_1 port_checktraceforbone( var_0, "j_ankle_ri" );
}

port_list_add( var_0, var_1 )
{
	for ( var_2 = 0; var_2 < var_0.size; var_2++ )
	{
		if ( var_0[var_2] == var_1 )
			return var_0;
	}

	var_0[var_0.size] = var_1;
	return var_0;
}

// ---------------------------------------------------------------------------------------------------------------
// port, xenon.5 (bots_port_perf 3): less script work per bot and server frame. Measured on the console with xenon.4
// (Seatown, Team Deathmatch): about 1.7 ms of script time per bot and server frame, nearly none of it in traces.
// Each living bot ran these every frame: the movement thread and the aim thread (each woken twice a frame, once more
// at the end of the frame), a new look thread from the aim thread (five endons and a notify each time), the last
// stand poll, and two polls of _bot_script that wait for a team or class change. Here:
// - port_bot_thread does the work of the movement thread, the aim thread and the last stand poll in one thread,
//   woken the same two times a frame; the aim thread and the poll are not started (port_thread_folded);
// - port_bot_lookat turns the view by the first step at once, without a waiting thread; the steps left are taken by
//   port_bot_thread in the frames in which no new look is given, as Bot Warfare's look thread did;
// - the aim decisions (aim_loop) run every frame while the bot has something to aim at (a target, the place a
//   target was last seen, a javelin spot, a script aim point, a remote) and every second frame otherwise, when the
//   bot only looks along its path (the steps left of the last look are still taken in between);
// - the obstacle traces of the movement run every second frame (jump and crouch at most 50 ms later);
// - updatebones waits for a new enemy without a timeout thread while the bot has no target;
// - the team and class polls of _bot_script look twice a second instead of every frame once the team and class are
//   set (a change still takes effect at the next spawn, as before);
// - the vest box list (auditmodels, every frame for the level) is updated twice a second;
// - bit 256 of bots_port_perf_mask only (port_init_lists, a test bit): the loadout lists Bot Warfare reads from the string
//   tables at every bot join (card titles and icons, weapons, perks, attachments, unlock levels, killstreaks) are
//   read at the first join of the map and kept. In xenon.5 this was part of level 3, with a level thread that read
//   the lists at map start; on the console the server stopped for good at the first bot join, so xenon.6 takes it
//   out of level 3 and drops the map-start reading.
// The results are the same as Bot Warfare's except where said above.
// ---------------------------------------------------------------------------------------------------------------

// bots_port_perf_mask, one bit per replacement (the default 6399 is bits 1 to 128, 2048 and 4096; 256, 512 and
// 1024 are for tests):
//   1 dobotmovement -> port_bot_thread    2 _id_62D9 folded into it (needs 1)    4 onlaststand folded into it (needs 1)
//   8 bot_lookat -> port_bot_lookat       16 updatebones                         32 _bot_script teamwatch
//   64 _bot_script classwatch             128 _bot auditmodels                   256 the loadout lists kept (twelve)
// and two bits that change timing, off in 255 (xenon.6c; xenon.6b always had them):
//   512 the obstacle traces of the movement every second frame (needs 1)
//   1024 the aim decisions of a bot with nothing to aim at every second frame (needs 1 and 2)
// With 255 the replacements do the same work in the same frames as Bot Warfare, only with fewer thread wakes.
// and two that spread work to cap the longest frames:
//   2048 at most two path searches (initastar) in one server frame for all bots; a third waits for the next frame
//   4096 each bot's thinker threads (_bot_script start_bot_threads) start 1 to 10 frames after the match start by
//        client number, instead of all in the frame the prematch ends; their fixed waits then stay spread
// A bit whose replacement is refused (or that needs 1 without it) leaves Bot Warfare's own function running.
port_init_perf3( var_0 )
{
	// Vectors made at run time: xenon.5 and xenon.6 wrote vector constants, which this script's compiler encodes
	// differently from the shipped scripts (the byte before the three numbers); see the README, Fixes.
	level.bw_port_v0 = port_vec( 0, 0, 0 );
	level.bw_port_v25 = port_vec( 0, 0, 25 );
	level.bw_port_v40 = port_vec( 0, 0, 40 );
	level.bw_port_v50 = port_vec( 0, 0, 50 );
	level.bw_port_fold_aim = 0;
	level.bw_port_fold_laststand = 0;
	level.bw_port_half_traces = port_bit( var_0, 512 );
	level.bw_port_half_aim = port_bit( var_0, 1024 );

	if ( port_bit( var_0, 1 ) && _func_09E( maps\mp\bots\_bot_internal::dobotmovement, ::port_bot_thread ) )
	{
		if ( port_bit( var_0, 2 ) && _func_09E( maps\mp\bots\_bot_internal::_id_62D9, ::port_thread_folded ) )
			level.bw_port_fold_aim = 1;

		if ( port_bit( var_0, 4 ) && _func_09E( maps\mp\bots\_bot_internal::onlaststand, ::port_thread_folded ) )
			level.bw_port_fold_laststand = 1;
	}

	// bots_port_opt 2 replaces bot_lookat with CodXe's look (port_init_opt)
	if ( port_bit( var_0, 8 ) && !port_bit( level.bw_port_opt, 2 ) )
		_func_09E( maps\mp\bots\_bot_internal::bot_lookat, ::port_bot_lookat );

	if ( port_bit( var_0, 16 ) )
		_func_09E( maps\mp\bots\_bot_internal::updatebones, ::port_updatebones );

	if ( port_bit( var_0, 32 ) && !port_bit( level.bw_port_opt, 16 ) )
		_func_09E( maps\mp\bots\_bot_script::teamwatch, ::port_teamwatch );

	if ( port_bit( var_0, 64 ) && !port_bit( level.bw_port_opt, 16 ) )
		_func_09E( maps\mp\bots\_bot_script::classwatch, ::port_classwatch );

	if ( port_bit( var_0, 128 ) && _func_09E( maps\mp\bots\_bot::auditmodels, ::port_auditmodels ) )
		level.bw_port_audit_done = 1;

	if ( port_bit( var_0, 256 ) )
		port_init_lists();

	if ( port_bit( var_0, 2048 ) )
		_func_09E( maps\mp\bots\_bot_internal::initastar, ::port_initastar );

	if ( port_bit( var_0, 4096 ) )
		_func_09E( maps\mp\bots\_bot_script::start_bot_threads, ::port_start_bot_threads );
}

// The two dvars the look reads (bots_play_aim, camera_thirdPerson), kept in level and read again twice a second.
port_init_look_dvars()
{
	level.bw_port_play_aim = getdvarint( "bots_play_aim" );
	level.bw_port_thirdperson = getdvarint( "camera_thirdPerson" );
	level thread port_watch_dvars();
}

// bots_port_opt (xenon.8), see init().
port_init_opt( var_0 )
{
	level.bw_port_native_targets = port_bit( var_0, 1 ) && level.bw_port_perf > 1;

	if ( port_bit( var_0, 2 ) )
		_func_09E( maps\mp\bots\_bot_internal::bot_lookat, ::port_lookat );

	if ( port_bit( var_0, 4 ) && !isdefined( level.bw_port_audit_done ) )
		_func_09E( maps\mp\bots\_bot::auditmodels, ::port_auditmodels );

	if ( port_bit( var_0, 8 ) )
		_func_09E( maps\mp\bots\_menu::showoptionon, ::port_showoptionon );

	if ( port_bit( var_0, 16 ) )
	{
		_func_09E( maps\mp\bots\_bot_script::teamwatch, ::port_teamwatch );
		_func_09E( maps\mp\bots\_bot_script::classwatch, ::port_classwatch );
	}

	if ( port_bit( var_0, 128 ) && level.bw_port_perf < 3 )
		port_init_perf3( 7 );
}

// CodXe's native bot methods (botcandidates, botlookat): botnative() returns 1 on a CodXe that has them; an older
// CodXe hands the selector to the stock getviewmodel, which returns a string. Asked once per map, of the first bot.
port_native()
{
	if ( level.bw_port_native < 0 )
	{
		var_0 = self getviewmodel( "botnative" );
		level.bw_port_native = 0;

		if ( isdefined( var_0 ) )
		{
			var_1 = var_0 + "";

			if ( var_1 == "1" )
				level.bw_port_native = 1;
			else if ( var_1 == "2" )
				level.bw_port_native = 2;
		}

		// bit 64: botcansee, from botnative 2 (CodXe IW5 v0.1.0-beta.1)
		level.bw_port_native_bones = port_bit( level.bw_port_opt, 64 ) && level.bw_port_native > 1;
	}

	return level.bw_port_native;
}

// bit 2048: Bot Warfare's initastar, with at most two path searches per server frame for all bots.
port_initastar( var_0 )
{
	for ( ;; )
	{
		if ( !isdefined( level.bw_port_astar_time ) || level.bw_port_astar_time != gettime() )
		{
			level.bw_port_astar_time = gettime();
			level.bw_port_astar_count = 0;
		}

		if ( level.bw_port_astar_count < 2 )
			break;

		wait 0.05;
	}

	level.bw_port_astar_count = level.bw_port_astar_count + 1;
	var_1 = undefined;

	if ( level._id_26D9 )
		var_1 = self.team;

	self.bot.astar = maps\mp\bots\_bot_utility::astarsearch( self.bot.moveorigin, var_0, var_1, self.bot.greedy_path );

	if ( isdefined( var_1 ) )
		self thread maps\mp\bots\_bot_internal::cleanupastar( var_1 );

	return self.bot.astar.size - 1;
}

// bit 4096: Bot Warfare's start_bot_threads, started 1 to 10 frames after the prematch by client number.
port_start_bot_threads()
{
	self endon( "disconnect" );
	level endon( "game_ended" );
	self endon( "death" );
	maps\mp\_utility::_id_274B( "prematch_done" );
	wait 0.05 * ( 1 + self getentitynumber() % 10 );

	if ( getdvarint( "bots_play_killstreak" ) )
	{
		self thread maps\mp\bots\_bot_script::bot_killstreak_think();
		self thread maps\mp\bots\_bot_script::bot_box_think();
		self thread maps\mp\bots\_bot_script::bot_watch_use_remote_turret();
	}

	self thread maps\mp\bots\_bot_script::bot_weapon_think();
	self thread maps\mp\bots\_bot_script::doreloadcancel();

	if ( getdvarint( "bots_play_target_other" ) )
	{
		self thread maps\mp\bots\_bot_script::bot_target_vehicle();
		self thread maps\mp\bots\_bot_script::bot_equipment_kill_think();
		self thread maps\mp\bots\_bot_script::bot_turret_think();
	}

	if ( getdvarint( "bots_play_take_carepackages" ) )
	{
		self thread maps\mp\bots\_bot_script::bot_watch_stuck_on_crate();
		self thread maps\mp\bots\_bot_script::bot_crate_think();
	}

	self thread maps\mp\bots\_bot_script::bot_revenge_think();
	self thread maps\mp\bots\_bot_script::bot_uav_think();
	self thread maps\mp\bots\_bot_script::bot_listen_to_steps();
	self thread maps\mp\bots\_bot_script::follow_target();

	if ( getdvarint( "bots_play_camp" ) )
	{
		self thread maps\mp\bots\_bot_script::bot_think_follow();
		self thread maps\mp\bots\_bot_script::bot_think_camp();
	}

	if ( getdvarint( "bots_play_nade" ) )
	{
		self thread maps\mp\bots\_bot_script::bot_jav_loc_think();
		self thread maps\mp\bots\_bot_script::bot_use_tube_think();
		self thread maps\mp\bots\_bot_script::bot_use_grenade_think();
		self thread maps\mp\bots\_bot_script::bot_use_equipment_think();
		self thread maps\mp\bots\_bot_script::bot_watch_riot_weapons();
		self thread maps\mp\bots\_bot_script::bot_watch_think_mw2();
	}

	if ( getdvarint( "bots_play_obj" ) )
	{
		self thread maps\mp\bots\_bot_script::bot_dom_def_think();
		self thread maps\mp\bots\_bot_script::bot_dom_spawn_kill_think();
		self thread maps\mp\bots\_bot_script::bot_hq();
		self thread maps\mp\bots\_bot_script::bot_cap();
		self thread maps\mp\bots\_bot_script::bot_sab();
		self thread maps\mp\bots\_bot_script::bot_sd_defenders();
		self thread maps\mp\bots\_bot_script::bot_sd_attackers();
		self thread maps\mp\bots\_bot_script::bot_dem_attackers();
		self thread maps\mp\bots\_bot_script::bot_dem_defenders();
		self thread maps\mp\bots\_bot_script::bot_dem_overtime();
		self thread maps\mp\bots\_bot_script::bot_gtnw();
		self thread maps\mp\bots\_bot_script::bot_oneflag();
		self thread maps\mp\bots\_bot_script::bot_arena();
		self thread maps\mp\bots\_bot_script::bot_vip();
		self thread maps\mp\bots\_bot_script::bot_conf();
		self thread maps\mp\bots\_bot_script::bot_grnd();
		self thread maps\mp\bots\_bot_script::bot_tdef();
		self thread maps\mp\bots\_bot_script::bot_infect();
	}
}

port_bit( var_0, var_1 )
{
	return int( var_0 / var_1 ) % 2 == 1;
}

port_vec( var_0, var_1, var_2 )
{
	return ( var_0, var_1, var_2 );
}

// bit 256: Bot Warfare's loadout list functions keep their results for the map.
port_init_lists()
{
	level.bw_port_cache = [];
	_func_09E( maps\mp\bots\_bot_script::getcardtitles, ::port_getcardtitles );
	_func_09E( maps\mp\bots\_bot_script::getcardicons, ::port_getcardicons );
	_func_09E( maps\mp\bots\_bot_script::getprimaries, ::port_getprimaries );
	_func_09E( maps\mp\bots\_bot_script::getsecondaries, ::port_getsecondaries );
	_func_09E( maps\mp\bots\_bot_script::getcamos, ::port_getcamos );
	_func_09E( maps\mp\bots\_bot_script::getreticles, ::port_getreticles );
	_func_09E( maps\mp\bots\_bot_script::getperks, ::port_getperks );
	_func_09E( maps\mp\bots\_bot_script::getkillstreaks, ::port_getkillstreaks );
	_func_09E( maps\mp\bots\_bot_script::getattachmentsforgun, ::port_getattachmentsforgun );
	_func_09E( maps\mp\bots\_bot_script::getunlocklevel, ::port_getunlocklevel );
	_func_09E( maps\mp\bots\_bot_script::getkillsneededforstreak, ::port_getkillsneededforstreak );
	_func_09E( maps\mp\bots\_bot_script::isvalidattachmentcombo, ::port_isvalidattachmentcombo );
}

// The two dvars the look reads, twice a second instead of at every look.
port_watch_dvars()
{
	for ( ;; )
	{
		wait 0.5;
		level.bw_port_play_aim = getdvarint( "bots_play_aim" );
		level.bw_port_thirdperson = getdvarint( "camera_thirdPerson" );
	}
}

// Bot Warfare's _id_62D9 (the aim thread) and onlaststand: their work is done by port_bot_thread.
port_thread_folded()
{
}

// Bot Warfare's dobotmovement, and _id_62D9 and onlaststand when folded (see the comment above port_init_perf3).
port_bot_thread()
{
	self endon( "disconnect" );
	self endon( "spawned_player" );
	var_0 = spawnstruct();
	var_0.wasmantling = 0;
	var_0.i = 0;
	var_0.laststand = 0;
	self.bot.port_look_left = 0;
	var_1 = self getentitynumber();

	for ( ;; )
	{
		wait 0.05;

		if ( !isalive( self ) )
			return;

		// dobotmovement_loop up to its waittillframeend
		if ( isdefined( self.remoteuav ) )
			self.bot.moveorigin = self.remoteuav.origin - level.bw_port_v50;
		else if ( isdefined( self.remotetank ) )
			self.bot.moveorigin = self.remotetank.origin;
		else
			self.bot.moveorigin = self.origin;

		waittillframeend;

		if ( !isalive( self ) )
			return;

		var_2 = ( int( gettime() / 50 ) + var_1 ) % 2 == 0;

		// onlaststand (when folded)
		if ( level.bw_port_fold_laststand )
		{
			var_3 = isdefined( self.laststand ) && self.laststand;

			if ( var_3 && !var_0.laststand )
				self notify( "kill_goal" );

			var_0.laststand = var_3;
		}

		self port_movement( var_0, var_2 || !level.bw_port_half_traces );

		// _id_62D9 (when folded)
		if ( level.bw_port_fold_aim && maps\mp\_utility::gameflag( "prematch_done" ) && !level.gameended && !self.bot.isfrozen && !self maps\mp\_flashgrenades::isflashbanged() )
		{
			if ( var_2 || !level.bw_port_half_aim || self port_aim_engaged() )
				self maps\mp\bots\_bot_internal::aim_loop();
		}

		// the steps left of the last look, in a frame without a new one
		if ( self.bot.port_look_left > 0 && self.bot.port_look_time != gettime() && !level.gameended )
			self port_look_step();

		var_0.i = var_0.i + 0.05;
	}
}

port_aim_engaged()
{
	return isdefined( self.bot.target ) || isdefined( self.bot.after_target ) || isdefined( self.bot.jav_loc ) || isdefined( self.bot.script_aimpos ) || self maps\mp\_utility::isusingremote();
}

// Bot Warfare's dobotmovement_loop after its waittillframeend. var_9: this frame does the obstacle traces.
port_movement( var_0, var_9 )
{
	var_1 = self.bot.moveto;
	var_2 = self getplayerangles();
	var_3 = level.bw_port_v0;

	if ( distancesquared( self.bot.moveorigin, var_1 ) >= 49 )
	{
		var_4 = cos( 0 - var_2[1] );
		var_5 = sin( 0 - var_2[1] );
		var_3 = var_1 - self.bot.moveorigin;
		var_3 = ( var_3[0] * var_4 - var_3[1] * var_5, var_3[0] * var_5 + var_3[1] * var_4, 0 );
		var_3 = vectornormalize( var_3 ) * 127;
		var_3 = ( var_3[0], 0 - var_3[1], 0 );
	}

	if ( self ismantling() )
	{
		var_0.wasmantling = 1;
		self maps\mp\bots\_bot_internal::crouch();
	}
	else if ( var_0.wasmantling )
	{
		var_0.wasmantling = 0;
		self maps\mp\bots\_bot_internal::stand();
	}

	if ( var_9 )
	{
		var_6 = self.origin + level.bw_port_v50;
		var_7 = var_6 + anglestoforward( ( 0, var_2[1], 0 ) ) * 25;
		var_8 = bullettrace( var_6, var_7, 0, self );

		if ( var_8["fraction"] >= 1 )
		{
			// the trace down only when a jump may follow (it has no other use); the same conditions
			if ( var_0.i > 1.5 && !self isonladder() )
			{
				var_8 = bullettrace( var_7, var_7 - level.bw_port_v40, 0, self );

				if ( var_8["fraction"] < 1 && var_8["normal"][2] > 0.9 )
				{
					var_0.i = 0;
					self thread maps\mp\bots\_bot_internal::jump();
				}
			}
		}
		else if ( var_8["surfacetype"] == "glass" )
		{
			if ( var_0.i > 1.5 )
			{
				var_0.i = 0;
				self thread maps\mp\bots\_bot_internal::_id_46C8();
			}
		}
		else if ( !self.bot.climbing && bullettracepassed( var_6 - level.bw_port_v25, var_7 - level.bw_port_v25, 0, self ) )
			self maps\mp\bots\_bot_internal::crouch();
	}

	if ( self.bot.wantsprint && self.bot.issprinting || isdefined( self.bot.knifing_target ) )
		var_3 = ( 127, var_3[1], 0 );

	// botbuiltinbotmovement, straight to CodXe's method (as do_botmovement)
	self getviewmodel( "botmovement", int( var_3[0] ), int( var_3[1] ) );

	if ( isdefined( self.remoteuav ) )
	{
		if ( abs( var_1[2] - self.bot.moveorigin[2] ) > 12 )
		{
			if ( var_1[2] > self.bot.moveorigin[2] )
				self thread maps\mp\bots\_bot_internal::gostand();
			else
				self thread maps\mp\bots\_bot_internal::sprint();
		}
	}
}

// Bot Warfare's bot_lookat without the waiting thread: the first step at once, the steps left in port_bot_thread.
// aim_loop calls it only after the checks of the aim thread (game running, not frozen), in the same frame.
port_bot_lookat( var_0, var_1, var_2, var_3 )
{
	// a new look ends the last one (Bot Warfare: notify "bots_aim_overlap")
	self.bot.port_look_left = 0;

	if ( !level.bw_port_play_aim )
		return;

	if ( !isdefined( var_0 ) )
		return;

	if ( !isdefined( var_3 ) )
		var_3 = 0;

	if ( !isdefined( var_1 ) )
		var_1 = 0.05;

	if ( !isdefined( var_2 ) )
		var_2 = level.bw_port_v0;

	var_4 = int( var_1 * 20 );

	if ( var_4 < 1 )
		var_4 = 1;

	var_5 = self getplayerangles();
	var_6 = self geteye();

	if ( isdefined( self.remoteuav ) )
		var_6 = self.remoteuav gettagorigin( "tag_origin" );

	if ( level.bw_port_thirdperson )
		var_6 = var_6 + self maps\mp\bots\_bot_internal::botgetthirdpersonoffset( var_5 );

	if ( var_3 )
	{
		var_6 = var_6 + self getvelocity() * 0.05 * ( var_4 - 1 );
		var_0 = var_0 + var_2 * 0.05 * ( var_4 - 1 );
	}

	var_7 = vectortoangles( var_0 - var_6 - anglestoforward( var_5 ) );
	var_8 = angleclamp180( var_7[0] - var_5[0] );
	var_8 = var_8 / var_4;
	var_9 = angleclamp180( var_7[1] - var_5[1] );
	var_9 = var_9 / var_4;
	var_5 = ( angleclamp180( var_5[0] + var_8 ), angleclamp180( var_5[1] + var_9 ), 0 );
	// botbuiltinbotangles, straight to CodXe's method (as do_botangles)
	self getviewmodel( "botangles", var_5[0], var_5[1], var_5[2] );
	self.bot.port_look_time = gettime();

	if ( var_4 > 1 )
	{
		self.bot.port_look_angles = var_5;
		self.bot.port_look_delta = ( var_8, var_9, 0 );
		self.bot.port_look_left = var_4 - 1;
	}
}

port_look_step()
{
	var_0 = self.bot.port_look_angles;
	var_1 = self.bot.port_look_delta;
	var_0 = ( angleclamp180( var_0[0] + var_1[0] ), angleclamp180( var_0[1] + var_1[1] ), 0 );
	self.bot.port_look_angles = var_0;
	self.bot.port_look_left = self.bot.port_look_left - 1;
	self getviewmodel( "botangles", var_0[0], var_0[1], var_0[2] );
}

// Bot Warfare's updatebones. Without a target it waits for "new_enemy" alone (target_loop notifies it whenever the
// target changes); Bot Warfare woke at every bone interval, through a new timeout thread each time. It ended at the
// first wake after the bot died; here it ends at the death.
port_updatebones()
{
	self endon( "disconnect" );
	self endon( "spawned_player" );
	self endon( "death" );

	for ( ;; )
	{
		var_0 = self.pers["bots"]["skill"]["bones"];
		var_1 = strtok( var_0, "," );

		while ( var_0 == self.pers["bots"]["skill"]["bones"] )
		{
			if ( isdefined( self.bot.target ) )
				self common_scripts\utility::waittill_any_timeout( self.pers["bots"]["skill"]["bone_update_interval"], "new_enemy" );
			else
				self waittill( "new_enemy" );

			if ( !isalive( self ) )
				return;

			if ( !isdefined( self.bot.target ) )
				continue;

			self.bot.target.bone = common_scripts\utility::random( var_1 );
		}
	}
}

// Bot Warfare's teamwatch; once the team is set it looks twice a second instead of every frame.
port_teamwatch()
{
	self endon( "disconnect" );

	for ( ;; )
	{
		while ( !isdefined( self.pers["team"] ) || !maps\mp\_utility::allowteamchoice() )
			wait 0.05;

		wait 0.1;

		if ( self.team != "axis" && self.team != "allies" )
			self notify( "menuresponse", game["menu_team"], getdvar( "bots_team" ) );

		while ( isdefined( self.pers["team"] ) )
			wait 0.5;
	}
}

// Bot Warfare's classwatch; once the class is set it looks twice a second instead of every frame.
port_classwatch()
{
	self endon( "disconnect" );

	for ( ;; )
	{
		while ( !isdefined( self.pers["team"] ) || !maps\mp\_utility::allowclasschoice() )
			wait 0.05;

		wait 0.5;

		if ( !maps\mp\_utility::_id_2B5F( self._id_2AD8 ) || !isdefined( self.bot_change_class ) )
			self notify( "menuresponse", game["menu_changeclass"], self maps\mp\bots\_bot_script::chooserandomclass() );

		self.bot_change_class = 1;

		while ( isdefined( self.pers["team"] ) && maps\mp\_utility::_id_2B5F( self._id_2AD8 ) && isdefined( self.bot_change_class ) )
			wait 0.5;
	}
}

// Bot Warfare's auditmodels (for the level), twice a second instead of every frame.
port_auditmodels()
{
	level.vest_boxes = [];

	for ( ;; )
	{
		wait 0.5;
		level.vest_boxes = common_scripts\utility::array_removeundefined( level.vest_boxes );
		maps\mp\bots\_bot::auditmodels_loop();
	}
}

// bots_port_opt 2 (xenon.8): Bot Warfare's bot_lookat, which aim_loop starts as a new thread almost every server frame
// for every bot (a notify, five endons, then one step per frame with a wait until the next look ends it). Here
// CodXe's botlookat does the same look: the same checks, the same maths, the first step now and the steps left after
// the bot's next thinks, without a waiting script thread. The thread aim_loop starts ends at once. Without CodXe's
// botlookat, or in third person (the camera offset is the script's), port_lookat_script, Bot Warfare's own look.
port_lookat( var_0, var_1, var_2, var_3 )
{
	if ( level.bw_port_native < 0 )
		self port_native();

	if ( level.bw_port_thirdperson || level.bw_port_native < 1 )
	{
		self port_lookat_script( var_0, var_1, var_2, var_3 );
		return;
	}

	// Bot Warfare's checks; aim_loop runs only after the prematch, so gameflag( "prematch_done" ) holds here.
	if ( level.gameended || self.bot.isfrozen || !level.bw_port_play_aim || !isdefined( var_0 ) )
		return;

	if ( !isdefined( var_1 ) )
		var_1 = 0.05;

	var_4 = self geteye();

	if ( isdefined( self.remoteuav ) )
		var_4 = self.remoteuav gettagorigin( "tag_origin" );

	if ( isdefined( var_3 ) && var_3 )
	{
		if ( !isdefined( var_2 ) )
			var_2 = level.bw_port_v0;

		self getviewmodel( "botlookat", var_0, var_1, var_4, var_2 );
	}
	else
		self getviewmodel( "botlookat", var_0, var_1, var_4 );
}

// Bot Warfare's bot_lookat (gsc-tool's listing of the shipped _bot_internal), unchanged except for its vector constant.
port_lookat_script( var_0, var_1, var_2, var_3 )
{
	self notify( "bots_aim_overlap" );
	self endon( "bots_aim_overlap" );
	self endon( "disconnect" );
	self endon( "death" );
	self endon( "spawned_player" );
	level endon( "game_ended" );

	if ( level.gameended || !maps\mp\_utility::gameflag( "prematch_done" ) || self.bot.isfrozen || !getdvarint( "bots_play_aim" ) )
		return;

	if ( !isdefined( var_0 ) )
		return;

	if ( !isdefined( var_3 ) )
		var_3 = 0;

	if ( !isdefined( var_1 ) )
		var_1 = 0.05;

	if ( !isdefined( var_2 ) )
		var_2 = level.bw_port_v0;

	var_4 = int( var_1 * 20 );

	if ( var_4 < 1 )
		var_4 = 1;

	var_5 = self getplayerangles();
	var_6 = self geteye();

	if ( isdefined( self.remoteuav ) )
		var_6 = self.remoteuav gettagorigin( "tag_origin" );

	var_6 = var_6 + self maps\mp\bots\_bot_internal::botgetthirdpersonoffset( var_5 );

	if ( var_3 )
	{
		var_6 = var_6 + self getvelocity() * 0.05 * ( var_4 - 1 );
		var_0 = var_0 + var_2 * 0.05 * ( var_4 - 1 );
	}

	var_7 = vectortoangles( var_0 - var_6 - anglestoforward( var_5 ) );
	var_8 = angleclamp180( var_7[0] - var_5[0] );
	var_8 = var_8 / var_4;
	var_9 = angleclamp180( var_7[1] - var_5[1] );
	var_9 = var_9 / var_4;

	for ( var_10 = 0; var_10 < var_4; var_10++ )
	{
		var_5 = ( angleclamp180( var_5[0] + var_8 ), angleclamp180( var_5[1] + var_9 ), 0 );
		self maps\mp\bots\_bot_utility::botbuiltinbotangles( var_5 );
		wait 0.05;
	}
}

// port (2.4.1-XenonSE): the host menu. Takes the place of Bot Warfare's _menu (still in mod.ff; bots_port_menu 0
// at map start brings it back). Same buttons as Bot Warfare's: d-pad down opens it, goes back from the second page
// and closes it from the first; LT and RT move; A chooses; d-pad left and right step the value of the row (left
// the previous value, right the next; A on a value row steps to the next value too, except on Add bots, where A
// adds the N bots shown). A panel at the right edge of the screen: a title bar ("Bot Warfare", the version in
// small dim text after it, the bot count on the right), up to eleven rows of a label and a value, a highlight bar
// and a line with the buttons. Rows that d-pad left and right change show their value as "< value >" (Kick a
// bot's value is the bot's own name, with arrows of their own, see port_menu_kickvalue). Two pages:
//   Bot Warfare:   Add bots (N), Kick a bot (name), Confirm kick, Remove all bots, Preset, Difficulty,
//                  Fill lobby, Humans vs bots, Rebalance teams now, More settings (ten rows; the eleventh is empty)
//   More settings: Bot team, Killstreaks, Objectives, Camping, Grenades, Good classes only, Reaction speed,
//                  Freeze bots, Names and clan tags, Theme, Save as default
// While the menu is open weapon switching is turned off (port_menu_noswitch), so d-pad right (the killstreak
// button, +actionslot 4) and d-pad left (+actionslot 3) only change the menu.
// The settings are Bot Warfare's dvars (and a few of the port's, bots_port_*); the rest of Bot Warfare's dvars stay
// available. Four colour themes (dvar bots_menu_theme, the Theme row cycles them). A row is greyed while another
// setting decides it (Bot team while Fill lobby is 6v6 or 9v9, or while Humans vs bots is on).
// HUD work is kept small, as in the rx_menu port: 31 elements while open and none while closed; moving the cursor
// moves the highlight bar and changes two rows' colours and sends no text; a row's text is sent only when it
// differs from what the row shows; the bot count and the bot to kick are looked at twice a second and sent when
// they change. The buttons only leave a note (port_menu_key); everything that touches the HUD runs in the menu's own
// 0.05 s loop. Feed lines are coloured: green (^2) done, yellow (^3) refused or a warning. No vector constants
// (port_vec).
port_menu_init()
{
	if ( getdvar( "bots_main_menu" ) == "" )
		setdvar( "bots_main_menu", 1 );

	if ( !getdvarint( "bots_main_menu" ) )
		return;

	port_menu_level();

	for ( ;; )
	{
		wait 1;

		// the waypoint editor turns the menu off (bots_main_menu 0)
		if ( !getdvarint( "bots_main_menu" ) )
			return;

		for ( i = level.players.size - 1; i >= 0; i-- )
		{
			player = level.players[i];

			if ( !player maps\mp\bots\_bot_utility::is_host() )
				continue;

			if ( isdefined( player.bwm_init ) )
				continue;

			player.bwm_init = true;
			level.bwm_host = player;
			player thread port_menu_player();
		}
	}
}

// Rows, themes and layout, once per level.
port_menu_level()
{
	level.bwm_rows = 11;
	level.bwm_labels = [];
	level.bwm_ids = [];
	port_menu_row( "main", "Add bots", "addn" );
	port_menu_row( "main", "Kick a bot", "kickpick" );
	port_menu_row( "main", "Confirm kick", "kick" );
	port_menu_row( "main", "Remove all bots", "kickall" );
	port_menu_row( "main", "Preset", "preset" );
	port_menu_row( "main", "Difficulty", "skill" );
	port_menu_row( "main", "Fill lobby", "fill" );
	port_menu_row( "main", "Humans vs bots", "hvb" );
	port_menu_row( "main", "Rebalance teams now", "rebal" );
	port_menu_row( "main", "More settings", "more" );
	port_menu_row( "more", "Bot team", "team" );
	port_menu_row( "more", "Killstreaks", "streaks" );
	port_menu_row( "more", "Objectives", "obj" );
	port_menu_row( "more", "Camping", "camp" );
	port_menu_row( "more", "Grenades", "nade" );
	port_menu_row( "more", "Good classes only", "good" );
	port_menu_row( "more", "Reaction speed", "aware" );
	port_menu_row( "more", "Freeze bots", "freeze" );
	port_menu_row( "more", "Names and clan tags", "names" );
	port_menu_row( "more", "Theme", "theme" );
	port_menu_row( "more", "Save as default", "save" );

	level.bwm_version = "2.4.1-XenonSE";
	level.bwm_hint = [];
	level.bwm_hint["main"] = "[{+speed_throw}][{+attack}] move  [{+actionslot 3}][{+actionslot 4}] change  [{+gostand}] select  [{+actionslot 2}] close";
	level.bwm_hint["more"] = "[{+speed_throw}][{+attack}] move  [{+actionslot 3}][{+actionslot 4}] change  [{+gostand}] select  [{+actionslot 2}] back";

	// Add bots: the numbers d-pad left and right step through (all of them, wrapping; A adds what fits)
	level.bwm_addn = [];
	for ( i = 0; i < 17; i++ )
		level.bwm_addn[i] = i + 1;

	// panel, its opacity, title bar, highlight bar, row text, selected row text, value text, title text, button line
	// and version, greyed row
	level.bwm_pal = [];
	port_menu_theme( "Dark", port_vec( 0.07, 0.07, 0.09 ), 0.85, port_vec( 0.17, 0.17, 0.21 ), port_vec( 0.32, 0.33, 0.40 ),
		port_vec( 0.80, 0.81, 0.85 ), port_vec( 1, 1, 1 ), port_vec( 0.62, 0.66, 0.74 ), port_vec( 1, 1, 1 ), port_vec( 0.55, 0.57, 0.62 ),
		port_vec( 0.40, 0.41, 0.45 ) );
	port_menu_theme( "CodXe", port_vec( 0.03, 0.08, 0.05 ), 0.85, port_vec( 0.05, 0.32, 0.16 ), port_vec( 0.10, 0.52, 0.26 ),
		port_vec( 0.78, 0.90, 0.82 ), port_vec( 1, 1, 1 ), port_vec( 0.52, 0.95, 0.66 ), port_vec( 0.85, 1, 0.90 ), port_vec( 0.50, 0.66, 0.56 ),
		port_vec( 0.33, 0.44, 0.37 ) );
	port_menu_theme( "Blue", port_vec( 0.04, 0.07, 0.14 ), 0.85, port_vec( 0.09, 0.22, 0.46 ), port_vec( 0.15, 0.40, 0.78 ),
		port_vec( 0.80, 0.86, 0.96 ), port_vec( 1, 1, 1 ), port_vec( 0.55, 0.78, 1 ), port_vec( 1, 1, 1 ), port_vec( 0.52, 0.60, 0.74 ),
		port_vec( 0.36, 0.42, 0.54 ) );
	port_menu_theme( "Contrast", port_vec( 0, 0, 0 ), 0.95, port_vec( 1, 0.84, 0 ), port_vec( 1, 0.84, 0 ),
		port_vec( 1, 1, 1 ), port_vec( 0, 0, 0 ), port_vec( 1, 0.84, 0 ), port_vec( 0, 0, 0 ), port_vec( 1, 1, 1 ),
		port_vec( 0.50, 0.50, 0.50 ) );

	// layout, in the 640 x 480 screen, from the right edge (x) and the middle (y) of the safe area
	level.bwm_w = 300;
	level.bwm_right = -24;
	level.bwm_head_h = 28;
	level.bwm_row_h = 20;
	level.bwm_h = level.bwm_head_h + 6 + level.bwm_rows * level.bwm_row_h + 6 + 24;
	level.bwm_top = 0 - int( level.bwm_h / 2 );
	level.bwm_first = level.bwm_top + level.bwm_head_h + 6 + level.bwm_row_h / 2;
	level.bwm_left = level.bwm_right - level.bwm_w + 14;
	level.bwm_vright = level.bwm_right - 14;
	// The title is right-aligned at bwm_title_x and the version starts just after it, so the two never overlap
	// whatever the font's real width; "Bot Warfare" at 1.4 is about 95 units wide.
	level.bwm_title_x = level.bwm_left + 98;
	// Kick a bot: the name (drawn by the game with setplayernamestring) gets "<" and ">" of its own, two static
	// text elements. ">" ends where the other values end; the name ends bwm_kick_gap before it; "<" ends
	// bwm_kick_pad before the name's estimated start (bwm_kick_cw units a character at 1.3: the HUD cannot measure a
	// name). bwm_kick_rx moves all three right (or left, below 0) from where the values end. Tunable on the console
	// without a rebuild: dvars bots_port_kick_rx, bots_port_kick_gap, bots_port_kick_pad and bots_port_kick_cw, read
	// when the menu opens (port_menu_kicklayout).
	level.bwm_kick_rx = 0;
	level.bwm_kick_gap = 12;
	level.bwm_kick_pad = 6;
	level.bwm_kick_cw = 6;
	level.bwm_kick_row = -1;

	for ( i = 0; i < level.bwm_ids["main"].size; i++ )
	{
		if ( level.bwm_ids["main"][i] == "kickpick" )
			level.bwm_kick_row = i;
	}
}

port_menu_row( page, label, id )
{
	if ( !isdefined( level.bwm_labels[page] ) )
	{
		level.bwm_labels[page] = [];
		level.bwm_ids[page] = [];
	}

	level.bwm_labels[page][level.bwm_labels[page].size] = label;
	level.bwm_ids[page][level.bwm_ids[page].size] = id;
}

port_menu_theme( name, panel, alpha, head, bar, text, sel, value, title, hint, dim )
{
	p = [];
	p["name"] = name;
	p["panel"] = panel;
	p["alpha"] = alpha;
	p["head"] = head;
	p["bar"] = bar;
	p["text"] = text;
	p["sel"] = sel;
	p["value"] = value;
	p["title"] = title;
	p["hint"] = hint;
	p["dim"] = dim;
	level.bwm_pal[level.bwm_pal.size] = p;
}

port_menu_player()
{
	self endon( "disconnect" );

	self.bwm_open = false;
	self.bwm_key = undefined;
	self.bwm_main_sel = 0;
	self.bwm_kick = undefined;
	self thread port_menu_key( "+actionslot 2", "menu" );
	self thread port_menu_key( "+speed_throw", "up" );
	self thread port_menu_key( "+attack", "down" );
	self thread port_menu_key( "+gostand", "ok" );
	// d-pad left and right: noted always, used only while this menu is open (below)
	self thread port_menu_key( "+actionslot 3", "left" );
	self thread port_menu_key( "+actionslot 4", "right" );
	self thread port_menu_greet();
	tick = 0;

	for ( ;; )
	{
		wait 0.05;

		if ( self.bwm_open )
		{
			if ( level.gameended )
			{
				self port_menu_close();
				continue;
			}

			tick++;
			self port_menu_freeze( tick % 10 == 0 );

			if ( tick % 10 == 0 )
			{
				self port_menu_count();
				self port_menu_kickrow();
			}
		}

		if ( !isdefined( self.bwm_key ) )
			continue;

		key = self.bwm_key;
		self.bwm_key = undefined;

		if ( key == "menu" )
		{
			if ( level.gameended )
				continue;

			self playlocalsound( "mouse_click" );

			if ( !self.bwm_open )
				self port_menu_open();
			else if ( self.bwm_page != "main" )
				self port_menu_page( "main", self.bwm_main_sel );
			else
				self port_menu_close();

			continue;
		}

		if ( !self.bwm_open )
			continue;

		rows = level.bwm_ids[self.bwm_page].size;

		if ( key == "up" )
		{
			self playlocalsound( "mouse_over" );
			sel = self.bwm_sel - 1;

			if ( sel < 0 )
				sel = rows - 1;

			self port_menu_move( sel );
		}
		else if ( key == "down" )
		{
			self playlocalsound( "mouse_over" );
			sel = self.bwm_sel + 1;

			if ( sel >= rows )
				sel = 0;

			self port_menu_move( sel );
		}
		else if ( key == "ok" )
		{
			self playlocalsound( "mouse_click" );
			self port_menu_choose();
		}
		else if ( key == "left" || key == "right" )
		{
			// only rows with a value; nothing (no sound) on the others
			id = level.bwm_ids[self.bwm_page][self.bwm_sel];

			if ( !port_menu_stepper( id ) )
				continue;

			self playlocalsound( "mouse_over" );

			if ( key == "left" )
				self port_menu_step( id, -1 );
			else
				self port_menu_step( id, 1 );

			self port_menu_labels();
			self port_menu_values();
		}
	}
}

// The game sends these notifies while it runs the player's commands; the thread only notes the key.
port_menu_key( command, key )
{
	self endon( "disconnect" );

	name = "bwm_" + key;
	self notifyonplayercommand( name, command );

	for ( ;; )
	{
		self waittill( name );
		self.bwm_key = key;
	}
}

// Once per launch for the host, not at every map.
port_menu_greet()
{
	self endon( "disconnect" );

	if ( isdefined( self.pers["bwm_greeted"] ) )
		return;

	self.pers["bwm_greeted"] = 1;
	wait 6;
	self iprintln( "^2Bot Warfare: press [{+actionslot 2}] for the bot menu" );

	if ( getdvarint( "bots_port_defaults" ) > 0 )
		self iprintln( "^2Bot Warfare: your saved menu settings are in use" );
}

port_menu_open()
{
	t = getdvarint( "bots_menu_theme" );

	if ( t < 0 || t >= level.bwm_pal.size )
		t = 0;

	self.bwm_theme = t;
	self.bwm_open = true;
	self.bwm_frozen = undefined;
	self.bwm_page = "";
	self.bwm_sel = 0;
	self.bwm_count_text = undefined;
	self.bwm_hint_text = undefined;
	self.bwm_ltxt = [];
	self.bwm_vtxt = [];
	self.bwm_grey = [];
	self.bwm_label = [];
	self.bwm_value = [];

	// 7 elements and 2 per row: 29 (and the 2 arrows of Kick a bot below: 31)
	self.bwm_bg = self port_menu_rect( level.bwm_right, level.bwm_top, level.bwm_w, level.bwm_h, "top", 1 );
	self.bwm_head = self port_menu_rect( level.bwm_right, level.bwm_top, level.bwm_w, level.bwm_head_h, "top", 2 );
	self.bwm_bar = self port_menu_rect( level.bwm_right - 4, level.bwm_first, level.bwm_w - 8, level.bwm_row_h, "middle", 3 );
	self.bwm_title = self port_menu_text( "right", level.bwm_title_x, level.bwm_top + level.bwm_head_h / 2, 1.4, "objective" );
	self.bwm_ver = self port_menu_text( "left", level.bwm_title_x + 7, level.bwm_top + level.bwm_head_h / 2 + 1, 1.0, "default" );
	self.bwm_count = self port_menu_text( "right", level.bwm_vright, level.bwm_top + level.bwm_head_h / 2, 1.1, "objective" );
	self.bwm_hint = self port_menu_text( "left", level.bwm_left, level.bwm_top + level.bwm_h - 12, 1.1, "default" );

	for ( i = 0; i < level.bwm_rows; i++ )
	{
		y = level.bwm_first + i * level.bwm_row_h;
		self.bwm_label[i] = self port_menu_text( "left", level.bwm_left, y, 1.3, "default" );
		self.bwm_value[i] = self port_menu_text( "right", level.bwm_vright, y, 1.3, "default" );
		self.bwm_grey[i] = false;
	}

	// 2 more: the arrows of Kick a bot (31 in all), their text sent once here, shown only while a bot is chosen.
	// Not archived: a player's snapshot carries at most 31 archived HUD elements and the game's own share them, so
	// with 31 archived the last one made (">") was not drawn on the console. Non-archived elements go in the
	// snapshot's other list (they are only left out of the killcam). Sort 11: over the name (10).
	port_menu_kicklayout();
	y = level.bwm_first + level.bwm_kick_row * level.bwm_row_h;
	self.bwm_kl = self port_menu_text( "right", level.bwm_vright, y, 1.3, "default" );
	self.bwm_kr = self port_menu_text( "right", level.bwm_vright, y, 1.3, "default" );
	self.bwm_kl.archived = false;
	self.bwm_kr.archived = false;
	self.bwm_kl.sort = 11;
	self.bwm_kr.sort = 11;
	self.bwm_kl.alpha = 0;
	self.bwm_kr.alpha = 0;
	self.bwm_kl settext( "<" );
	self.bwm_kr settext( ">" );

	self.bwm_title settext( "Bot Warfare" );
	self.bwm_ver settext( level.bwm_version );
	self port_menu_colors();
	self port_menu_page( "main", self.bwm_main_sel );
	self port_menu_count();
	self port_menu_noswitch( true );
	self setblurforplayer( 3, 0.1 );
	self setclientdvar( "compassSize", "0.001" );
}

port_menu_close()
{
	self.bwm_open = false;

	if ( isdefined( self.bwm_label ) )
	{
		for ( i = 0; i < self.bwm_label.size; i++ )
		{
			if ( isdefined( self.bwm_label[i] ) )
				self.bwm_label[i] destroy();

			if ( isdefined( self.bwm_value[i] ) )
				self.bwm_value[i] destroy();
		}
	}

	if ( isdefined( self.bwm_bg ) )
		self.bwm_bg destroy();

	if ( isdefined( self.bwm_head ) )
		self.bwm_head destroy();

	if ( isdefined( self.bwm_bar ) )
		self.bwm_bar destroy();

	if ( isdefined( self.bwm_title ) )
		self.bwm_title destroy();

	if ( isdefined( self.bwm_ver ) )
		self.bwm_ver destroy();

	if ( isdefined( self.bwm_count ) )
		self.bwm_count destroy();

	if ( isdefined( self.bwm_hint ) )
		self.bwm_hint destroy();

	if ( isdefined( self.bwm_kl ) )
		self.bwm_kl destroy();

	if ( isdefined( self.bwm_kr ) )
		self.bwm_kr destroy();

	self.bwm_kl = undefined;
	self.bwm_kr = undefined;
	self.bwm_label = undefined;
	self.bwm_value = undefined;
	self.bwm_bg = undefined;
	self.bwm_head = undefined;
	self.bwm_bar = undefined;
	self.bwm_title = undefined;
	self.bwm_ver = undefined;
	self.bwm_count = undefined;
	self.bwm_hint = undefined;

	// as Bot Warfare's menu leaves the player
	if ( !maps\mp\_utility::gameflag( "prematch_done" ) || level.gameended )
		self freezecontrols( 1 );
	else
		self freezecontrols( 0 );

	self port_menu_noswitch( false );
	self setblurforplayer( 0, 0.1 );
	self setclientdvar( "compassSize", "1" );
}

port_menu_rect( x, y, w, h, aligny, sort )
{
	e = newclienthudelem( self );
	e.horzalign = "right";
	e.vertalign = "middle";
	e.alignx = "right";
	e.aligny = aligny;
	e.x = x;
	e.y = y;
	e.sort = sort;
	e.foreground = true;
	e.hidewheninmenu = true;
	e setshader( "white", w, h );
	return e;
}

port_menu_text( alignx, x, y, scale, font )
{
	e = newclienthudelem( self );
	e.horzalign = "right";
	e.vertalign = "middle";
	e.alignx = alignx;
	e.aligny = "middle";
	e.x = x;
	e.y = y;
	e.font = font;
	e.fontscale = scale;
	e.sort = 10;
	e.foreground = true;
	e.hidewheninmenu = true;
	return e;
}

// As Bot Warfare's menu: the player is held still while the menu is open, except in the air (so he does not hang
// there). Set when it changes, and again every half second in case the game changed it.
port_menu_freeze( again )
{
	freeze = !( !self isonground() && isalive( self ) && maps\mp\_utility::gameflag( "prematch_done" ) && !level.gameended );

	if ( !again && isdefined( self.bwm_frozen ) && self.bwm_frozen == freeze )
		return;

	self.bwm_frozen = freeze;
	self freezecontrols( freeze );

	// a spawn while the menu is open turns weapon switching back on: off again within half a second
	if ( again )
		self port_menu_noswitch( true );
}

// D-pad right is the killstreak button (the game's own action slot 4 switches to the killstreak weapon) and d-pad
// left action slot 3; the menu uses both while it is open. freezecontrols holds the player on the ground only (not
// in the air), so weapon switching is turned off while the menu is open, which keeps both buttons from changing
// the weapon. On close it is turned back on only when the game's own code does not want it off (its counter
// disabledweaponswitch, used by killstreaks and perks, and last stand, which turns it off directly).
port_menu_noswitch( off )
{
	if ( off )
	{
		self disableweaponswitch();
		return;
	}

	if ( isdefined( self.disabledweaponswitch ) && self.disabledweaponswitch > 0 )
		return;

	if ( isdefined( self.laststand ) )
		return;

	self enableweaponswitch();
}

port_menu_colors()
{
	p = level.bwm_pal[self.bwm_theme];
	self.bwm_bg.color = p["panel"];
	self.bwm_bg.alpha = p["alpha"];
	self.bwm_head.color = p["head"];
	self.bwm_bar.color = p["bar"];
	self.bwm_title.color = p["title"];
	self.bwm_ver.color = p["hint"];
	self.bwm_count.color = p["title"];
	self.bwm_hint.color = p["hint"];

	for ( i = 0; i < level.bwm_rows; i++ )
		self port_menu_rowcolor( i );
}

port_menu_rowcolor( i )
{
	p = level.bwm_pal[self.bwm_theme];

	if ( self.bwm_grey[i] )
	{
		self.bwm_label[i].color = p["dim"];
		self.bwm_value[i].color = p["dim"];
	}
	else if ( i == self.bwm_sel )
	{
		self.bwm_label[i].color = p["sel"];
		self.bwm_value[i].color = p["sel"];
	}
	else
	{
		self.bwm_label[i].color = p["text"];
		self.bwm_value[i].color = p["value"];
	}

	// the arrows of Kick a bot take the colour of its value
	if ( i == level.bwm_kick_row && isdefined( self.bwm_kl ) )
	{
		self.bwm_kl.color = self.bwm_value[i].color;
		self.bwm_kr.color = self.bwm_value[i].color;
	}
}

port_menu_page( page, sel )
{
	self.bwm_page = page;
	self port_menu_labels();

	if ( !isdefined( self.bwm_hint_text ) || self.bwm_hint_text != level.bwm_hint[page] )
	{
		self.bwm_hint_text = level.bwm_hint[page];
		self.bwm_hint settext( self.bwm_hint_text );
	}

	self port_menu_values();

	if ( sel >= level.bwm_ids[page].size )
		sel = 0;

	self.bwm_sel = -1;
	self port_menu_move( sel );
}

port_menu_move( sel )
{
	old = self.bwm_sel;
	self.bwm_sel = sel;

	if ( self.bwm_page == "main" )
		self.bwm_main_sel = sel;

	if ( old >= 0 && old < level.bwm_rows )
		self port_menu_rowcolor( old );

	self port_menu_rowcolor( sel );
	self.bwm_bar.y = level.bwm_first + sel * level.bwm_row_h;
}

// Labels: sent only when they differ from what the row shows (they change only with the page). A page with fewer
// rows than the panel leaves the rest empty.
port_menu_labels()
{
	n = level.bwm_ids[self.bwm_page].size;

	for ( i = 0; i < level.bwm_rows; i++ )
	{
		text = "";

		if ( i < n )
			text = level.bwm_labels[self.bwm_page][i];

		if ( !isdefined( self.bwm_ltxt[i] ) || self.bwm_ltxt[i] != text )
		{
			self.bwm_ltxt[i] = text;
			self.bwm_label[i] settext( text );
		}
	}
}

// Values and greyed rows: a text is sent only when it differs from what the row shows; a row is recoloured only
// when it becomes greyed or stops being greyed.
port_menu_values()
{
	n = level.bwm_ids[self.bwm_page].size;

	for ( i = 0; i < level.bwm_rows; i++ )
	{
		if ( i >= n )
		{
			if ( !isdefined( self.bwm_vtxt[i] ) || self.bwm_vtxt[i] != "" )
			{
				self.bwm_vtxt[i] = "";
				self.bwm_value[i] settext( "" );
			}

			continue;
		}

		id = level.bwm_ids[self.bwm_page][i];
		grey = port_menu_grey( id );

		if ( grey != self.bwm_grey[i] )
		{
			self.bwm_grey[i] = grey;
			self port_menu_rowcolor( i );
		}

		if ( id == "kickpick" )
		{
			self port_menu_kickvalue( i );
			continue;
		}

		text = self port_menu_value( id );

		if ( !isdefined( self.bwm_vtxt[i] ) || self.bwm_vtxt[i] != text )
		{
			self.bwm_vtxt[i] = text;
			self.bwm_value[i] settext( text );
			// Kick a bot moves its name element left of its ">"; the other rows end at the usual place
			self.bwm_value[i].x = level.bwm_vright;
		}
	}

	// the second page has no Kick a bot: its arrows are hidden
	if ( self.bwm_page != "main" )
		self port_menu_kickarrows( undefined );
}

// The bot to kick is shown with setplayernamestring (the player's own name, no new string for the HUD), between
// "<" and ">" of their own (port_menu_kickarrows); with no bot, "None" and no arrows. The name's length is part of
// the key, so a bot renamed while chosen moves the "<" too.
port_menu_kickvalue( i )
{
	bot = self port_menu_kickbot();
	key = "-";

	if ( isdefined( bot ) )
		key = "#" + bot getentitynumber() + ":" + bot.name.size;

	if ( isdefined( self.bwm_vtxt[i] ) && self.bwm_vtxt[i] == key )
		return;

	self.bwm_vtxt[i] = key;

	if ( isdefined( bot ) )
	{
		// x set before and after: the name type must not keep the row's usual x
		self.bwm_value[i].x = level.bwm_vright + level.bwm_kick_rx - level.bwm_kick_gap;
		self.bwm_value[i] setplayernamestring( bot );
		self.bwm_value[i].x = level.bwm_vright + level.bwm_kick_rx - level.bwm_kick_gap;
	}
	else
	{
		self.bwm_value[i].x = level.bwm_vright;
		self.bwm_value[i] settext( "None" );
	}

	self port_menu_kickarrows( bot );
}

// The arrows' layout: the defaults from port_menu_level, or the dvars when they are set (640 x 480 units).
port_menu_kicklayout()
{
	if ( getdvar( "bots_port_kick_rx" ) != "" )
		level.bwm_kick_rx = getdvarfloat( "bots_port_kick_rx" );

	if ( getdvar( "bots_port_kick_gap" ) != "" )
		level.bwm_kick_gap = getdvarfloat( "bots_port_kick_gap" );

	if ( getdvar( "bots_port_kick_pad" ) != "" )
		level.bwm_kick_pad = getdvarfloat( "bots_port_kick_pad" );

	if ( getdvar( "bots_port_kick_cw" ) != "" )
		level.bwm_kick_cw = getdvarfloat( "bots_port_kick_cw" );
}

// Shows the arrows of Kick a bot around the bot's name, or hides them (bot undefined). Moves and alpha only; their
// text was sent when the menu opened.
port_menu_kickarrows( bot )
{
	if ( !isdefined( self.bwm_kl ) )
		return;

	if ( !isdefined( bot ) )
	{
		self.bwm_kl.alpha = 0;
		self.bwm_kr.alpha = 0;
		return;
	}

	self.bwm_kr.x = level.bwm_vright + level.bwm_kick_rx;
	self.bwm_kl.x = level.bwm_vright + level.bwm_kick_rx - level.bwm_kick_gap - bot.name.size * level.bwm_kick_cw - level.bwm_kick_pad;
	self.bwm_kl.alpha = 1;
	self.bwm_kr.alpha = 1;
}

// Twice a second while open: the bot to kick may have left.
port_menu_kickrow()
{
	if ( self.bwm_page != "main" )
		return;

	for ( i = 0; i < level.bwm_ids["main"].size; i++ )
	{
		if ( level.bwm_ids["main"][i] == "kickpick" )
			self port_menu_kickvalue( i );
	}
}

// The chosen bot when it is still in the match, else the first bot (or none).
port_menu_kickbot()
{
	if ( isdefined( self.bwm_kick ) && self.bwm_kick maps\mp\bots\_bot_utility::is_bot() )
		return self.bwm_kick;

	bots = maps\mp\bots\_bot_utility::getbotarray();
	self.bwm_kick = undefined;

	if ( bots.size )
		self.bwm_kick = bots[0];

	return self.bwm_kick;
}

// The next bot (dir 1) or the one before (dir -1), wrapping; with none chosen yet, the first (or the last).
port_menu_kicknext( dir )
{
	bots = maps\mp\bots\_bot_utility::getbotarray();

	if ( !bots.size )
	{
		self.bwm_kick = undefined;
		return;
	}

	next = 0;

	if ( dir < 0 )
		next = bots.size - 1;

	for ( i = 0; i < bots.size; i++ )
	{
		if ( isdefined( self.bwm_kick ) && bots[i] == self.bwm_kick )
		{
			next = i + dir;
			break;
		}
	}

	if ( next >= bots.size )
		next = 0;

	if ( next < 0 )
		next = bots.size - 1;

	self.bwm_kick = bots[next];
}

port_menu_count()
{
	n = maps\mp\bots\_bot_utility::getbotarray().size;

	if ( n == 0 )
		text = "No bots";
	else if ( n == 1 )
		text = "1 bot";
	else
		text = n + " bots";

	if ( !isdefined( self.bwm_count_text ) || self.bwm_count_text != text )
	{
		self.bwm_count_text = text;
		self.bwm_count settext( text );
	}
}

port_menu_onoff( dvar )
{
	if ( getdvarint( dvar ) )
		return "On";

	return "Off";
}

// The value a row shows; "< value >" on the rows d-pad left and right change.
port_menu_value( id )
{
	text = self port_menu_value_text( id );

	if ( port_menu_stepper( id ) )
		return "< " + text + " >";

	return text;
}

// The rows d-pad left and right change (Kick a bot too, but its value is drawn by port_menu_kickvalue).
port_menu_stepper( id )
{
	switch ( id )
	{
		case "addn":
		case "kickpick":
		case "preset":
		case "skill":
		case "fill":
		case "hvb":
		case "theme":
		case "team":
		case "streaks":
		case "obj":
		case "camp":
		case "nade":
		case "good":
		case "aware":
		case "freeze":
		case "names":
			return true;
	}

	return false;
}

port_menu_value_text( id )
{
	switch ( id )
	{
		case "addn":
			return port_menu_addn() + "";
		case "preset":
			return port_menu_preset_name();
		case "skill":
			return port_menu_skill_name( getdvarint( "bots_skill" ) );
		case "fill":
			return port_fill_name( getdvarint( "bots_port_fill" ) );
		case "hvb":
			return port_menu_onoff( "bots_port_hvb" );
		case "more":
			return ">";
		case "theme":
			return level.bwm_pal[self.bwm_theme]["name"];
		case "team":
			team = getdvar( "bots_team" );

			if ( team == "allies" )
				return "Allies";

			if ( team == "axis" )
				return "Axis";

			if ( team == "custom" )
				return "Custom";

			return "Auto";
		case "streaks":
			return port_menu_onoff( "bots_play_killstreak" );
		case "obj":
			return port_menu_onoff( "bots_play_obj" );
		case "camp":
			return port_menu_onoff( "bots_play_camp" );
		case "nade":
			return port_menu_onoff( "bots_play_nade" );
		case "good":
			return port_menu_onoff( "bots_loadout_reasonable" );
		case "aware":
			return port_menu_aware_name( getdvarint( "bots_main_awareness_quality" ) );
		case "freeze":
			return port_menu_onoff( "bots_port_freeze" );
		case "names":
			return port_menu_onoff( "bots_port_names" );
	}

	return "";
}

// A row is greyed while another setting decides it.
port_menu_grey( id )
{
	switch ( id )
	{
		case "addn":
			return port_fill_nvn();
		case "team":
			return port_fill_nvn() || getdvarint( "bots_port_hvb" );
		case "hvb":
			return port_fill_nvn() || !level._id_26D9;
		case "rebal":
			return !level._id_26D9 || getdvarint( "bots_port_hvb" );
	}

	return false;
}

// bots_skill: 0 each bot gets a random difficulty when it joins (bots_skill_min to bots_skill_max), 1 to 7 from
// easiest to hardest for every bot, 8 custom (the per-team counts), 9 completely random.
port_menu_skill_name( skill )
{
	switch ( skill )
	{
		case 0:
			return "Mixed";
		case 1:
		case 2:
			return "Easy";
		case 3:
		case 4:
			return "Normal";
		case 5:
		case 6:
			return "Hard";
		case 7:
			return "Expert";
		case 8:
			return "Custom";
		case 9:
			return "Random";
	}

	return "Mixed";
}

// bots_main_awareness_quality: how often a bot looks for targets, 0 every 0.05 s to 4 every 0.8 s
port_menu_aware_name( q )
{
	switch ( q )
	{
		case 0:
			return "Fastest";
		case 1:
			return "Fast";
		case 3:
			return "Slow";
		case 4:
			return "Slowest";
	}

	return "Normal";
}

// Presets: difficulty (bots_skill), camping, grenades and reaction speed (bots_main_awareness_quality) in one go.
//   Casual: Easy, no camping, no grenades, Slow. Normal: Normal, camping, grenades, Normal. Sweaty: Expert, camping,
//   grenades, Fast.
port_menu_preset_name()
{
	skill = getdvarint( "bots_skill" );
	camp = getdvarint( "bots_play_camp" );
	nade = getdvarint( "bots_play_nade" );
	aware = getdvarint( "bots_main_awareness_quality" );

	if ( skill == 2 && !camp && !nade && aware == 3 )
		return "Casual";

	if ( skill == 4 && camp && nade && aware == 2 )
		return "Normal";

	if ( skill == 7 && camp && nade && aware == 1 )
		return "Sweaty";

	return "Custom";
}

port_menu_preset_set( name )
{
	switch ( name )
	{
		case "Casual":
			setdvar( "bots_skill", 2 );
			setdvar( "bots_play_camp", 0 );
			setdvar( "bots_play_nade", 0 );
			setdvar( "bots_main_awareness_quality", 3 );
			self iprintln( "^2Preset Casual: Easy, no camping, no grenades, slow reactions" );
			break;
		case "Normal":
			setdvar( "bots_skill", 4 );
			setdvar( "bots_play_camp", 1 );
			setdvar( "bots_play_nade", 1 );
			setdvar( "bots_main_awareness_quality", 2 );
			self iprintln( "^2Preset Normal: Normal, camping, grenades, normal reactions" );
			break;
		default:
			setdvar( "bots_skill", 7 );
			setdvar( "bots_play_camp", 1 );
			setdvar( "bots_play_nade", 1 );
			setdvar( "bots_main_awareness_quality", 1 );
			self iprintln( "^2Preset Sweaty: Expert, camping, grenades, fast reactions" );
			break;
	}

	maps\mp\bots\_bot::updatetargetupdateinterval();
}

port_menu_toggle( dvar )
{
	setdvar( dvar, !getdvarint( dvar ) );
}

// Add bots: the chosen number (bots_port_addn), one of level.bwm_addn.
port_menu_addn()
{
	n = getdvarint( "bots_port_addn" );

	if ( n < 1 )
		n = 1;

	if ( n > 17 )
		n = 17;

	return n;
}

port_maxclients()
{
	n = getdvarint( "sv_maxclients" );

	if ( n <= 0 || n > 18 )
		n = 18;

	return n;
}

// Free slots: the most players, less those in the match and the bots already asked for.
port_free_slots()
{
	return port_maxclients() - level.players.size - getdvarint( "bots_manage_add" );
}

port_menu_full_line()
{
	pending = getdvarint( "bots_manage_add" );

	if ( pending > 0 )
		return "^3Lobby full (" + level.players.size + "/" + port_maxclients() + ", " + pending + " more bots asked for)";

	return "^3Lobby full (" + level.players.size + "/" + port_maxclients() + ")";
}

// A: on Add bots adds the N bots shown; on another row with a value steps to the next value (as d-pad right);
// on the other rows runs the row.
port_menu_choose()
{
	id = level.bwm_ids[self.bwm_page][self.bwm_sel];

	if ( id == "addn" )
		self port_menu_add();
	else if ( port_menu_stepper( id ) )
		self port_menu_step( id, 1 );
	else
	{
		switch ( id )
		{
			case "kick":
				bot = self port_menu_kickbot();

				if ( !isdefined( bot ) )
				{
					self iprintln( "^3No bots to kick" );
					break;
				}

				name = bot.name;
				self port_menu_kicknext( 1 );

				if ( isdefined( self.bwm_kick ) && self.bwm_kick == bot )
					self.bwm_kick = undefined;

				kick( bot getentitynumber(), "EXE_PLAYERKICKED" );

				if ( port_fill_nvn() )
					self iprintln( "^3Kicked " + name + "; Fill lobby " + port_fill_name( getdvarint( "bots_port_fill" ) ) + " brings in a new bot" );
				else
					self iprintln( "^2Kicked " + name );

				break;
			case "kickall":
				n = maps\mp\bots\_bot_utility::getbotarray().size;

				if ( n == 0 )
				{
					self iprintln( "^3No bots to remove" );
					break;
				}

				if ( getdvarint( "bots_port_fill" ) )
				{
					self notify( "bwm_fill_later" );
					port_fill_apply( 0 );
					self iprintln( "^2Removing all bots; Fill lobby is now Off" );
				}
				else
					self iprintln( "^2Removing all bots" );

				self thread port_menu_kick( n );
				break;
			case "rebal":
				self port_rebalance();
				break;
			case "more":
				self port_menu_page( "more", 0 );
				return;
			case "save":
				if ( port_save_defaults() )
					self iprintln( "^2Saved: new matches and the next launch start with these settings" );
				else
					self iprintln( "^3Could not write scriptdata/bw_defaults.txt: settings kept for this launch only" );

				break;
		}
	}

	self port_menu_labels();
	self port_menu_values();
}

port_menu_slots_line()
{
}

// A on Add bots: N bots (bots_port_addn), or what fits in the free slots.
port_menu_add()
{
	if ( port_fill_nvn() )
	{
		self iprintln( "^3Fill lobby " + port_fill_name( getdvarint( "bots_port_fill" ) ) + " sets the number of bots" );
		return;
	}

	n = port_menu_addn();
	room = port_free_slots();

	if ( room <= 0 )
	{
		self iprintln( port_menu_full_line() );
		return;
	}

	if ( n > room )
	{
		pending = getdvarint( "bots_manage_add" );
		setdvar( "bots_manage_add", pending + room );

		if ( pending > 0 )
			self iprintln( "^3Room for " + room + " of " + n + " (" + pending + " more already on the way): adding " + room );
		else
			self iprintln( "^3Room for " + room + " of " + n + ": adding " + room );

		return;
	}

	setdvar( "bots_manage_add", getdvarint( "bots_manage_add" ) + n );

	if ( n == 1 )
		self iprintln( "^2Adding a bot" );
	else
		self iprintln( "^2Adding " + n + " bots" );
}

// D-pad left (dir -1) or right (dir 1) on a row with a value: the previous or next value, wrapping. A on such a
// row (other than Add bots) does the same as right. On a greyed row the same yellow line as A gave before.
port_menu_step( id, dir )
{
	switch ( id )
	{
		case "addn":
			if ( port_fill_nvn() )
			{
				self iprintln( "^3Fill lobby " + port_fill_name( getdvarint( "bots_port_fill" ) ) + " sets the number of bots" );
				break;
			}

			// the position of the current number (the first list entry not below it), then one step
			n = port_menu_addn();
			k = level.bwm_addn.size - 1;

			for ( i = 0; i < level.bwm_addn.size; i++ )
			{
				if ( level.bwm_addn[i] >= n )
				{
					k = i;
					break;
				}
			}

			k = k + dir;

			if ( k >= level.bwm_addn.size )
				k = 0;

			if ( k < 0 )
				k = level.bwm_addn.size - 1;

			setdvar( "bots_port_addn", level.bwm_addn[k] );
			break;
		case "kickpick":
			if ( !maps\mp\bots\_bot_utility::getbotarray().size )
			{
				self iprintln( "^3No bots to kick" );
				break;
			}

			self port_menu_kicknext( dir );
			break;
		case "preset":
			// Casual, Normal, Sweaty; from Custom right gives Casual, left Sweaty
			name = port_menu_preset_name();

			if ( dir > 0 )
			{
				if ( name == "Casual" )
					self port_menu_preset_set( "Normal" );
				else if ( name == "Normal" )
					self port_menu_preset_set( "Sweaty" );
				else
					self port_menu_preset_set( "Casual" );
			}
			else
			{
				if ( name == "Sweaty" )
					self port_menu_preset_set( "Normal" );
				else if ( name == "Normal" )
					self port_menu_preset_set( "Casual" );
				else
					self port_menu_preset_set( "Sweaty" );
			}

			break;
		case "skill":
			// Mixed (0), Easy (2), Normal (4), Hard (6), Expert (7); 1, 3, 5 count as 2, 4, 6; Custom (8) and
			// Random (9) count as after Expert
			skill = getdvarint( "bots_skill" );
			k = 4;

			if ( skill <= 0 )
				k = 0;
			else if ( skill <= 2 )
				k = 1;
			else if ( skill <= 4 )
				k = 2;
			else if ( skill <= 6 )
				k = 3;
			else if ( skill >= 8 && dir < 0 )
				k = 5;

			k = k + dir;

			if ( k > 4 )
				k = 0;

			if ( k < 0 )
				k = 4;

			switch ( k )
			{
				case 0:
					skill = 0;
					break;
				case 1:
					skill = 2;
					break;
				case 2:
					skill = 4;
					break;
				case 3:
					skill = 6;
					break;
				default:
					skill = 7;
					break;
			}

			setdvar( "bots_skill", skill );

			if ( skill == 0 )
				self iprintln( "^2Mixed difficulty: each bot that joins from now on gets its own" );

			break;
		case "fill":
			f = getdvarint( "bots_port_fill" ) + dir;

			if ( f > 5 )
				f = 0;

			if ( f < 0 )
				f = 5;

			// The row shows the new value at once; the fill itself is applied 1 s after the last press, so stepping
			// from 8 to Off through 6v6 and 9v9 does not start adding bots on the way.
			setdvar( "bots_port_fill", f );

			if ( f >= 4 )
			{
				if ( getdvarint( "bots_port_hvb" ) )
					self iprintln( "^3Humans vs bots is now off" );

				setdvar( "bots_port_hvb", 0 );
				setdvar( "bots_team", "autoassign" );
			}

			self thread port_fill_later( f );
			break;
		case "hvb":
			if ( !level._id_26D9 )
			{
				self iprintln( "^3Humans vs bots needs a team mode" );
				break;
			}

			if ( port_fill_nvn() )
			{
				self iprintln( "^3Fill lobby " + port_fill_name( getdvarint( "bots_port_fill" ) ) + " keeps the teams even: set it to another value first" );
				break;
			}

			if ( getdvarint( "bots_port_hvb" ) )
			{
				setdvar( "bots_port_hvb", 0 );
				setdvar( "bots_team", "autoassign" );
				self iprintln( "^2Humans vs bots off: bots join either team (Rebalance teams now evens them out)" );
			}
			else
			{
				setdvar( "bots_port_hvb", 1 );
				port_hvb_tick();
				self iprintln( "^2Humans vs bots: every player on your team, every bot on the other" );
			}

			break;
		case "theme":
			t = self.bwm_theme + dir;

			if ( t >= level.bwm_pal.size )
				t = 0;

			if ( t < 0 )
				t = level.bwm_pal.size - 1;

			self.bwm_theme = t;
			setdvar( "bots_menu_theme", t );
			self port_menu_colors();
			break;
		case "team":
			if ( port_fill_nvn() )
			{
				self iprintln( "^3Fill lobby " + port_fill_name( getdvarint( "bots_port_fill" ) ) + " keeps Bot team on Auto" );
				break;
			}

			if ( getdvarint( "bots_port_hvb" ) )
			{
				self iprintln( "^3Humans vs bots sets the bot team" );
				break;
			}

			// Auto, Allies, Axis; from another value (custom) right gives Auto, left Axis
			team = getdvar( "bots_team" );

			if ( dir > 0 )
			{
				if ( team == "autoassign" )
					setdvar( "bots_team", "allies" );
				else if ( team == "allies" )
					setdvar( "bots_team", "axis" );
				else
					setdvar( "bots_team", "autoassign" );
			}
			else
			{
				if ( team == "axis" )
					setdvar( "bots_team", "allies" );
				else if ( team == "allies" )
					setdvar( "bots_team", "autoassign" );
				else
					setdvar( "bots_team", "axis" );
			}

			break;
		case "streaks":
			port_menu_toggle( "bots_play_killstreak" );
			break;
		case "obj":
			port_menu_toggle( "bots_play_obj" );
			break;
		case "camp":
			port_menu_toggle( "bots_play_camp" );
			break;
		case "nade":
			port_menu_toggle( "bots_play_nade" );
			break;
		case "good":
			port_menu_toggle( "bots_loadout_reasonable" );
			break;
		case "aware":
			// Fastest (0) to Slowest (4)
			q = getdvarint( "bots_main_awareness_quality" ) + dir;

			if ( q > 4 )
				q = 0;

			if ( q < 0 )
				q = 4;

			setdvar( "bots_main_awareness_quality", q );
			maps\mp\bots\_bot::updatetargetupdateinterval();
			break;
		case "freeze":
			port_menu_toggle( "bots_port_freeze" );

			if ( getdvarint( "bots_port_freeze" ) )
				self iprintln( "^2Bots frozen" );
			else
				self iprintln( "^2Bots move again" );

			break;
		case "names":
			port_menu_toggle( "bots_port_names" );
			port_names_apply();

			if ( getdvarint( "bots_port_names" ) )
				self iprintln( "^2Names and clan tags on for bots that join from now on" );
			else
				self iprintln( "^2Plain names (Bot 1, Bot 2, ...) and no clan tags for bots that join from now on" );

			break;
	}
}

// Bot Warfare's "kick": random bots, a quarter of a second apart.
port_menu_kick( n )
{
	self endon( "disconnect" );

	for ( i = 0; i < n; i++ )
	{
		bot = common_scripts\utility::random( maps\mp\bots\_bot_utility::getbotarray() );

		if ( !isdefined( bot ) )
			break;

		kick( bot getentitynumber(), "EXE_PLAYERKICKED" );
		wait 0.25;
	}
}

// Fill lobby (bots_port_fill): 0 Off, 1 4 players, 2 6, 3 8, 4 6v6 (12), 5 9v9 (18), at most sv_maxclients. 1 to 3
// only add bots up to the number (Bot Warfare's fill, everyone counted). 4 and 5 keep the number: bots join or leave
// as players come and go (bots_manage_fill_kick 1), and the teams stay even (bots_team autoassign with
// bots_team_force 1: Bot Warfare moves a bot when one team has two more players; humans count). Applied at once.
port_fill_apply( f )
{
	if ( f < 0 || f > 5 )
		f = 0;

	n = 0;

	switch ( f )
	{
		case 1:
			n = 4;
			break;
		case 2:
			n = 6;
			break;
		case 3:
			n = 8;
			break;
		case 4:
			n = 12;
			break;
		case 5:
			n = 18;
			break;
	}

	if ( n > port_maxclients() )
		n = port_maxclients();

	setdvar( "bots_port_fill", f );
	setdvar( "bots_manage_fill", n );
	setdvar( "bots_manage_fill_mode", 0 );

	if ( f >= 4 )
	{
		setdvar( "bots_manage_fill_kick", 1 );
		setdvar( "bots_team", "autoassign" );
		setdvar( "bots_team_force", 1 );
		setdvar( "bots_team_mode", 0 );
		setdvar( "bots_port_hvb", 0 );
	}
	else
	{
		setdvar( "bots_manage_fill_kick", 0 );
		setdvar( "bots_team_force", 0 );
	}
}

port_fill_later( f )
{
	self notify( "bwm_fill_later" );
	self endon( "bwm_fill_later" );
	self endon( "disconnect" );

	wait 1;

	port_fill_apply( f );

	if ( f == 0 )
		self iprintln( "^2Fill lobby Off: bots stay, no more are added" );
	else if ( f < 4 )
		self iprintln( "^2Fill lobby: bots join until " + getdvarint( "bots_manage_fill" ) + " players" );
	else
		self iprintln( "^2Fill lobby " + port_fill_name( f ) + ": " + getdvarint( "bots_manage_fill" ) + " players, even teams; bots join and leave as players come and go" );
}

port_fill_nvn()
{
	return getdvarint( "bots_port_fill" ) >= 4;
}

port_fill_name( f )
{
	switch ( f )
	{
		case 1:
			return "4";
		case 2:
			return "6";
		case 3:
			return "8";
		case 4:
			return "6v6";
		case 5:
			return "9v9";
	}

	return "Off";
}

// Rebalance teams now: moves bots from the bigger team to the smaller one until the two differ by at most one
// player (humans count; only bots are moved).
port_rebalance()
{
	if ( !level._id_26D9 )
	{
		self iprintln( "^3Rebalance needs a team mode" );
		return;
	}

	if ( getdvarint( "bots_port_hvb" ) )
	{
		self iprintln( "^3Humans vs bots is on: turn it off first" );
		return;
	}

	allies = 0;
	axis = 0;
	allies_bots = [];
	axis_bots = [];

	for ( i = 0; i < level.players.size; i++ )
	{
		p = level.players[i];

		if ( !isdefined( p.pers["team"] ) )
			continue;

		if ( p.pers["team"] == "allies" )
		{
			allies++;

			if ( p maps\mp\bots\_bot_utility::is_bot() )
				allies_bots[allies_bots.size] = p;
		}
		else if ( p.pers["team"] == "axis" )
		{
			axis++;

			if ( p maps\mp\bots\_bot_utility::is_bot() )
				axis_bots[axis_bots.size] = p;
		}
	}

	moves = int( ( allies - axis ) / 2 );
	from = allies_bots;
	to_axis = true;

	if ( axis > allies )
	{
		moves = int( ( axis - allies ) / 2 );
		from = axis_bots;
		to_axis = false;
	}

	if ( moves <= 0 )
	{
		self iprintln( "^2Teams are already even (" + allies + " v " + axis + ")" );
		return;
	}

	done = 0;

	for ( i = 0; i < moves && i < from.size; i++ )
	{
		if ( to_axis )
			from[i] thread [[ level.axis ]]();
		else
			from[i] thread [[ level.allies ]]();

		done++;
	}

	if ( to_axis )
	{
		allies = allies - done;
		axis = axis + done;
	}
	else
	{
		allies = allies + done;
		axis = axis - done;
	}

	if ( done < moves )
		self iprintln( "^3Moved " + done + " bot(s), no more bots on the bigger team: " + allies + " v " + axis );
	else
		self iprintln( "^2Moved " + done + " bot(s): " + allies + " v " + axis );
}

// Humans vs bots (bots_port_hvb), every 1.5 s while on, in team modes: the host's team is the humans' team, the
// other one the bots' (bots_team, so new bots join it). Players on the wrong team are moved.
port_hvb_tick()
{
	if ( !level._id_26D9 || !isdefined( level.bwm_host ) || !isdefined( level.bwm_host.pers["team"] ) )
		return;

	humans = level.bwm_host.pers["team"];

	if ( humans != "allies" && humans != "axis" )
		return;

	bots = "axis";

	if ( humans == "axis" )
		bots = "allies";

	if ( getdvar( "bots_team" ) != bots )
		setdvar( "bots_team", bots );

	for ( i = 0; i < level.players.size; i++ )
	{
		p = level.players[i];

		if ( !isdefined( p.pers["team"] ) )
			continue;

		team = p.pers["team"];

		if ( team != "allies" && team != "axis" )
			continue;

		want = humans;

		if ( p maps\mp\bots\_bot_utility::is_bot() )
			want = bots;

		if ( team == want )
			continue;

		if ( want == "allies" )
			p thread [[ level.allies ]]();
		else
			p thread [[ level.axis ]]();
	}
}

// Freeze bots (bots_port_freeze) and Humans vs bots, a level thread. While frozen every living bot is held with
// freezecontrols twice a second (a bot that spawns is caught within half a second); turned off, the bots are let
// go once (not before the match has started).
port_bots_loop()
{
	level endon( "game_ended" );

	was = 0;
	tick = 0;

	for ( ;; )
	{
		wait 0.5;
		tick++;
		fz = getdvarint( "bots_port_freeze" );

		if ( fz || was )
		{
			bots = maps\mp\bots\_bot_utility::getbotarray();
			go = maps\mp\_utility::gameflag( "prematch_done" ) && !level.gameended;

			for ( i = 0; i < bots.size; i++ )
			{
				if ( fz )
				{
					if ( isalive( bots[i] ) )
						bots[i] freezecontrols( 1 );
				}
				else if ( go )
					bots[i] freezecontrols( 0 );
			}
		}

		was = fz;

		if ( tick % 3 == 0 && getdvarint( "bots_port_hvb" ) )
			port_hvb_tick();
	}
}

// Names and clan tags (bots_port_names). On: Bot Warfare's names from botnames.txt, and CodXe's clan tags from
// clantags.txt. Off: plain names Bot 1, Bot 2, ... and no clan tag. For bots that join afterwards.
port_names_apply()
{
	if ( getdvarint( "bots_port_names" ) )
		level.bot_names = undefined;
	else
		level.bot_names = [];
}

// Replaces Bot Warfare's add_bot (replacefunc in init). With names on it does what add_bot does: a name from
// getabotname, and CodXe picks the clan tag. With names off: a plain name and an empty clan tag (CodXe's
// addtestclient takes the tag as a second argument).
port_add_bot()
{
	bot = undefined;

	if ( getdvarint( "bots_port_names" ) )
	{
		name = maps\mp\bots\_bot_utility::getabotname();

		if ( isdefined( name ) && name.size >= 3 )
			bot = addtestclient( name );
		else
			bot = addtestclient();
	}
	else
		bot = addtestclient( port_plain_name(), "" );

	if ( isdefined( bot ) )
	{
		bot.pers["isBot"] = 1;
		bot.pers["isBotWarfare"] = 1;
		bot thread maps\mp\bots\_bot::added();
	}
}

// The lowest "Bot n" no player in the match has.
port_plain_name()
{
	for ( n = 1; n < 100; n++ )
	{
		name = "Bot " + n;
		used = false;

		for ( i = 0; i < level.players.size; i++ )
		{
			if ( level.players[i].name == name )
			{
				used = true;
				break;
			}
		}

		if ( !used )
			return name;
	}

	return "Bot";
}

// Save as default: the menu's settings in scriptdata/bw_defaults.txt (CodXe's openfile, "write"; in the mod folder
// that has the file, else in the active mod's), read at the first map of each launch (port_load_defaults). Within a
// launch the dvars keep the settings from match to match anyway. Freeze bots is not saved.
port_saved_dvars()
{
	d = [];
	d[0] = "bots_skill";
	d[1] = "bots_play_camp";
	d[2] = "bots_play_nade";
	d[3] = "bots_main_awareness_quality";
	d[4] = "bots_port_fill";
	d[5] = "bots_port_addn";
	d[6] = "bots_port_hvb";
	d[7] = "bots_team";
	d[8] = "bots_play_killstreak";
	d[9] = "bots_play_obj";
	d[10] = "bots_loadout_reasonable";
	d[11] = "bots_port_names";
	d[12] = "bots_menu_theme";
	return d;
}

port_save_defaults()
{
	f = openfile( "scriptdata/bw_defaults.txt", "write" );

	if ( !isdefined( f ) || f <= 0 )
		return false;

	fprintln( f, "// Bot Warfare " + level.bwm_version + " menu settings (Save as default). Read at the first map of a launch." );
	d = port_saved_dvars();

	for ( i = 0; i < d.size; i++ )
		fprintln( f, d[i] + " " + getdvar( d[i] ) );

	closefile( f );
	setdvar( "bots_port_defaults", d.size );
	return true;
}

// Once per launch, before Bot Warfare sets its defaults. Only the dvars of port_saved_dvars are taken, each within
// its range; any other line is left alone.
port_load_defaults()
{
	if ( getdvar( "bots_port_defaults" ) != "" )
		return;

	setdvar( "bots_port_defaults", 0 );
	f = openfile( "scriptdata/bw_defaults.txt", "read" );

	if ( !isdefined( f ) || f <= 0 )
		return;

	d = port_saved_dvars();
	n = 0;
	fill = -1;

	for ( line = freadln( f ); isdefined( line ); line = freadln( f ) )
	{
		t = strtok( line, " " );

		if ( t.size != 2 )
			continue;

		for ( i = 0; i < d.size; i++ )
		{
			if ( t[0] != d[i] )
				continue;

			if ( port_set_saved( t[0], t[1] ) )
				n++;

			if ( t[0] == "bots_port_fill" )
				fill = getdvarint( "bots_port_fill" );

			break;
		}
	}

	closefile( f );
	setdvar( "bots_port_defaults", n );

	if ( fill >= 0 )
		port_fill_apply( fill );
}

port_set_saved( name, value )
{
	if ( name == "bots_team" )
	{
		if ( value != "autoassign" && value != "allies" && value != "axis" )
			return false;

		setdvar( name, value );
		return true;
	}

	v = int( value );
	lo = 0;
	hi = 1;

	switch ( name )
	{
		case "bots_skill":
			hi = 9;
			break;
		case "bots_main_awareness_quality":
			hi = 4;
			break;
		case "bots_port_fill":
			hi = 5;
			break;
		case "bots_port_addn":
			lo = 1;
			hi = 17;
			break;
		case "bots_menu_theme":
			hi = 3;
			break;
	}

	if ( v < lo || v > hi )
		return false;

	setdvar( name, v );
	return true;
}

// bots_port_opt 8 (xenon.8): Bot Warfare's showoptionon (_menu), the loop of the open menu. Bot Warfare rebuilt all
// options (addoptions: about 40 entries with their dvar values) and set every option text in every server frame
// (0.9 to 2.5 ms of script per frame on the console). Here the texts are rebuilt in the first frame and then every
// fifth frame (four times a second); the controls and the blinking of the selected option stay every frame.
port_showoptionon( var_0 )
{
	self endon( "scrolled" );
	self endon( "disconnect" );
	self endon( "exit" );
	self endon( "bots_kill_menu" );
	var_1 = 0;
	var_4 = 0;

	for ( ;; )
	{
		if ( !self isonground() && isalive( self ) && maps\mp\_utility::gameflag( "prematch_done" ) && !level.gameended )
			self freezecontrols( 0 );
		else
			self freezecontrols( 1 );

		var_5 = var_4 % 5 == 0;

		if ( var_5 )
			self maps\mp\bots\_menu::addoptions();

		if ( self.submenu == "Main" )
		{
			if ( isdefined( self.curs[self.submenu][var_0] ) && isdefined( self.menutext ) && isdefined( self.menutext[self.curs[self.submenu][var_0]] ) )
			{
				self.menutext[self.curs[self.submenu][var_0]].fontscale = 2.0;
				var_2 = ( 6 / 255, 69 / 255, 173 + randomintrange( -5, 5 ) / 255 );

				if ( int( var_1 * 4 ) % 2 )
					var_2 = ( 11 / 255, 0 / 255, 128 + randomintrange( -10, 10 ) / 255 );

				self.menutext[self.curs[self.submenu][var_0]].color = var_2;
			}

			if ( var_5 && isdefined( self.menutext ) )
			{
				for ( var_3 = 0; var_3 < self.option["Name"][self.submenu].size; var_3++ )
				{
					if ( isdefined( self.menutext[var_3] ) )
						self.menutext[var_3] settext( self.option["Name"][self.submenu][var_3] );
				}
			}
		}
		else
		{
			if ( isdefined( self.curs[self.submenu][var_0] ) && isdefined( self.menutexty ) && isdefined( self.menutexty[self.curs[self.submenu][var_0]] ) )
			{
				self.menutexty[self.curs[self.submenu][var_0]].fontscale = 2.0;
				var_2 = ( 6 / 255, 69 / 255, 173 + randomintrange( -5, 5 ) / 255 );

				if ( int( var_1 * 4 ) % 2 )
					var_2 = ( 11 / 255, 0 / 255, 128 + randomintrange( -10, 10 ) / 255 );

				self.menutexty[self.curs[self.submenu][var_0]].color = var_2;
			}

			if ( var_5 && isdefined( self.menutexty ) )
			{
				for ( var_3 = 0; var_3 < self.option["Name"][self.submenu].size; var_3++ )
				{
					if ( isdefined( self.menutexty[var_3] ) )
						self.menutexty[var_3] settext( self.option["Name"][self.submenu][var_3] );
				}
			}
		}

		wait 0.05;
		var_1 = var_1 + 0.05;
		var_4++;
	}
}

// Bot Warfare's list functions of _bot_script, each read once per map and kept in level.bw_port_cache. A list is
// handed out as a copy (script arrays are copied when changed), so callers that change it change their own.
port_getcardtitles()
{
	if ( isdefined( level.bw_port_cache["cardtitles"] ) )
		return level.bw_port_cache["cardtitles"];

	var_0 = [];

	for ( var_1 = 0; var_1 < 600; var_1++ )
	{
		var_2 = tablelookupbyrow( "mp/cardTitleTable.csv", var_1, 0 );

		if ( var_2 == "" )
			continue;

		if ( !issubstr( var_2, "cardtitle_" ) )
			continue;

		var_0[var_0.size] = var_1;
	}

	level.bw_port_cache["cardtitles"] = var_0;
	return var_0;
}

port_getcardicons()
{
	if ( isdefined( level.bw_port_cache["cardicons"] ) )
		return level.bw_port_cache["cardicons"];

	var_0 = [];

	for ( var_1 = 0; var_1 < 400; var_1++ )
	{
		var_2 = tablelookupbyrow( "mp/cardIconTable.csv", var_1, 0 );

		if ( var_2 == "" )
			continue;

		if ( !issubstr( var_2, "cardicon_" ) )
			continue;

		var_0[var_0.size] = var_1;
	}

	level.bw_port_cache["cardicons"] = var_0;
	return var_0;
}

port_getattachmentsforgun( var_0 )
{
	var_5 = "attachments " + var_0;

	if ( isdefined( level.bw_port_cache[var_5] ) )
		return level.bw_port_cache[var_5];

	var_1 = tablelookuprownum( "mp/statStable.csv", 4, var_0 );
	var_2 = [];

	for ( var_3 = 0; var_3 < 10; var_3++ )
	{
		var_4 = tablelookupbyrow( "mp/statStable.csv", var_1, var_3 + 11 );

		if ( var_4 == "" )
		{
			var_2[var_2.size] = "none";
			break;
		}

		var_2[var_2.size] = var_4;
	}

	level.bw_port_cache[var_5] = var_2;
	return var_2;
}

port_getprimaries()
{
	if ( isdefined( level.bw_port_cache["primaries"] ) )
		return level.bw_port_cache["primaries"];

	var_0 = [];

	for ( var_1 = 0; var_1 < 160; var_1++ )
	{
		var_2 = tablelookupbyrow( "mp/statstable.csv", var_1, 2 );

		if ( var_2 != "weapon_assault" && var_2 != "weapon_riot" && var_2 != "weapon_smg" && var_2 != "weapon_sniper" && var_2 != "weapon_lmg" && var_2 != "weapon_shotgun" )
			continue;

		var_3 = tablelookupbyrow( "mp/statstable.csv", var_1, 4 );

		if ( issubstr( var_3, "jugg" ) )
			continue;

		var_0[var_0.size] = var_3;
	}

	level.bw_port_cache["primaries"] = var_0;
	return var_0;
}

port_getsecondaries()
{
	if ( isdefined( level.bw_port_cache["secondaries"] ) )
		return level.bw_port_cache["secondaries"];

	var_0 = [];

	for ( var_1 = 0; var_1 < 160; var_1++ )
	{
		var_2 = tablelookupbyrow( "mp/statstable.csv", var_1, 2 );

		if ( var_2 != "weapon_pistol" && var_2 != "weapon_machine_pistol" && var_2 != "weapon_projectile" )
			continue;

		var_3 = tablelookupbyrow( "mp/statstable.csv", var_1, 4 );

		if ( var_3 == "gl" || issubstr( var_3, "jugg" ) )
			continue;

		var_0[var_0.size] = var_3;
	}

	level.bw_port_cache["secondaries"] = var_0;
	return var_0;
}

port_getcamos()
{
	if ( isdefined( level.bw_port_cache["camos"] ) )
		return level.bw_port_cache["camos"];

	var_0 = [];

	for ( var_1 = 0; var_1 < 15; var_1++ )
	{
		var_2 = tablelookupbyrow( "mp/camoTable.csv", var_1, 1 );

		if ( var_2 == "" )
			continue;

		var_0[var_0.size] = var_2;
	}

	level.bw_port_cache["camos"] = var_0;
	return var_0;
}

port_getreticles()
{
	if ( isdefined( level.bw_port_cache["reticles"] ) )
		return level.bw_port_cache["reticles"];

	var_0 = [];

	for ( var_1 = 0; var_1 < 10; var_1++ )
	{
		var_2 = tablelookupbyrow( "mp/reticletable.csv", var_1, 1 );

		if ( var_2 == "" )
			continue;

		var_0[var_0.size] = var_2;
	}

	level.bw_port_cache["reticles"] = var_0;
	return var_0;
}

port_getperks( var_0 )
{
	var_5 = "perks " + var_0;

	if ( isdefined( level.bw_port_cache[var_5] ) )
		return level.bw_port_cache[var_5];

	var_1 = [];

	for ( var_2 = 0; var_2 < 100; var_2++ )
	{
		var_3 = tablelookupbyrow( "mp/perktable.csv", var_2, 5 );

		if ( var_3 != var_0 )
			continue;

		var_4 = tablelookupbyrow( "mp/perktable.csv", var_2, 1 );

		if ( var_4 == "specialty_uav" )
			continue;

		var_1[var_1.size] = var_4;
	}

	level.bw_port_cache[var_5] = var_1;
	return var_1;
}

port_getkillsneededforstreak( var_0 )
{
	var_1 = "streak kills " + var_0;

	if ( !isdefined( level.bw_port_cache[var_1] ) )
		level.bw_port_cache[var_1] = int( tablelookup( "mp/killstreakTable.csv", 1, var_0, 4 ) );

	return level.bw_port_cache[var_1];
}

port_getkillstreaks()
{
	if ( isdefined( level.bw_port_cache["killstreaks"] ) )
		return level.bw_port_cache["killstreaks"];

	var_0 = [];

	for ( var_1 = 0; var_1 < 65; var_1++ )
	{
		var_2 = tablelookupbyrow( "mp/killstreakTable.csv", var_1, 1 );

		if ( var_2 == "" || var_2 == "none" )
			continue;

		if ( var_2 == "b1" )
			continue;

		if ( var_2 == "sentry" || var_2 == "remote_tank" || var_2 == "nuke" || var_2 == "all_perks_bonus" )
			continue;

		if ( issubstr( var_2, "specialty_" ) && issubstr( var_2, "_pro" ) )
			continue;

		var_0[var_0.size] = var_2;
	}

	level.bw_port_cache["killstreaks"] = var_0;
	return var_0;
}

port_getunlocklevel( var_0 )
{
	var_1 = "unlock " + var_0;

	if ( !isdefined( level.bw_port_cache[var_1] ) )
		level.bw_port_cache[var_1] = int( tablelookup( "mp/unlocktable.csv", 0, var_0, 2 ) );

	return level.bw_port_cache[var_1];
}

port_isvalidattachmentcombo( var_0, var_1 )
{
	var_3 = "combo " + var_0 + " " + var_1;

	if ( isdefined( level.bw_port_cache[var_3] ) )
		return level.bw_port_cache[var_3];

	var_2 = tablelookuprownum( "mp/attachmentCombos.csv", 0, var_0 );
	var_4 = 1;

	if ( tablelookup( "mp/attachmentCombos.csv", 0, var_1, var_2 ) == "no" )
		var_4 = 0;

	level.bw_port_cache[var_3] = var_4;
	return var_4;
}

do_printconsole( s )
{
	println( s );
}

// The files are in the mod folder under scriptdata/ (botnames.txt, waypoints/<map>_wp.csv).
do_fileexists( file )
{
	file = "scriptdata/" + file;
	file_handle = openfile( file, "read" );

	if ( file_handle <= 0 )
	{
		return false;
	}

	closefile( file_handle );
	return true;
}

do_fs_fopen( file, mode )
{
	file = "scriptdata/" + file;
	return openfile( file, mode );
}

do_fs_fclose( file_handle )
{
	return closefile( file_handle );
}

do_fs_readline( file_handle )
{
	return freadln( file_handle );
}

do_fs_writeline( file_handle, contents )
{
	return fprintln( file_handle, contents );
}

do_botaction( action )
{
	self getviewmodel( "botaction", action );
}

do_botstop()
{
	self getviewmodel( "botstop" );
}

do_botmovement( forward, right )
{
	self getviewmodel( "botmovement", forward, right );
}

do_botmeleeparams( entNum, dist )
{
	self getviewmodel( "botmeleeparams", entNum, dist );
}

do_botremoteangles( pitch, yaw )
{
	self getviewmodel( "botremoteangles", pitch, yaw );
}

do_botangles( angles )
{
	self getviewmodel( "botangles", angles[ 0 ], angles[ 1 ], angles[ 2 ] );
}
