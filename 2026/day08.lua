#!/usr/bin/env lua

data_file = data_file or arg[1] or "./data/day08.txt";

local main={};
function main:init()
	self:read_data();
	part1 = self:solve();
	self.pw_start = self.pw_start + 100000000000000;
	part2 = self:solve();
end;

function main:read_data()
	local file = io.open(data_file,"r");
	if file then
		local str = file:read("*all");
		file:close();
		local seed,pw_start,pw_length = str:match(".+:%s*(.+)\n.+:%s*(.+)\n.+:%s*(.+)");
		self.seed=seed;
		self.pw_start=tonumber(pw_start);
		self.pw_length=tonumber(pw_length);
	end;
end;

function main:solve()
	local from = self.pw_start;
	local to = self.pw_start+self.pw_length-1;
	local steps_needed = math.ceil(math.sqrt((to-#self.seed)*2));
	local required_length = (#self.seed + steps_needed)*2;

	local seed_extended = {};
	for i=1,#self.seed do
		seed_extended[#seed_extended+1] = self.seed:sub(i,i);
	end;

	local N = 1;
	while #seed_extended < required_length do
		for i=2*N-1, N, -1 do
			seed_extended[#seed_extended+1] = seed_extended[i];
		end;
		N = N+1;
	end;

	N = steps_needed-1;
	local i_ = math.floor(N*(N-1)/2 + #self.seed);

	while N<=steps_needed do
		for i=2*N-1, N, -1 do
			i_ = i_+1;
			if i_ >= from and i_<= to then
				seed_extended[i_] = seed_extended[i];
			end;
		end;
		N = N+1;
	end;

	local res_str="";
	for i=from,to do
		res_str = res_str .. seed_extended[i];
	end;
	return res_str;
end;

main:init();

if not pcall(debug.getlocal,4,1) then print("part1=" .. part1 .. "\t\tpart2=" .. part2); end;

