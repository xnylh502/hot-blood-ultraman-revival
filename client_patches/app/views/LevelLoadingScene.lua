local var_0_0 = class("LevelLoadingScene", function()
	return cc.Scene:create()
end)

function var_0_0.ctor(arg_2_0, arg_2_1)
	arg_2_0.func = arg_2_1

	-- [SLIME PATCH] 每次进关重置史莱姆判定
	_G.SLIME_LEVEL = nil

	ccs.ArmatureDataManager:destroyInstance()
	ccs.GUIReader:destroyInstance()
	cc.Director:getInstance():purgeCachedData()
	cc.SpriteFrameCache:getInstance():removeUnusedSpriteFrames()
	cc.Director:getInstance():getTextureCache():removeUnusedTextures()
	LoadRes.showLoadLayer(arg_2_0)
	arg_2_0:showLoadRes()
end

function var_0_0.showLoadRes(arg_3_0)
	local function var_3_0()
		arg_3_0.func()
	end

	LoadRes.loadHeroBagRes(arg_3_0, var_3_0)
end

return var_0_0
