--!nonstrict
--[[
    FileName    > JobNetwork.luau
    Author      > AveryArk
    Contact     > Twitter: https://twitter.com/averyark_
    Created     > 26/05/2026
--]]

const ByteNet = require("../../Packages/ByteNet")

return ByteNet.defineNamespace("Job", function()
	return {
		packets = {
            RequestJob = ByteNet.definePacket({
                value = ByteNet.struct({
                    JobName = ByteNet.string,
                })
            }),
        },
        queries = {
        },

	}
end)
