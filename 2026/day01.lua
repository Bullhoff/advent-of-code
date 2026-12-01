#!/usr/bin/env lua

data_file = data_file or arg[1] or "./data/day01.txt";
local obj={};
for line in io.lines(data_file) do
	obj[line] = (obj[line]==nil) and 1 or obj[line]+1;
end;

local keys={};
for k,v in pairs(obj) do table.insert(keys, k) end;

table.sort(keys,function(a,b) return obj[a]>obj[b]; end);

part1 = tonumber(keys[1]) * tonumber(keys[2]) * tonumber(keys[3]);
part2 = tonumber(keys[#keys-0]) * tonumber(keys[#keys-1]) * tonumber(keys[#keys-2]);

if not pcall(debug.getlocal,4,1) then print("part1=" .. part1 .. "\t\tpart2=" .. part2); end;

