#!/usr/bin/env lua

data_file = data_file or arg[1] or "./data/day"..os.date("%d")..".txt";

local btns = {};
local line = io.lines(data_file)();
for str in string.gmatch(line, "%[([^%]]*)%]") do
	local val1,op,val2 = str:match("(%d*)([^%d]*)(%d*)");
	btns[#btns+1] = {op,val1,val2};
end;

local function do_op(val,btn)
	local op = btn[1];
	local val1 = btn[2];
	local val2 = btn[3];
	if op=="" then
		val = tonumber(tostring(val)..val1);
	elseif op=="*" then
		val = val*tonumber(val2);
	elseif op=="/" then
		val = math.floor(val/tonumber(val2));
	elseif op=="->" then
		val = tostring(val):gsub(val1,val2);
		val = tonumber(val);
	elseif op=="oct" then
		val = tonumber(string.format("%o",val));
	elseif op=="bksp" then
		val = tostring(val);
		val = (#val==1) and 0 or tonumber(val:sub(1,#val-1));
	end;
	return val;
end;

local part1_res={};
local function solve_part1(presses)
	local val=0;
	for i=1,#presses do
		val = do_op(val, presses[i]);
	end;
	part1_res[val]=true;
	return val;
end;

local part2_res = {};
local function solve_part2(queue)
	local queue_next={};
	queue = queue or {{0,1,}};
	for queue_i=1,#queue do
		local val = queue[queue_i][1];
		for i=queue[queue_i][2],#btns do
			val = do_op(val, btns[i]);
			if val>9999 then break; end;
			if part2_res[val] == nil then
				part2_res[val]=true;
				for j=1,#btns do
					queue_next[#queue_next+1] = {val,j,};
				end;
			end;
		end;
	end;
	if #queue_next >0 then
		solve_part2(queue_next);
	end;
end;

for i=1,#btns do
	solve_part1({ btns[i], });
	for j=1,#btns do
		solve_part1({ btns[i],btns[j], });
		for k=1,#btns do
			solve_part1({ btns[i],btns[j],btns[k], });
		end;
	end;
end;

solve_part2();

part1 = 0;
part2 = 0;
for k,_ in pairs(part1_res) do part1=part1+k; end;
for k,_ in pairs(part2_res) do part2=part2+k; end;

if not pcall(debug.getlocal,4,1) then print("part1=" .. part1 .. "\t\tpart2=" .. part2); end;

