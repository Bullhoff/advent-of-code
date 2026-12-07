#!/usr/bin/env lua

data_file = data_file or arg[1] or "./data/day"..os.date("%d")..".txt";

local unpack = table.unpack or unpack;

local main = {}
function main:init()
	self.lines = self:read_data();
	part1 = table.concat(self:part1("SHOVEL"),",");
	part2 = "no";
end;

function main:part1(key)
	for loc1,arr in pairs(self.lines) do
		if loc1==key then
			for i=1,#arr do
				local line = arr[i];
				local op = line[1];
				if op == "rel" then
					local _,x2,y2,loc2 = unpack(line);
					local xy = self:part1(loc2);
					if xy~=nil then
						local x=xy[1] + x2;
						local y=xy[2] + y2;
						arr.xy = {x,y};
					end;
				elseif op == "between" then
					local _,loc2,loc3 = unpack(line);
					local xy1 = self:part1(loc2);
					local xy2 = self:part1(loc3);
					if xy1~=nil and xy1~=nil then
						local x1_,y1_ = unpack(xy1);
						local x2_,y2_ = unpack(xy2);
						local x = math.floor((x1_+x2_)/2);
						local y = math.floor((y1_+y2_)/2);
						arr.xy = {x,y};
					end;
				end;
			end;
			if arr.xy then
				return arr.xy;
			end;
		end;
	end;
end;

function main:read_data()
	local lines = {};
	for line in io.lines(data_file) do
		local location,instruction = line:match("([A-Z]+)%sis%s(.+)$");
		lines[location] = lines[location] or {};
		local between1,between2 = instruction:match("([A-Z]+)%sand%s([A-Z]+)$");
		if between1 ~= nil then
			lines[location][#lines[location]+1] = { "between", between1,between2, };
			goto continue;
		end;
		local x,y,loc = instruction:match("([+-][0-9]+),([+-][0-9]+)%sfrom%s([A-Z]+)$");
		if x ~= nil then
			x = tonumber(x);
			y = tonumber(y);
			lines[location][#lines[location]+1] = { "rel", x,y,loc, };
			goto continue;
		end;
		local x,y = instruction:match("([0-9]+),([0-9]+)$");
		if x ~= nil then
			x = tonumber(x);
			y = tonumber(y);
			lines[location].xy = {x,y};
			goto continue;
		end;
		::continue::;
	end;
	return lines;
end;

main:init();

if not pcall(debug.getlocal,4,1) then print("part1=" .. part1 .. "\t\tpart2=" .. part2); end;

