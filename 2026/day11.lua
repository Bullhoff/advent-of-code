#!/usr/bin/env lua

data_file = data_file or arg[1] or "./data/day11.txt";

table.unpack = table.unpack or unpack;

local main={};
function main:init()
	self:read_data();
	part1 = self:part1();
	part2 = self:part2();
end;

function main:read_data()
	self.lines = {};
	for line in io.lines(data_file) do
		local left,op,right = line:match("=%s(-*[0-9a-c]+)%s([+-])%s(-*[0-9a-c]+)");
		local left2,op2,right2 = line:match("if%s(-*[0-9a-c]+)%s([<>])%s(-*[0-9a-c]+)");
		if left~=nil and left~="acc" then left=tonumber(left); end;
		if right~=nil and right~="acc" then right=tonumber(right); end;
		if left2~=nil and left2~="acc" then left2=tonumber(left2); end;
		if right2~=nil and right2~="acc" then right2=tonumber(right2); end;
		self.lines[#self.lines+1] = {left,op,right, left2,op2,right2};
	end;
end;

function main:calc(left,op,right)
	if op == "-" then return left-right; end;
	if op == "+" then return left+right; end;
end;

function main:part1()
	local res = 2026;
	for i=1,#self.lines do
		local left,op,right, left2,op2,right2 = table.unpack(self.lines[i]);
		if left=="acc" then left=res; end;
		if right=="acc" then right=res; end;
		if left2=="acc" then left2=res; end;
		if right2=="acc" then right2=res; end;
		if op2 then
			if (op2=="<" and left2<right2) or (op2==">" and left2>right2) then
				res = self:calc(left,op,right);
			end;
		else
			res = self:calc(left,op,right);
		end;
	end;
	return res;
end;

function main:part2()

	local Queue={};
	Queue.__index = Queue;
	function Queue:push(min,max)
		self[#self+1] = {min,max};
	end;

	local ranges={ {2026,2026} };
	for i=#self.lines,1,-1 do
		local left,op,right, left2,op2,right2 = table.unpack(self.lines[i]);

		local ranges_new = setmetatable({}, Queue);
		for j=1,#ranges do
			local tmin,tmax = ranges[j][1],ranges[j][2];

			if op2==">" then
				if tmax<=right2 then ranges_new:push(tmin,tmax);
				elseif tmax>right2 and tmin<=right2 then ranges_new:push(tmin,right2);
				end;
			elseif op2=="<" then
				if tmin>=right2 then ranges_new:push(tmin,tmax);
				elseif tmin<right2 and tmax>=right2 then ranges_new:push(right2,tmax);
				end;
			end;

			--- acc is always on the right side if sub
			if left=="acc" then
				tmin,tmax = tmin-right, tmax-right;
			else
				tmin,tmax = left-tmax, left-tmin;
			end;

			if (op2==">") then
				if tmin>right2 then ranges_new:push(tmin,tmax);
				elseif tmin<=right2 and tmax>right2 then ranges_new:push(right2+1,tmax);
				end;
			elseif (op2=="<")then
				if tmax<right2 then ranges_new:push(tmin,tmax);
				elseif tmax>=right2 and tmin<right2 then ranges_new:push(tmin,right2-1);
				end;
			else
				ranges_new:push(tmin,tmax);
			end;

		end;

		table.sort(ranges_new, function(a,b)return a[1]<b[1];end);
		local merged = {};
		for i=1,#ranges_new do
			local r = ranges_new[i];
			local last = merged[#merged];
			if last and r[1]-1 <= last[2] then
				if r[2] > last[2] then
					last[2] = r[2];
				end;
			else
				merged[#merged+1] = r;
			end;
		end;
		ranges = merged;
	end;

	local nums = 0;
	for i=1,#ranges do
		local v = ranges[i];
		nums = nums + v[2]-v[1]+1;
	end;
	return nums;
end;

main:init();

if not pcall(debug.getlocal,4,1) then print("part1=" .. part1 .. "\t\tpart2=" .. part2); end;

