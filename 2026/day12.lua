#!/usr/bin/env lua

data_file = data_file or arg[1] or "./data/day12.txt";

local main={};
function main:init()
	self:read_data();
	part1 = self:part1() or "no";
	part2 = "";
	--- self:print_stuff();
end;

function main:read_data()
	self.rooms={};
	local file = io.open(data_file,"r");
	if file then
		local str = file:read("*all");
		file:close();
		local lines;
		for room_name, recursive_grid, mundane_grid in str:gmatch"Room%s\"([0-9A-Za-z])\":\n\n(.-)\n\n([#.\n]+)" do
			self.rooms[room_name] = {};
			self.rooms[room_name].name = room_name;
			self.rooms[#self.rooms+1] = self.rooms[room_name];
			lines={{}};
			for c in recursive_grid:gmatch"." do
				if c=="\n" then lines[#lines+1]={}; else lines[#lines][#lines[#lines]+1]=c; end;
			end;
			self.rooms[room_name].recursive_grid = Grid(lines);
			lines={{}};
			for c in mundane_grid:match"^(.-)%s*$":gmatch"." do
				if c=="\n" then lines[#lines+1]={}; else lines[#lines][#lines[#lines]+1]=c; end;
			end;
			self.rooms[room_name].mundane_grid = Grid(lines);
		end;
	end;
end;

function main:part1()
	self.dirs = self.dirs or { {1,0}, {-1,0}, {0,1}, {0,-1} };
	self.size = #self.rooms[1].recursive_grid;
	self.mid = math.ceil(self.size/2);
	self.door_placements = {
		{ k="w", x=1,         y=self.mid },
		{ k="e", x=self.size, y=self.mid },
		{ k="n", x=self.mid,  y=1 },
		{ k="s", x=self.mid,  y=self.size },
	};

	self.direction_keys={};
	for j=1, #self.door_placements do
		local start = self.door_placements[j];
		for k=1, #self.door_placements do
			local goal = self.door_placements[k];
			if j~=k then
				self.direction_keys[start.k]         = self.direction_keys[start.k] or {};
				self.direction_keys[start.k][goal.k] = self.direction_keys[start.k][goal.k] or start.k .. "-->" .. goal.k;
				self.direction_keys[goal.k]          = self.direction_keys[goal.k] or {};
				self.direction_keys[goal.k][start.k] = self.direction_keys[goal.k][start.k] or goal.k .. "-->" .. start.k;
			end;
		end;
	end;

	for i=1,#self.rooms do
		local room = self.rooms[i];
		self:solve_grid(room, room.mundane_grid, 0, self.find_shortest_path_mundane);
	end;

	for recursive_level=1, 9-1 do
		for i=1,#self.rooms do
			local room = self.rooms[i];
			self:solve_grid(room, room.recursive_grid, recursive_level, self.find_shortest_path_recursive);
		end;
	end;

	local start, goal = self.door_placements[1], self.door_placements[2];
	local grid = self.rooms.T.recursive_grid;
	return self:find_shortest_path_recursive(grid, start,goal, 8) - 1;
end;

function main:solve_grid(room,grid, recursive_level, func)
	local rkey = recursive_level;
	room[rkey] = room[rkey] or {};
	for j=1,#self.door_placements do
		local start = self.door_placements[j];
		for k=1,#self.door_placements do
			local goal = self.door_placements[k];
			local k1 = self.direction_keys[start.k][goal.k];
			local k2 = self.direction_keys[goal.k][start.k];
			if j~=k and room[rkey][k1]==nil then
				local cost = func(self, grid, start,goal, recursive_level-1);
				if cost~=nil then
					room[rkey][k1] = cost;
					room[rkey][k2] = cost;
				end;
			end;
		end;
	end;
end;

function main:get_cost(grid, px,py, x,y, nx,ny, recursive_level)
	local room_name = grid[y][x];
	local k = self.direction_keys;
	if px < x then k=k["w"]; elseif px > x then k=k["e"]; end;
	if py < y then k=k["n"]; elseif py > y then k=k["s"]; end;
	if x < nx then k=k["e"]; elseif x > nx then k=k["w"]; end;
	if y < ny then k=k["s"]; elseif y > ny then k=k["n"]; end;
	local f = self.rooms[room_name][recursive_level][k];
	return f;
end;

function main:find_shortest_path_recursive(grid, start,goal, recursive_level)
	local dirs = self.dirs or { {1,0}, {-1,0}, {0,1}, {0,-1} };
	local W,H = (self.size or #grid), (self.size or #grid[1]);
	local px,py;
	if start.y==1 then px=start.x;   py=0; end;
	if start.x==1 then px=0;         py=start.y; end;
	if start.y==H then px=start.x;   py=start.y+1; end;
	if start.x==W then px=start.x+1; py=start.y; end;
	local open = { { px=px,py=py, x=start.x,y=start.y, f=0, }, };
	while #open > 0 do
		local curr = open[#open];
		open[#open]=nil;
		if not (curr.x==start.x and curr.y==start.y) and curr.x==goal.x and curr.y==goal.y then
			local nx,ny;
			if goal.y==1 then nx=curr.x;   ny=0; end;
			if goal.x==1 then nx=0;        ny=curr.y; end;
			if goal.y==H then nx=curr.x;   ny=curr.y+1; end;
			if goal.x==W then nx=curr.x+1; ny=curr.y; end;
			local f= self:get_cost(grid, curr.px,curr.py, curr.x,curr.y, nx,ny, recursive_level);
			if f~=nil then return curr.f+f; end;
		end;
		for i=1,#dirs do
			local d = dirs[i];
			local nx, ny = curr.x+d[1], curr.y+d[2];
			if nx >= 1 and nx <= W and ny >= 1 and ny <= H then
				local f= self:get_cost(grid, curr.px,curr.py, curr.x,curr.y, nx,ny, recursive_level);
				if f~=nil then
					open[#open+1] = { px=curr.x, py=curr.y, x=nx, y=ny, f=curr.f+f, };
				end;
			end;
		end;
	end;
	return nil;
end;

function main:find_shortest_path_mundane(grid, start,goal)
	local dirs = self.dirs or { {1,0}, {-1,0}, {0,1}, {0,-1} };
	local W,H = (self.size or #grid), (self.size or #grid[1]);
	local open = { { x=start.x, y=start.y, }, };
	local dist_map = { [start.x..","..start.y]=0, };
	while #open > 0 do
		local curr = open[#open];
		open[#open]=nil;
		local ck = curr.x..","..curr.y;
		if curr.x==goal.x and curr.y==goal.y then
			return dist_map[ck]+1;
		end;
		for i=1,#dirs do
			local d = dirs[i];
			local nx, ny = curr.x+d[1], curr.y+d[2];
			if nx>=1 and nx<=W and ny>=1 and ny<=H and grid[ny][nx]=="." then
				local dist = dist_map[ck] + 1;
				local nk = nx..","..ny;
				if not dist_map[nk] or dist<dist_map[nk] then
					dist_map[nk] = dist;
					open[#open+1] = { x=nx,y=ny, };
				end;
			end;
		end;
	end;
	return nil;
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
	function M.clone(fromgrid)
		local grid={};
		for y=1, #fromgrid do
			grid[#grid+1]={};
			for x=1, #fromgrid[y] do
				grid[#grid][#grid[y]+1]=fromgrid[y][x];
			end;
		end;
		return grid;
	end;
	function M:__tostring()
		local lines={};
		for y=1, #self do
			lines[#lines+1] = table.concat(self[y],"");
		end;
		if self.ansi==false then return table.concat(lines,"\n"); end;
		return "\x1b[?7l" .. table.concat(lines,"\n") .. "\x1b[?7h";
	end;
	Grid=setmetatable(M, { __call = function (cls, ...) return cls.new(...); end, });
end;

--- functions below this is only used if calling main:print_stuff()

--- 5^1 =5           19^1 =19
--- 5^2 =25          19^2 =361
--- 5^3 =125         19^3 =6859
--- 5^4 =625         19^4 =130321
--- 5^5 =3125        19^5 =2476099
--- 5^6 =15625       19^6 =47045881
--- 5^7 =78125       19^7 =893871739
--- 5^8 =390625      19^8 =16983563041
--- 5^9 =1953125     19^9 =322687697779
--- 5^10=9765625     19^10=6131066257801
function main:print_stuff()
	local grid = self.rooms.T.recursive_grid;
	local is_test_data = (#grid==5) or false;
	for i=4,0,-1 do
		if i>1 and not is_test_data then goto continue; end;
		if i>3 then goto continue; end;
		local new_grid = self:grid_to_symbols(grid, i);
		if new_grid==nil then break; end;
		local size,mid = #new_grid, math.ceil(#new_grid/2);
		print(new_grid);
		print("r"..i, size.."x"..size, mid);
		::continue::;
	end;
end;
function main:grid_to_symbols(grid, recursive_level, is_test_data)
	is_test_data = (is_test_data or #grid==5) or false;
	recursive_level = recursive_level or 0;
	grid = grid or self.rooms.T.recursive_grid;
	grid = Grid.clone(grid);
	for i=1,recursive_level do
		if i>2 and not is_test_data then return nil; end; -- i=2 --> 6859x6859
		if i>4 then return nil; end; -- i=4 --> 3125x3125
		grid = self:expand_to_recursive(grid);
	end;
	for y=1, #grid do
		for x=1, #grid[y] do
			local room_name = grid[y][x];
			grid[y][x] = self:get_room_paths_symbol(self.rooms[room_name], nil, is_test_data) or room_name;
		end;
	end;
	return Grid(grid);
end;
function main:expand_to_recursive(from_grid)
	return self:expand_grid(from_grid,"recursive_grid");
end;
function main:expand_to_mundane(from_grid)
	return self:expand_grid(from_grid,"mundane_grid");
end;
function main:expand_grid(from_grid, to_grid_type)
	to_grid_type = to_grid_type or "recursive_grid";
	local grid={};
	for y=1, #from_grid do
		for x=1, #from_grid[y] do
			local room_name = from_grid[y][x];
			local room = self.rooms[room_name];
			local grid2 = room[to_grid_type];
			for y2=1, #grid2 do
				local y_to= (y-1)* #grid2 + y2;
				grid[y_to] = grid[y_to] or {};
				for x2=1, #grid2[y2] do
					local c = grid2[y2][x2];
					local x_to= (x-1)* #grid2[y2] + x2;
					grid[y_to][x_to] = c;
				end;
			end;
		end;
	end;
	return grid;
end;
function main:get_room_paths_symbol(room, recursive_level, is_test_data)
	recursive_level = recursive_level or 0;
	local keys={"w-->n","w-->e","w-->s","n-->e","n-->s","e-->s"};
	table.sort(keys,function(a,b) return a<b; end);
	local keys_res={};
	for i=1, #keys do
		local k = keys[i];
		if room[recursive_level] and room[recursive_level][k] then
			keys_res[#keys_res+1] = k;
		end;
	end;
	local keys_res_joined = table.concat(keys_res," ");
	local symbol=nil;
	if keys_res_joined=="" then
		symbol=" ";
	elseif keys_res_joined=="e-->s" then
		symbol="┌";
	elseif keys_res_joined=="e-->s n-->e n-->s" then
		symbol="├";
	elseif keys_res_joined=="e-->s n-->e n-->s w-->e w-->n w-->s" then
		if is_test_data then symbol="╳";else symbol="┼"; end;
	elseif keys_res_joined=="e-->s w-->e w-->s" then
		symbol="┬";
	elseif keys_res_joined=="n-->e" then
		symbol="└";
	elseif keys_res_joined=="n-->e w-->e w-->n" then
		symbol="┴";
	elseif keys_res_joined=="n-->s" then
		symbol="│";
	elseif keys_res_joined=="n-->s w-->n w-->s" then
		symbol="┤";
	elseif keys_res_joined=="w-->e" then
		symbol="─";
	elseif keys_res_joined=="w-->n" then
		symbol="┘";
	elseif keys_res_joined=="w-->s" then
		symbol="┐";
	elseif keys_res_joined=="e-->s w-->n" then
		symbol="╱";
	elseif keys_res_joined=="n-->e w-->s" then
		symbol="╲";
	end;
	return symbol;
end;

main:init();

if not pcall(debug.getlocal,4,1) then print("part1=" .. part1 .. "\t\tpart2=" .. part2); end;

