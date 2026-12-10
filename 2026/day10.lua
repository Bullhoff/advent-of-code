#!/usr/bin/env lua

data_file = data_file or arg[1] or "./data/day10.txt";

table.unpack = table.unpack or unpack;

local main={};
function main:init()
	self:read_data();
	part1 = self:part1();
	part2 = "no";
end;

function main:read_data()
	self.regions = {};
	local lines = {};

	local function rotate_grid(grid, cclockwise)
		local flipped = {};
		for y=1,#grid do
			local y_ = y;
			if cclockwise==nil then y_ = #grid-y+1; end;
			for x=1,#grid[y] do
				local x_ = x;
				if cclockwise~=nil then x_ = #grid[y]-x+1; end;
				flipped[x] = flipped[x] or {};
				flipped[x][y] = grid[y_][x_];
			end;
		end;
		return flipped;
	end;

	local function split_region()
		if #lines==0 then return; end;
		local flipped = rotate_grid(lines);
		local parts = {};
		local part = {};
		for y=1,#flipped do
			if table.concat(flipped[y],""):gsub("#","")=="" then
				if #part>0 then
					parts[#parts+1] = Grid(rotate_grid(part,true));
					part={};
				end;
			elseif flipped[y] then
				part[#part+1] = {table.unpack(flipped[y], 2, #flipped[y]-1)};
			end;
		end;
		self.regions[#self.regions+1] = parts;
		lines={};
	end;

	for line in io.lines(data_file) do
		if line=="" then
			split_region();
		else
			lines[#lines+1] = {};
			for x=1, #line do
				lines[#lines][#lines[#lines]+1] = line:sub(x,x);
			end;
		end;
	end;
	split_region();
end;

function main:part1()
	local function do_region(num)
		local region_parts = self.regions[num];
		local res=0;
		for i=1,#region_parts do
			res = res + #self:find_shortest_path(region_parts[i])-1;
		end;
		return res;
	end;
	local res = 1;
	for i=1,#self.regions do
		res = res*do_region(i);
	end;
	return res;
end;

function main:find_shortest_path(grid)
	local start,goal;
	for y=1, #grid do
		for x=1, #grid[y] do
			if grid[y][x]=="@" then start={x=x,y=y}; end;
			if grid[y][x]=="S" then goal={x=x,y=y}; end;
		end;
	end;
	local W,H = #grid, #grid[1];
	local came_from = {};
	local open = { { x=start.x, y=start.y, f=0 }, };
	local dist_map = { [start.x..","..start.y]=0, };
	local dirs = { {1,0}, {-1,0}, {0,1}, {0,-1} };

	while #open > 0 do
		local curr = table.remove(open, 1);
		local ck = curr.x..","..curr.y;

		if curr.x == goal.x and curr.y == goal.y then
			local path = {};
			while curr do
				table.insert(path, 1, { x=curr.x, y=curr.y });
				curr = came_from[ck];
				if curr~=nil then
					ck = curr.x..","..curr.y;
				end;
			end
			return path;
		end

		for i=1,#dirs do
			local d = dirs[i];
			local nx, ny = curr.x+d[1], curr.y+d[2];
			if nx >= 1 and nx <= W and ny >= 1 and ny <= H and (grid[ny][nx] == "." or grid[ny][nx] == "S") then
				local dist = dist_map[ck] + 1;
				local nk = nx..","..ny;
				if not dist_map[nk] or dist<dist_map[nk] then
					came_from[nk] = { x=curr.x, y=curr.y };
					dist_map[nk] = dist;
					local queue_entry={ x=nx,y=ny, f=dist+math.abs(nx-goal.x)+math.abs(ny-goal.y), };
					for j=1,#open do
						if queue_entry.f < open[j].f then
							table.insert(open, j, queue_entry);
							queue_entry=nil;
							break;
						end;
					end;
					if queue_entry then open[#open+1] = queue_entry; end;
				end;
			end;
		end;

	end;
	return {};
end;

do --- Grid
	local M = {};
	M.__index = M;
	function M.new(data)
		local self = setmetatable({}, M);
		data = data or {};
		for i=1,#data do
			self[#self+1]=data[i];
		end;
		return self;
	end;
	function M:__tostring()
		local lines={};
		for y=1, #self do
			local line={};
			for x=1, #self[y] do
				local v = self[y][x].v or self[y][x];
				local c = ({
					symbol=  {["@"]="🤖",["S"]="🏠",["."]="．",["#"]="⬜",},
				})["symbol"][v] or v;
				local C0="\x1b[0m";
				local C1="\x1b[48;2;255;127;80m";
				if self.path then
					for i=1,#self.path do
						local p = self.path[i];
						if p.x==x and p.y==y then
							c = C1 .. c .. C0;
							break;
						end;
					end;
				end;
				line[#line+1] = c;
			end;
			lines[#lines+1] = table.concat(line,"");
		end;
		return table.concat(lines,"\n");
	end;
	function M:is_in_grid(x,y)
		if x<=0 then return false; end;
		if y<=0 then return false; end;
		if x>#self[1] then return false; end;
		if y>#self then return false; end;
		return true;
	end;
	Grid=setmetatable(M, {
		__call = function (cls, ...) return cls.new(...); end,
	});
end;

main:init();

if not pcall(debug.getlocal,4,1) then print("part1=" .. part1 .. "\t\tpart2=" .. part2); end;

