#!/usr/bin/env lua

data_file = data_file or arg[1] or "./data/day"..os.date("%d")..".txt";

local Queue = {};
Queue.__index = Queue;
function Queue.new();
	return setmetatable({_current=0, _data={}}, Queue);
end;
function Queue:push(item);
	self._data[#self._data+1] = item;
end;
function Queue:is_empty()
	return self._current >= #self._data;
end;
function Queue:next();
	self._current = self._current+1;
	return self._data[self._current];
end;

local Vec;
do
	local M = {};
	M.__index = M;
	function M.new(x,y)
		local self = setmetatable({}, M);
		self.x=x or 0;
		self.y=y or 0;
		return self;
	end;
	function M:__tostring()
		return ""..self.x..","..self.y.."";
	end;
	function M.__add(a,b)
		return M.new(a.x+b.x, a.y+b.y);
	end;
	function M:clone()
		return M.new(self.x, self.y);
	end;
	function M:unpack()
		return self.x,self.y;
	end;
	function M:rotate(r)
		if r==nil and self.y ~= 0 then self.y = -self.y; -- clockwise
		elseif r and self.x ~= 0 then self.x = -self.x; -- counterclockwise
		end;
		self.x,self.y = self.y,self.x;
		return self;
	end;
	Vec=setmetatable(M, {
		__call = function (cls, ...) return cls.new(...); end,
	});
end;

local XY;
do
	local M = {};
	M.__index = M;
	function M.new(x,y, dx,dy, id)
		local self = setmetatable({}, M);
		self.pos = Vec(x,y);
		self.dir = Vec(dx,dy);
		self.id = id;
		return self;
	end;
	function M:clone()
		local pos = self.pos:clone();
		local dir = self.dir:clone();
		return M.new(pos.x,pos.y, dir.x,dir.y, self.id);
	end;
	function M:unpack()
		return self.pos.x,self.pos.y, self.dir.x,self.dir.y, self.id;
	end;
	function M:pos_after_move()
		return Vec(self.pos.x+self.dir.x, self.pos.y+self.dir.y);
	end;
	function M:move()
		self.pos = Vec(self.pos.x+self.dir.x, self.pos.y+self.dir.y);
	end;
	XY=setmetatable(M, {
		__call = function (cls, ...) return cls.new(...); end,
	});
end;

local function has_value (tbl, val)
	for _,v in ipairs(tbl) do
		if v==val then return true; end;
	end;
	return false;
end;

local all_ids_obj={};

for line in io.lines(data_file) do
	local id,csv = line:match("(.+)-(.+)$");
	id = tonumber(id);
	all_ids_obj[id] = all_ids_obj[id] or {};
	for str in string.gmatch(csv,"([^,]*)") do
		if str~=nil and str~="" then
			local num = tonumber(str);
			all_ids_obj[num] = all_ids_obj[num] or {};
			if not has_value(all_ids_obj[id], num) then all_ids_obj[id][#all_ids_obj[id]+1] = num; end;
			if not has_value(all_ids_obj[num], id) then all_ids_obj[num][#all_ids_obj[num]+1] = id; end;
		end;
	end;
end;

local keys={};
for k,_ in pairs(all_ids_obj) do table.insert(keys, k) end;
table.sort(keys,function(a,b) return #all_ids_obj[a]>#all_ids_obj[b]; end);
table.sort(keys,function(a,b) return #all_ids_obj[a]<#all_ids_obj[b]; end);
for i=1, #keys do
	local key = keys[i];
	table.sort(all_ids_obj[key],function(a,b) return #all_ids_obj[a]<#all_ids_obj[b]; end);
end;

local grid = {};
local already_mapped={};
local x_max=0;
local y_max=0;

local function follow_edge(x_start,y_start, only_edges)
	x_start = x_start or 1;
	y_start = y_start or 1;
	if only_edges==nil then only_edges=false; end;

	local queue = Queue.new();
	local start = XY(x_start,y_start, 1,0, keys[1]);
	already_mapped[start.id] = true;
	queue:push(start);

	local x,y,dx,dy,id = start:unpack();
	grid[y] = grid[y] or {};
	grid[y][x] = id;
	while not queue:is_empty() do
		local next = queue:next();
		local id = next.id;
		local pos = next.pos;
		local dir = next.dir;
		local connected_ids = all_ids_obj[id];

		if pos.x>x_max then x_max=pos.x; end;
		if pos.y>y_max then y_max=pos.y; end;

		if id~=keys[1] and #connected_ids==2 then dir:rotate(); end;

		for i=1,#connected_ids do
			local id2 = connected_ids[i];
			local connected_ids2 = all_ids_obj[id2];
			if only_edges and #connected_ids2>3 then goto continue; end;
			if already_mapped[id2]~=nil then goto continue; end;
			already_mapped[id2] = true;
			local next_ = next:clone();

			local function check_if_good()
				local x2,y2 = next_:pos_after_move():unpack();
				if x2<1 then return;end;
				if y2<1 then return;end;
				if grid[y2]~=nil and grid[y2][x2]~=nil then return; end;
				local function check_if_good_for_sure(x,y)
					if x<1 or y<1 then return false; end;
					if grid[y]~=nil and grid[y][x]~=nil then
						local id3 = grid[y][x];
						local connected_ids3 = all_ids_obj[id3];
						if not has_value(connected_ids2, id3) then return true; end;
					end;
					return false;
				end;
				if check_if_good_for_sure(x2+1,y2) then return false; end;
				if check_if_good_for_sure(x2,y2+1) then return false; end;
				if check_if_good_for_sure(x2-1,y2) then return false; end;
				if check_if_good_for_sure(x2,y2-1) then return false; end;
				return true;
			end;

			local function add_to_queue()
				next_:move();
				next_.id = id2;
				local x,y = next_.pos:unpack();
				grid[y] = grid[y] or {};
				if grid[y][x]~=nil then return; end;
				grid[y][x] = next_.id;
				queue:push(next_);
			end;
			if check_if_good() then
				add_to_queue();
				break;
			else
				for i=1,4 do
					next_.dir:rotate();
					if check_if_good() then
						add_to_queue();
					end;
				end;
			end;
			::continue::;
		end;
	end;
end;
follow_edge();

local x_center = math.floor((x_max+1)/2);
local y_center = math.floor((y_max+1)/2);
part1 = grid[y_center][x_center];

for y=1,math.floor(#grid/2) do
	local y_=y_max - y +1;
	grid[y],grid[y_] = grid[y_],grid[y];
end;
local pos2026 = nil;
local pos1 = nil;
for y=1,#grid do
	for x=1,#grid[y] do
		local id = grid[y][x];
		if id==2026 then
			pos2026=Vec(x,y);
		end;
		if id==1 then
			pos1=Vec(x,y);
		end;
	end;
end;

local diffX = 47-pos1.y;
local diffY = 30-pos1.x;
part2 = tostring(Vec(pos2026.y+diffX, pos2026.x+diffY));

if not pcall(debug.getlocal,4,1) then print("part1=" .. part1 .. "\t\tpart2=" .. part2); end;

