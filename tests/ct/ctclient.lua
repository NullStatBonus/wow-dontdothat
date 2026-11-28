-- ct gives a test file no client, so a file that needs client-specific recordings reads it from the job file ct test writes
-- (arg[1]). A mock of a function the client lacks fails the load, so the mocks differ by client.
local f = arg and arg[1] and io.open(arg[1])
local job = f and f:read("*a") or ""
if f then f:close() end
return { forever = job:find('"interface":%s*16%d%d%d') ~= nil }
