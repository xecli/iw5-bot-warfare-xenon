init()
{
	level.bot_builtins["printconsole"] = ::do_printconsole;
	level.bot_builtins["fileexists"] = ::do_fileexists;
	level.bot_builtins["fs_fopen"] = ::do_fs_fopen;
	level.bot_builtins["fs_fclose"] = ::do_fs_fclose;
	level.bot_builtins["fs_readline"] = ::do_fs_readline;
	level.bot_builtins["fs_writeline"] = ::do_fs_writeline;
	level.bot_builtins["botaction"] = ::do_botaction;
	level.bot_builtins["botstop"] = ::do_botstop;
	level.bot_builtins["botmovement"] = ::do_botmovement;
	level.bot_builtins["botmeleeparams"] = ::do_botmeleeparams;
	level.bot_builtins[ "botremoteangles" ] = ::do_botremoteangles;
	level.bot_builtins[ "botangles" ] = ::do_botangles;
}

do_printconsole( s )
{
	println( s );
}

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
