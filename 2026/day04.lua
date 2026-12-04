#!/usr/bin/env lua

data_file = data_file or arg[1] or "./data/day"..os.date("%d")..".txt";

local function get_repeated_instructions(arr)
	for i=1,#arr do
		local from=1;
		local to=i;
		local len = to-from+1;
		local qm_chars={};
		for j=2,math.ceil(#arr/len) do
			local from2 = from*j;
			local to2 = to*j;
			for k=1,to do
				local chr1 = arr[k];
				local chr2 = arr[to*(j-1)+k];
				if not (chr2 == nil or k*j>#arr) and not (chr1=="?" and chr2=="?") then
					if chr1=="?" then
						if qm_chars[k] == nil then
							qm_chars[k] = chr2;
						elseif chr2 ~= qm_chars[k] then
							goto continue;
						end;
					elseif chr2=="?" then
						if qm_chars[k] ~= nil and qm_chars[k] ~= chr2 then
							goto continue;
						end;
					elseif chr1~=chr2 then
						goto continue;
					end;
				end;
			end;
		end;
		if true then
			return len;
		end;
		::continue::;
	end;
	return nil;
end;

part1 = 0;
part2 = 0;
local full_arr={};

for line in io.lines(data_file) do
	local arr={};
	for i=1,#line do
		arr[#arr+1] = line:sub(i,i);
		full_arr[#full_arr+1] = arr[#arr];
	end;

	part1 = part1 + get_repeated_instructions(arr);

end;

part2 = get_repeated_instructions(full_arr);

if not pcall(debug.getlocal,4,1) then print("part1=" .. part1 .. "\t\tpart2=" .. part2); end;

