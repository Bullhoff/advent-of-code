#!/usr/bin/env lua

data_file = data_file or arg[1] or "./data/day09.txt";

local Grid,Cell,Vec;

local main={};
function main:init()
	self.lines = self:read_data();

	self.pipe_keys = {"J","7","L","F","-","|"};
	self.pipes = {
		["-"]={ Vec({x=-1,y=0}), Vec({x=1,y=0}) },
		["|"]={ Vec({x=0 ,y=-1}),Vec({x=0,y=1}) },
		["J"]={ Vec({x=-1,y=0}), Vec({x=0,y=-1}) },
		["7"]={ Vec({x=-1,y=0}), Vec({x=0,y=1}) },
		["L"]={ Vec({x=0 ,y=-1}),Vec({x=1,y=0}) },
		["F"]={ Vec({x=0 ,y=1}), Vec({x=1,y=0}) },
	};

	for y=1,#self.lines do
		for x=1,#self.lines[y] do
			if self.lines[y][x].v~="#" then
				self.pipe_goal_length=(self.pipe_goal_length==nil) and 1 or self.pipe_goal_length+1;
			end;
		end;
	end;

	part1 = self:solve();
	part2 = self:solve(true);
end;

function main:read_data()
	local lines = Grid();
	for line in io.lines(data_file) do
		lines[#lines+1] = {};
		for x=1, #line do
			lines[#lines][#lines[#lines]+1] = Cell(line:sub(x,x), x,#lines);
		end;
	end;
	return lines;
end;

function main:calc_time()
	local res=0;
	for y=1, #self.lines do
		for x=1, #self.lines[y] do
			res = res + self.lines[y][x]:print_time() * (1 + y-1 + (x-1)*1000);
		end;
	end;
	return res;
end;

function main:solve(do_part2)
	local changed;
	while changed==nil or changed>0 do
		changed=0;
		for y=1, #self.lines do
			for x=1, #self.lines[y] do
				if self.lines[y][x].v ~= "." then goto continue; end;

				if self.lines:is_corner(x,y) then
					if y==1 and x==1 then self.lines[y][x].v="F"; end;
					if y==#self.lines and x==#self.lines[1] then self.lines[y][x].v="J"; end;
					if y==#self.lines and x==1 then self.lines[y][x].v="L"; end;
					if y==1 and x==#self.lines[1] then self.lines[y][x].v="7"; end;
					changed=changed+1;
					goto continue;
				end;

				local connected_count=0;
				local left,right,above,below;
				local neighbors = self.lines:get_neighbors(x,y);
				if (neighbors.left and neighbors.left:connects_right()) then left=true; connected_count=connected_count+1; end;
				if (neighbors.right and neighbors.right:connects_left()) then right=true; connected_count=connected_count+1; end;
				if (neighbors.above and neighbors.above:connects_below()) then above=true; connected_count=connected_count+1; end;
				if (neighbors.below and neighbors.below:connects_above()) then below=true; connected_count=connected_count+1; end;

				if neighbors.unknown == 1 and connected_count==1 then
					if neighbors.left and neighbors.left.v=="." then left=true; end;
					if neighbors.right and neighbors.right.v=="." then right=true; end;
					if neighbors.above and neighbors.above.v=="." then above=true; end;
					if neighbors.below and neighbors.below.v=="." then below=true; end;
				elseif neighbors.unknown == 2 and connected_count==0 then
					if neighbors.left and neighbors.left.v=="." then left=true; end;
					if neighbors.right and neighbors.right.v=="." then right=true; end;
					if neighbors.above and neighbors.above.v=="." then above=true; end;
					if neighbors.below and neighbors.below.v=="." then below=true; end;
				end;

				local pipe_key;
				if left and right then pipe_key="-";
				elseif above and below then pipe_key="|";
				elseif left and above then pipe_key="J";
				elseif left and below then pipe_key="7";
				elseif right and above then pipe_key="L";
				elseif right and below then pipe_key="F";
				elseif do_part2 and connected_count==1 and neighbors.unknown==2 then

					local fdir;
					local l,r,a,b = neighbors.left,neighbors.right,neighbors.above,neighbors.below;
					if l and l.v~="." and l:connects_right() then     fdir=Vec(x-l.x, y-l.y);
					elseif r and r.v~="." and r:connects_left() then  fdir=Vec(x-r.x, y-r.y);
					elseif a and a.v~="." and a:connects_below() then fdir=Vec(x-a.x, y-a.y);
					elseif b and b.v~="." and b:connects_above() then fdir=Vec(x-b.x, y-b.y);
					end;

					local pos = Vec(x,y);
					local options1 = self:get_options(pos,fdir);
					for i=1,#options1 do
						local neighbor1 = options1[i];
						local options2 = self:get_options(neighbor1, Vec(neighbor1.dx,neighbor1.dy));
						if #options2==1 then
							local neighbor2 = options2[1];
							--- if piping to current neighbor1+neighbor2 creates a closed loop --> the other neighbor1 is the way to go
							if self:creates_closed_loop(pos, neighbor2, Vec(neighbor2.dx,neighbor2.dy)) then
								i = i % #options1 + 1;
								neighbor1 = options1[i];
								pipe_key = self:get_pipe_key(fdir, Vec(neighbor1.dx,neighbor1.dy));
								break;
							end;
						end;
					end;

				end;
				if pipe_key~=nil then self.lines[y][x].v=pipe_key; changed=changed+1; end;
				::continue::;
			end;
		end;
	end;
	return self:calc_time();
end;

function main:get_options(pos,dir)
	local W,H = #self.lines, #self.lines[1];
	local tdir = dir:clone();
	local arr;
	for i=1,4 do
		tdir:rotate();
		if i~=2 then
			local tpos = pos+tdir;
			if tpos.x>=1 and tpos.y>=1 and tpos.x<=W and tpos.y<=H then
				local v = self.lines[tpos.y][tpos.x].v;
				local neighbor = Vec(tpos.x,tpos.y);
				neighbor.dx,neighbor.dy = tdir.x,tdir.y;
				if v=="." then
					arr = arr or {};
					arr[#arr+1] = neighbor;
				elseif v~="#" and self.pipes[v] then
					local p1,p2 = self.pipes[v][1],self.pipes[v][2];
					if ((p1.x == -tdir.x) and (p1.y == -tdir.y)) or
					   ((p2.x == -tdir.x) and (p2.y == -tdir.y)) then
						return { neighbor };
					end;
				end;
			end;
		end;
	end;
	return arr or {};
end;

function main:get_pipe_key(fdir,tdir)
	for i=1,#self.pipe_keys do
		local pipe_key = self.pipe_keys[i];
		local p1,p2 = self.pipes[pipe_key][1],self.pipes[pipe_key][2];
		if ((p1.x == -fdir.x) and (p1.y == -fdir.y) and (p2.x == tdir.x) and (p2.y == tdir.y)) or
		   ((p2.x == -fdir.x) and (p2.y == -fdir.y) and (p1.x == tdir.x) and (p1.y == tdir.y)) then
			return pipe_key;
		end;
	end;
end;

function main:creates_closed_loop(fpos, pos, dir)
	local pipe_count=2;
	while pipe_count<=self.pipe_goal_length do
		local v = self.lines[pos.y][pos.x].v;
		if self.pipes[v] then
			local p1,p2 = self.pipes[v][1],self.pipes[v][2];
			if (p1.x == -dir.x) and (p1.y == -dir.y) then
				dir = Vec(p2.x, p2.y);
			elseif (p2.x == -dir.x) and (p2.y == -dir.y) then
				dir = Vec(p1.x, p1.y);
			end;
			pos = pos+dir;
			pipe_count = pipe_count+1;
		else
			if pos.x==fpos.x and pos.y==fpos.y and pipe_count<self.pipe_goal_length then
				return true;
			end;
			return false;
		end;
	end;
end;

do -- Vec
	local M = {};
	M.__index = M;
	function M.new(x,y)
		local self = setmetatable({}, M);
		if y then
			self.x,self.y = x,y;
		else
			self.x,self.y = x.x,x.y;
		end;
		return self;
	end;
	function M:__tostring()return self.x..","..self.y;end;
	function M:__add(b)return M.new(self.x+b.x, self.y+b.y);end;
	function M:__sub(b)return M.new(self.x-b.x, self.y-b.y);end;
	function M:__eq(rhs)return self.x==rhs.x and self.y==rhs.y;end;
	function M:clone()return M.new(self.x, self.y);end;
	function M:unpack()return self.x,self.y;end;
	function M:rotate(r)
		if r==nil and self.y ~= 0 then self.y = -self.y; -- clockwise
		elseif r and self.x ~= 0 then self.x = -self.x; -- counterclockwise
		end;
		self.x,self.y = self.y,self.x;
		return self;
	end;
	Vec=setmetatable(M, { __call=function(cls,...)return cls.new(...);end, });
end;

do --- Grid
	local M = {};
	M.__index = M;
	function M.new(grid)
		local self = setmetatable({}, M);
		if grid then
			for y=1, #grid do
				self[#self+1]={};
				for x=1, #grid[y] do
					self[#self][self[#self]+1] = grid[y][x];
				end;
			end;
		end;
		return self;
	end;
	function M:__tostring()
		local lines={};
		for y=1, #self do
			local line={};
			for x=1, #self[y] do
				local c = ({
					thick=  {["-"]="━",["|"]="┃",["F"]="┏",["7"]="┓",["L"]="┗",["J"]="┛",},
					thin=   {["-"]="─",["|"]="│",["F"]="┌",["7"]="┐",["L"]="└",["J"]="┘",},
					curved= {["-"]="─",["|"]="│",["F"]="╭",["7"]="╮",["L"]="╰",["J"]="╯",["#"]="█",},
				})["thin"][self[y][x].v] or self[y][x].v;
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
	function M:is_corner(x,y)
		if y==1 and x==1 then return true; end;
		if y==#self and x==#self[1] then return true; end;
		if y==#self and x==1 then return true; end;
		if y==1 and x==#self[1] then return true; end;
		return false;
	end;
	function M:get_neighbors(x,y)
		local x_,y_,neighbors = x,y,{left=nil,below=nil,above=nil,right=nil,unknown=0,};
		x = x_-1; y = y_;
		if self:is_in_grid(x,y) and self[y][x].v~="#" then neighbors.left=self[y][x]; end;
		x = x_; y = y_-1;
		if self:is_in_grid(x,y) and self[y][x].v~="#" then neighbors.above=self[y][x]; end;
		x = x_+1; y = y_;
		if self:is_in_grid(x,y) and self[y][x].v~="#" then neighbors.right=self[y][x]; end;
		x = x_; y = y_+1;
		if self:is_in_grid(x,y) and self[y][x].v~="#" then neighbors.below=self[y][x]; end;
		if neighbors.left and neighbors.left.v=="." then neighbors.unknown=neighbors.unknown+1; end;
		if neighbors.below and neighbors.below.v=="." then neighbors.unknown=neighbors.unknown+1; end;
		if neighbors.above and neighbors.above.v=="." then neighbors.unknown=neighbors.unknown+1; end;
		if neighbors.right and neighbors.right.v=="." then neighbors.unknown=neighbors.unknown+1; end;
		return neighbors;
	end;
	Grid=setmetatable(M, {
		__call = function (cls, ...) return cls.new(...); end,
	});
end;

do -- Cell
	local M = {};
	M.__index = M;
	function M.new(value,x,y)
		local self = setmetatable({}, M);
		self.v,self.x,self.y = value,x,y;
		return self;
	end;
	function M:__tostring()
		return self.v;
	end;
	function M.__eq(lhs, rhs)
		return lhs.v == rhs.v;
	end;
	function M:is_trace()
		if self.v=="-" then return true; end;
		if self.v=="|" then return true; end;
		if self.v=="F" then return true; end;
		if self.v=="7" then return true; end;
		if self.v=="L" then return true; end;
		if self.v=="J" then return true; end;
		if self.v=="." then return true; end;
		return false;
	end;
	function M:connects_left()
		if self.v=="-" then return true; end;
		if self.v=="7" then return true; end;
		if self.v=="J" then return true; end;
		return false;
	end;
	function M:connects_right(c)
		if self.v=="-" then return true; end;
		if self.v=="F" then return true; end;
		if self.v=="L" then return true; end;
		return false;
	end;
	function M:connects_above(c)
		if self.v=="|" then return true; end;
		if self.v=="L" then return true; end;
		if self.v=="J" then return true; end;
		return false;
	end;
	function M:connects_below(c)
		if self.v=="|" then return true; end;
		if self.v=="F" then return true; end;
		if self.v=="7" then return true; end;
		return false;
	end;
	function M:print_time()
		if self.v=="|" then return 2; end;
		if self.v=="-" then return 3; end;
		if self.v=="F" then return 5; end;
		if self.v=="7" then return 7; end;
		if self.v=="L" then return 11; end;
		if self.v=="J" then return 13; end;
		return 0;
	end;
	Cell=setmetatable(M, {
		__call = function (cls, ...) return cls.new(...); end,
	});
end;

main:init();

if not pcall(debug.getlocal,4,1) then print("part1=" .. part1 .. "\t\tpart2=" .. part2); end;

