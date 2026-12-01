#!/usr/bin/env lua

function main()
	local script_path = (debug.getinfo(2,"S").source:sub(2):match("(.*/)") or "."):sub(0,-2);
	local day = arg[1] or "1";
	if #day <= 2 then day = string.format("day%02d",day); end;
	if #day == 4 then day = string.format("day%02d",day:sub(-1)); end;
	if file_exists(string.format("%s/%s.lua", script_path, day)) then
		package.path = string.format("%s;%s/?.lua;%s/?.lua", package.path, script_path, ".");
		if #arg > 1 and file_exists(arg[2]) then
			data_file = arg[2];
		else
			data_file = day;
			if #arg > 1 and arg[2]:sub(1,1) == "t" then data_file = string.format("_%s",data_file); end;
			data_file = script_path .. "/data/" .. data_file .. ".txt";
		end;
		local start = os.clock();
		require(day);
		local elapsed = os.clock() - start;
		if part1==nil then part1="nil" end;
		if part2==nil then part2="nil" end;
		local C0="\x1b[0m";
		local CANS="\x1b[1m\x1b[38;2;55;195;215m";
		local CDUR="\x1b[38;2;0;215;0m";
		print(string.format("%s\t%s\tpart1="..CANS.."%s"..C0.."\tpart2="..CANS.."%s"..C0.."\t"..CDUR.."%f"..C0.."\t%s\t", os.date("%Y-%m-%d %H:%M:%S"), day, part1, part2, elapsed ,data_file));
	end;
end;

function file_exists(name)
	local f = io.open(name,"r");
	if f ~= nil then io.close(f); end;
	return f ~= nil;
end;

main();

