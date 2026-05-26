--!nonstrict
--[[
    FileName    > Job.luau
    Author      > AveryArk
    Contact     > Twitter: https://twitter.com/averyark_
    Created     > 26/05/2026
--]]

const Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

const Craftsman = require("../Packages/Craftsman")
const JobLookup = require("../Shared/Lookups/JobLookup")
const JobNetwork = require("../Shared/Network/JobNetwork")

local Player = Players.LocalPlayer
local Gui = Player:WaitForChild("PlayerGui") :: StarterGui
local JobInterface = Gui:WaitForChild("Jobs")

local JobTemplate = JobInterface.Jobs.Job:Clone()

local Job = {}
Job.CurrentJob = "Citizen"

local function new_job_frame(lookup: typeof(JobLookup.Citizen))
    local frame = JobTemplate:Clone()
    frame.Name = lookup.Name
    frame.Text = lookup.Name

    frame.Parent = JobInterface.Jobs

    frame.Activated:Connect(function()
        JobNetwork.packets.RequestJob.send({
            JobName = lookup.Name,
        })
        Craftsman.PrintUtil:Print(`Requested job change to {lookup.Name}`)
    end)
end

local function job_updated(new_job: string)
    --
    Job.CurrentJob = new_job

    JobInterface.Label.Text = `Current Job: {new_job}`
    --

    for _, job_frame in JobInterface.Jobs:GetChildren() do
        if not job_frame:IsA("GuiObject") then
            continue
        end
        --
        if job_frame.Name == new_job then
            job_frame.BackgroundColor3 = Color3.fromRGB(220, 220, 220)
        else
            job_frame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        end
    end
end

function Job:Init()
    --
    for _, job_frame in JobInterface.Jobs:GetChildren() do
        if not job_frame:IsA("GuiObject") then
            continue
        end

        job_frame:Destroy()
    end
    --

    --
    for _, job_lookup in JobLookup do
        new_job_frame(job_lookup)
    end
    --

    Craftsman.DataClient:Observe(function(state) return {
        Job = state.Job,
    } end, function(new)
        Craftsman.PrintUtil:Print(`Current job updated to {new}`)
        job_updated(new)
    end)
end

return Job
