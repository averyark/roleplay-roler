--!nonstrict
--[[
    FileName    > JobHandling.luau
    Author      > AveryArk
    Contact     > Twitter: https://twitter.com/averyark_
    Created     > 26/05/2026
--]]

const Craftsman = require("@game/ReplicatedStorage/Packages/Craftsman")
const JobLookup = require("@game/ReplicatedStorage/Shared/Lookups/JobLookup")
const JobNetwork = require("@game/ReplicatedStorage/Shared/Network/JobNetwork")

local JobHandling = {}

local function get_data(player: Player)
	local data = Craftsman.DataServer:GetState(player)

	Craftsman.PrintUtil:Assert(type(data) == "table", `{player.Name}-{player.UserId}: Data not loaded`)

	return data
end

function JobHandling.PickJob(player: Player, job_name: string)
	--
	if typeof(job_name) ~= "string" then
		return
	end

	local lookup = JobLookup[job_name]

	Craftsman.PrintUtil:Assert(lookup, `{player.Name}-{player.UserId}: Invalid job {job_name}`)
	--

	--
	Craftsman.DataServer:UpdateState(player, function(state)
        local new_state = Craftsman.TableUtil.DeepClone(state)
		new_state.Job = job_name
		return new_state
	end)
	--
end

local function on_job_update(player: Player, job_name: string)
	--
	local lookup = JobLookup[job_name]

	Craftsman.PrintUtil:Assert(lookup, `{player.Name}-{player.UserId}: Invalid job {job_name}`)
	--

    Craftsman.PrintUtil:Print(`{player.Name}-{player.UserId} is now a {job_name}`)
end

--
Craftsman.DataServer.Loaded:Connect(function(player, state)
	on_job_update(player, state.Job)

	Craftsman.DataServer:GetProducer(player):subscribe(function(s) return s.Job end,
    function(job_name)
		on_job_update(player, job_name)
	end)
end)

function JobHandling:Init()
	JobNetwork.packets.RequestJob.listen(function(packet, player)
		Craftsman.PrintUtil:Print(`Received job change request from {player.Name} to {packet.JobName}`)
        JobHandling.PickJob(player, packet.JobName)
	end)
end
--

return JobHandling
