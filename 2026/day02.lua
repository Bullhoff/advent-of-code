#!/usr/bin/env lua

data_file = data_file or arg[1] or "./data/day02.txt";

local repeating_pattern = "roygbv";

local function get_travel_dist(program)
	local curr = 1;
	for i_=1,(#program*#repeating_pattern) do
		local i = i_ % #repeating_pattern +1;
		if repeating_pattern:sub(i,i) == program:sub(curr,curr) then
			if curr == #program then
				return i_-1+1;
			end;
			curr = curr+1;
		end;
	end;
end;

local function get_best_program(program)
	local program_arr={};
	for i=1,#program do
		program_arr[i]=program:sub(i,i);
	end;
	table.sort(program_arr, function(a, b)
		if a == b then return false;end;
		if a == "r" then return true; end;
		if b == "r" then return false; end;
		return repeating_pattern:find(a) > repeating_pattern:find(b);
	end);
	program="";
	for i, v in ipairs(program_arr) do
		program = program .. program_arr[i];
	end;
	return program;
end;

local line = io.lines(data_file)();

part1 = get_travel_dist(line);
part2 = get_travel_dist(get_best_program(line));

