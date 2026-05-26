--!nonstrict
--[[
    FileName    > Billboard.luau
    Author      > AveryArk
    Contact     > Twitter: https://twitter.com/averyark_
    Created     > 26/05/2026
--]]

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const Craftsman = require("@game/ReplicatedStorage/Packages/Craftsman")

local BillboardTemplate = ReplicatedStorage.Resources.BillboardTemplate

local Billboard = {}

local function new_billboard(player, job)
    local character = player.Character
    if not character then return end

    if character:FindFirstChild("JobBillboard") then
        character.JobBillboard.Label.Text = job
        return
    end

    local billboard = BillboardTemplate:Clone()
    billboard.Name = "JobBillboard"
    billboard.Adornee = character:WaitForChild("HumanoidRootPart")
    billboard.Parent = character

    local label = billboard.Label
    label.Text = job
end

Craftsman.DataServer.Loaded:Connect(function(player)
Craftsman.DataServer:GetProducer(player):subscribe(function(s) return s.Job end,
    function(job_name)
        new_billboard(player, job_name)
    end)
end)

Craftsman.Entity.Spawned:Connect(function(entity)
    if not entity.Player then
        return
    end

    local data = Craftsman.DataServer:GetState(entity.Player)

    new_billboard(entity.Player, data.Job)
end)

return Billboard
