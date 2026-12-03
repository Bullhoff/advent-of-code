#!/usr/bin/env lua

data_file = data_file or arg[1] or "./data/day03.txt";

local lines = {}
for line in io.lines(data_file) do
	lines[#lines+1] = {};
	for x=1, #line do
		lines[#lines][#lines[#lines]+1] = line:sub(x,x) == "#";
	end;
end;

part1=0;
part2=0;

local y_max = #lines;
local x_max = #lines[1];

for y=1,#lines do
	for x=1, #lines[y] do

		if lines[y][x] == true then

			for dist=1, y_max-y do
				for y_diff=1, dist do
					local y2 = y+y_diff;
					if y2>y_max then goto continue; end;
					local x_diff = dist-y_diff;
					local y3 = y+x_diff;
					if y3>y_max then goto continue; end;
					local y4 = y3+y_diff;
					if y4>y_max then goto continue; end;
					local x2 = x+x_diff;
					if lines[y2][x2] ~= true then goto continue; end;
					local x3 = x-y_diff;
					if lines[y3][x3] ~= true then goto continue; end;
					local x4 = x3+x_diff;
					if lines[y4][x4] ~= true then goto continue; end;
					part2 = part2+1;
					::continue::;
				end;
			end;

			for x_=x+1, x_max do
				if lines[y][x_] == true then
					local diff = x_-x;
					if y_max < y+diff then goto continue; end;
					if x_max < x+diff then goto continue; end;
					if lines[y][x] ~= true then goto continue; end;
					if lines[y+diff][x] ~= true then goto continue; end;
					if lines[y][x+diff] ~= true then goto continue; end;
					if lines[y+diff][x+diff] ~= true then goto continue; end;
					part1 = part1+1;
					::continue::;
				end;
			end;

		end;

	end;
end;

if not pcall(debug.getlocal,4,1) then print("part1=" .. part1 .. "\t\tpart2=" .. part2); end;

