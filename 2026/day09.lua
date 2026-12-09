#!/usr/bin/env lua

data_file = data_file or arg[1] or "./data/day09.txt";

local unpack = table.unpack or unpack;

if not table.pack then table.pack = function(...) return {n = select('#', ...), ...} end; end;

local function get_sum(...)
	local res=0;
	local args = table.pack(...);
	for i=1,args.n do
		if args[i] then res=res+1; end;
	end;
	return res;
end;

local main={};
function main:init()
	self.lines = self:read_data();
	part1 = self:part1();
	part2 = "no";
end;

function main:read_data()
	local lines = {};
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

function main:part1()
	local lines=self.lines;
	local changed;
	while changed==nil or changed>0 do
		changed=0;
		for y=1, #self.lines do
			for x=1, #self.lines[y] do
				local c = self.lines[y][x];
				if c.v ~= "." then goto continue; end;

				local is_corner = self.lines:is_corner(x,y);
				if is_corner then
					if y==1 and x==1 then lines[y][x].v="F"; end;
					if y==#lines and x==#lines[1] then lines[y][x].v="J"; end;
					if y==#lines and x==1 then lines[y][x].v="L"; end;
					if y==1 and x==#lines[1] then lines[y][x].v="7"; end;
					goto continue;
				end;

				local left,right,above,below;
				local neighbors = self.lines:get_neighbors(x,y);
				if (neighbors.left and neighbors.left:connects_right()) then left=Bool(true); end;
				if (neighbors.right and neighbors.right:connects_left()) then right=Bool(true); end;
				if (neighbors.above and neighbors.above:connects_below()) then above=Bool(true); end;
				if (neighbors.below and neighbors.below:connects_above()) then below=Bool(true); end;

				if neighbors.unknown == 1 and get_sum(left,right,above,below)==1 then
					if neighbors.left and neighbors.left.v=="." then left=true; end;
					if neighbors.right and neighbors.right.v=="." then right=true; end;
					if neighbors.above and neighbors.above.v=="." then above=true; end;
					if neighbors.below and neighbors.below.v=="." then below=true; end;
				end;
				if neighbors.unknown == 2 and get_sum(left,right,above,below)==0 then
					if neighbors.left and neighbors.left.v=="." then left=true; end;
					if neighbors.right and neighbors.right.v=="." then right=true; end;
					if neighbors.above and neighbors.above.v=="." then above=true; end;
					if neighbors.below and neighbors.below.v=="." then below=true; end;
				end;

				local c="";
				if left and right then c="-"; end;
				if above and below then c="|"; end;
				if left and above then c="J"; end;
				if left and below then c="7"; end;
				if right and above then c="L"; end;
				if right and below then c="F"; end;
				if c~="" then lines[y][x].v=c; changed=changed+1; end;

				::continue::;
			end;
		end;
	end;
	return self:calc_time();
end;

Bool = {};
Bool.__index = Bool;
setmetatable(Bool, {
	__call = function (cls, ...) return cls.new(...); end,
});
function Bool.new(value)
	return setmetatable({ v = value }, Bool);
end;
function Bool:__tostring()
	return tostring(self.v);
end;
function Bool:__eq(lhs, rhs)
	if type(rhs)=="boolean" then return lhs.v==rhs; end;
	return lhs.v == rhs.v;
end;
function Bool.__add(lhs,rhs)
	local v=0;
	if type(lhs)=="boolean" then
		if lhs then v=v+1; end;
	elseif type(lhs)=="number" then
		v=v+lhs;
	elseif not lhs==nil then
		if lhs.v then v=v+1; end;
	end;
	if type(rhs)=="boolean" then
		if rhs then v=v+1; end;
	elseif type(rhs)=="number" then
		v=v+rhs;
	elseif not rhs==nil then
		if rhs.v then v=v+1; end;
	end;
	return v;
end;

do --- Grid
	local M = {};
	M.__index = M;
	function M.new()
		local self = setmetatable({}, M);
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
				local C0="\x1b[0m";
				local C1="";
				if y%2==0 then
					if x%2==0 then C1="\x1b[7m"; end;
				else
					if x%2~=0 then C1="\x1b[7m"; end;
				end;
				C0="";
				C1="";
				line[#line+1] = C1 .. c .. C0;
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
		local x_=x;
		local y_=y;
		local neighbors={
			left=nil,
			below=nil,
			above=nil,
			right=nil,
			unknown=0,
		};
		x = x_-1; y = y_;
		if self:is_in_grid(x,y) then neighbors.left=self[y][x]; end;
		x = x_; y = y_-1;
		if self:is_in_grid(x,y) then neighbors.above=self[y][x]; end;
		x = x_+1; y = y_;
		if self:is_in_grid(x,y) then neighbors.right=self[y][x]; end;
		x = x_; y = y_+1;
		if self:is_in_grid(x,y) then neighbors.below=self[y][x]; end;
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
		self.v = value;
		self.x = x;
		self.y = y;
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

