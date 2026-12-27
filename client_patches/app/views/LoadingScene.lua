require("app.AudioUtil")

local var_0_0 = class("LoadingScene", cc.load("mvc").ViewBase)
local var_0_1 = require("app.models.UserModel")
local var_0_2 = require("app/db/EnemyPropReader")
local var_0_3 = require("app.models.EModel")
local var_0_4 = require("app.views.sprites.ESprite")
local var_0_5 = require("app.db.StrategyDataReader")
local var_0_6 = require("app.db.ForgeDateReader")

function var_0_0.onCreate(arg_1_0, arg_1_1)
	AudioUtil.stopBGMusic()

	local var_1_0 = cc.LayerColor:create(cc.c4b(0, 0, 0, 255))

	arg_1_0:addChild(var_1_0)

	local var_1_1 = cc.Sprite:create("image/small_aoteman.png")

	var_1_1:setPosition(display.cx - 260, display.cy + 10)
	arg_1_0:addChild(var_1_1)

	local var_1_2 = 0
	local var_1_3 = ccui.LoadingBar:create("image/ao_radiate_ray.png", var_1_2)

	var_1_3:setPosition(display.cx, display.cy)
	arg_1_0:addChild(var_1_3, 1000)

	local var_1_4 = cc.Sprite:create("image/ao_skill_light.png")

	var_1_4:setPosition(var_1_3:getContentSize().width * var_1_3:getPercent() / 100 + 10, var_1_3:getContentSize().height / 2)
	var_1_3:addChild(var_1_4)
	ccs.ArmatureDataManager:getInstance():addArmatureFileInfo("demon_0130.png", "demon_0130.plist", "demon_013.csb")

	arg_1_0.player = var_0_4:create("demon_013", var_0_3:create(40152, 640, cc.p(display.cx + 250, display.cy), arg_1_1))

	arg_1_0.player:setScale(0.5)

	arg_1_0.player.model.propData.speed = 0
	arg_1_0.player.model.speed = 0

	arg_1_0.player:setPos(display.cx + 300, display.cy - 35)
	arg_1_0:addChild(arg_1_0.player, 1)

	local var_1_5 = ccui.Text:create("", GAME_FONT_NAME.ARIAL, 24)

	var_1_5:setString(var_0_5:getData(math.random(9)).content)
	var_1_5:setPosition(var_1_3:getContentSize().width / 2, -80)
	var_1_5:setColor(cc.c3b(255, 255, 255))
	var_1_3:addChild(var_1_5)
	arg_1_0:registerScriptHandler(function(arg_2_0)
		if arg_2_0 == "enterTransitionFinish" then
			performWithDelay(arg_1_0, function()
				var_0_1:createTimeNode(arg_1_0)
				ccs.ArmatureDataManager:destroyInstance()
				ccs.GUIReader:destroyInstance()
				cc.SpriteFrameCache:getInstance():removeUnusedSpriteFrames()
				cc.Director:getInstance():getTextureCache():removeUnusedTextures()
				cc.Director:getInstance():purgeCachedData()

				local var_3_0 = false
				local var_3_1 = 0
				local var_3_2 = {}
				local var_3_3 = 0
				local var_3_4 = arg_1_1.isEasy and not arg_1_1.isCrazed and 0 or 5
				local var_3_5 = arg_1_1.level

				if arg_1_1.sceneId == 0 then
					arg_1_1.level = 81
				end

				local var_3_6 = arg_1_1.level

				if arg_1_1.isWuJin then
					local var_3_7 = var_0_6:getFamLevelData(var_3_6)

					var_3_6 = var_3_7.map1[1]
					var_3_4 = var_3_7.map1[3] == 0 and 0 or 5
				end

				local var_3_8 = math.floor((var_3_6 - 1) / 10) + 1

				for iter_3_0 = 1, 41 do
					local var_3_9 = var_3_8 .. math.floor((var_3_6 - (var_3_8 - 1) * 10) / 10) .. math.floor(var_3_6 % 10) .. math.floor(var_3_4 + iter_3_0 / 10) .. math.floor(iter_3_0 % 10)
					local var_3_10 = arg_1_1.isWuJin and var_0_2:getMjEnemy(var_3_9) or var_0_2:getEnemy(var_3_9)

					if arg_1_1.isCrazed then
						var_3_10 = var_0_2:getDyEnemy(var_3_9)
					end

					local var_3_11 = false

					if var_3_10 == nil then
						var_3_11 = true
					end

					if var_3_11 then
						var_3_9 = var_3_8 .. math.floor((var_3_6 - (var_3_8 - 1) * 10) / 10) .. math.floor(var_3_6 % 10) .. var_3_4 + 4 .. "1"
						var_3_10 = arg_1_1.isWuJin and var_0_2:getMjEnemy(var_3_9) or var_0_2:getEnemy(var_3_9)

						if arg_1_1.isCrazed then
							var_3_10 = var_0_2:getDyEnemy(var_3_9)
						end
					end

					print("=========> enemy id:" .. var_3_9)

					if iter_3_0 == 1 then
						var_3_2[#var_3_2 + 1] = var_3_10.img
					else
						local var_3_12 = false

						for iter_3_1 = 1, #var_3_2 do
							if var_3_2[iter_3_1] == var_3_10.img then
								var_3_12 = true

								break
							end
						end

						if var_3_12 == false then
							var_3_2[#var_3_2 + 1] = var_3_10.img
						end
					end

					if var_3_11 then
						break
					end
				end

				if arg_1_1.sceneId == 0 then
					arg_1_1.level = var_3_5
				end

				for iter_3_2 = 1, #var_3_2 do
					-- block empty
				end

				local function var_3_13(arg_4_0)
					local var_4_0 = var_3_2[var_3_1]

					arg_1_0:attackEffectLoad(var_4_0)
					-- [SLIME PATCH] 把 demon_019 的纹理换成史莱姆图集，csb 骨架保持不变
					local _sp, _sq = var_4_0, var_4_0

					if var_4_0 == "demon_019" then
						if _G.SLIME_LEVEL == nil then
							_G.SLIME_LEVEL = (math.random() < (SLIME_SPAWN_CHANCE or 0.2))
						end

						if _G.SLIME_LEVEL then
							_sp = "demon9999"
							_sq = "demon9999"
						end
					end

					ccs.ArmatureDataManager:getInstance():addArmatureFileInfo(_sp .. "0.png", _sq .. "0.plist", var_4_0 .. ".csb")

					var_3_0 = false
				end

				local function var_3_14()
					display.loadSpriteFrames("anim/player/effect_2.plist", "anim/player/effect_2.png")
					ccs.ArmatureDataManager:getInstance():addArmatureFileInfo("anim/player/effect_1.png", "anim/player/effect_1.plist", "anim/player/shizi1.csb")
					ccs.ArmatureDataManager:getInstance():addArmatureFileInfo("anim/player/skill5gc0.png", "anim/player/skill5gc0.plist", "anim/player/skill5gc.csb")

					if arg_1_1.sceneId == 0 then
						display.loadSpriteFrames(GAME_ANIM.PLAYER8_PLIST, GAME_ANIM.PLAYER8_IMAGE)
					end

					display.loadSpriteFrames(GAME_ANIM.PLAYER5_PLIST, GAME_ANIM.PLAYER5_IMAGE)

					if var_0_1:getImageId() == 1 then
						ccs.ArmatureDataManager:getInstance():addArmatureFileInfo(GAME_ANIM.PLAYER1_IMAGE, GAME_ANIM.PLAYER1_PLIST, GAME_ANIM.PLAYER1_CSB)
						ccs.ArmatureDataManager:getInstance():addArmatureFileInfo(GAME_ANIM.EFFECT_IMAGE, GAME_ANIM.EFFECT_PLIST, GAME_ANIM.PLAYER1_CSB)
					elseif var_0_1:getImageId() == 2 then
						ccs.ArmatureDataManager:getInstance():addArmatureFileInfo(GAME_ANIM.PLAYER2_IMAGE, GAME_ANIM.PLAYER2_PLIST, GAME_ANIM.PLAYER2_CSB)
						ccs.ArmatureDataManager:getInstance():addArmatureFileInfo(GAME_ANIM.EFFECT_IMAGE, GAME_ANIM.EFFECT_PLIST, GAME_ANIM.PLAYER2_CSB)
					elseif var_0_1:getImageId() == 3 then
						ccs.ArmatureDataManager:getInstance():addArmatureFileInfo(GAME_ANIM.PLAYER3_IMAGE, GAME_ANIM.PLAYER3_PLIST, GAME_ANIM.PLAYER3_CSB)
						ccs.ArmatureDataManager:getInstance():addArmatureFileInfo(GAME_ANIM.EFFECT_IMAGE, GAME_ANIM.EFFECT_PLIST, GAME_ANIM.PLAYER3_CSB)
					elseif var_0_1:getImageId() == 4 then
						ccs.ArmatureDataManager:getInstance():addArmatureFileInfo(GAME_ANIM.PLAYER4_IMAGE, GAME_ANIM.PLAYER4_PLIST, GAME_ANIM.PLAYER4_CSB)
						ccs.ArmatureDataManager:getInstance():addArmatureFileInfo(GAME_ANIM.EFFECT_IMAGE, GAME_ANIM.EFFECT_PLIST, GAME_ANIM.PLAYER4_CSB)
					elseif var_0_1:getImageId() == 5 then
						ccs.ArmatureDataManager:getInstance():addArmatureFileInfo(GAME_ANIM.PLAYER5_IMAGE, GAME_ANIM.PLAYER5_PLIST, GAME_ANIM.PLAYER5_CSB)
						ccs.ArmatureDataManager:getInstance():addArmatureFileInfo(GAME_ANIM.EFFECT_IMAGE, GAME_ANIM.EFFECT_PLIST, GAME_ANIM.PLAYER5_CSB)
					elseif var_0_1:getImageId() == 6 then
						ccs.ArmatureDataManager:getInstance():addArmatureFileInfo(GAME_ANIM.PLAYER6_IMAGE, GAME_ANIM.PLAYER6_PLIST, GAME_ANIM.PLAYER6_CSB)
						ccs.ArmatureDataManager:getInstance():addArmatureFileInfo(GAME_ANIM.EFFECT_IMAGE, GAME_ANIM.EFFECT_PLIST, GAME_ANIM.PLAYER6_CSB)
					elseif var_0_1:getImageId() == 7 then
						ccs.ArmatureDataManager:getInstance():addArmatureFileInfo(GAME_ANIM.PLAYER7_IMAGE, GAME_ANIM.PLAYER7_PLIST, GAME_ANIM.PLAYER7_CSB)
						ccs.ArmatureDataManager:getInstance():addArmatureFileInfo(GAME_ANIM.EFFECT_IMAGE, GAME_ANIM.EFFECT_PLIST, GAME_ANIM.PLAYER7_CSB)
					elseif var_0_1:getImageId() == 8 then
						ccs.ArmatureDataManager:getInstance():addArmatureFileInfo(GAME_ANIM.PLAYER8_IMAGE, GAME_ANIM.PLAYER8_PLIST, GAME_ANIM.PLAYER8_CSB)
						ccs.ArmatureDataManager:getInstance():addArmatureFileInfo(GAME_ANIM.EFFECT_IMAGE, GAME_ANIM.EFFECT_PLIST, GAME_ANIM.PLAYER8_CSB)
					elseif var_0_1:getImageId() == 9 then
						ccs.ArmatureDataManager:getInstance():addArmatureFileInfo(GAME_ANIM.PLAYER9_IMAGE, GAME_ANIM.PLAYER9_PLIST, GAME_ANIM.PLAYER9_CSB)
						ccs.ArmatureDataManager:getInstance():addArmatureFileInfo(GAME_ANIM.EFFECT_IMAGE, GAME_ANIM.EFFECT_PLIST, GAME_ANIM.PLAYER9_CSB)
					else
						ccs.ArmatureDataManager:getInstance():addArmatureFileInfo(GAME_ANIM.PLAYER1_IMAGE, GAME_ANIM.PLAYER1_PLIST, GAME_ANIM.PLAYER1_CSB)
						ccs.ArmatureDataManager:getInstance():addArmatureFileInfo(GAME_ANIM.EFFECT_IMAGE, GAME_ANIM.EFFECT_PLIST, GAME_ANIM.PLAYER1_CSB)
					end

					var_3_0 = false

					if arg_1_1.isPk then
						if arg_1_1.player2.imageId == 1 then
							ccs.ArmatureDataManager:getInstance():addArmatureFileInfo(GAME_ANIM.PLAYER1_IMAGE, GAME_ANIM.PLAYER1_PLIST, GAME_ANIM.PLAYER1_CSB)
							ccs.ArmatureDataManager:getInstance():addArmatureFileInfo(GAME_ANIM.EFFECT_IMAGE, GAME_ANIM.EFFECT_PLIST, GAME_ANIM.PLAYER1_CSB)
						elseif arg_1_1.player2.imageId == 2 then
							ccs.ArmatureDataManager:getInstance():addArmatureFileInfo(GAME_ANIM.PLAYER2_IMAGE, GAME_ANIM.PLAYER2_PLIST, GAME_ANIM.PLAYER2_CSB)
							ccs.ArmatureDataManager:getInstance():addArmatureFileInfo(GAME_ANIM.EFFECT_IMAGE, GAME_ANIM.EFFECT_PLIST, GAME_ANIM.PLAYER2_CSB)
						elseif arg_1_1.player2.imageId == 3 then
							ccs.ArmatureDataManager:getInstance():addArmatureFileInfo(GAME_ANIM.PLAYER3_IMAGE, GAME_ANIM.PLAYER3_PLIST, GAME_ANIM.PLAYER3_CSB)
							ccs.ArmatureDataManager:getInstance():addArmatureFileInfo(GAME_ANIM.EFFECT_IMAGE, GAME_ANIM.EFFECT_PLIST, GAME_ANIM.PLAYER3_CSB)
						elseif arg_1_1.player2.imageId == 4 then
							ccs.ArmatureDataManager:getInstance():addArmatureFileInfo(GAME_ANIM.PLAYER4_IMAGE, GAME_ANIM.PLAYER4_PLIST, GAME_ANIM.PLAYER4_CSB)
							ccs.ArmatureDataManager:getInstance():addArmatureFileInfo(GAME_ANIM.EFFECT_IMAGE, GAME_ANIM.EFFECT_PLIST, GAME_ANIM.PLAYER4_CSB)
						elseif arg_1_1.player2.imageId == 5 then
							ccs.ArmatureDataManager:getInstance():addArmatureFileInfo(GAME_ANIM.PLAYER5_IMAGE, GAME_ANIM.PLAYER5_PLIST, GAME_ANIM.PLAYER5_CSB)
							ccs.ArmatureDataManager:getInstance():addArmatureFileInfo(GAME_ANIM.EFFECT_IMAGE, GAME_ANIM.EFFECT_PLIST, GAME_ANIM.PLAYER5_CSB)
						elseif arg_1_1.player2.imageId == 6 then
							ccs.ArmatureDataManager:getInstance():addArmatureFileInfo(GAME_ANIM.PLAYER6_IMAGE, GAME_ANIM.PLAYER6_PLIST, GAME_ANIM.PLAYER6_CSB)
							ccs.ArmatureDataManager:getInstance():addArmatureFileInfo(GAME_ANIM.EFFECT_IMAGE, GAME_ANIM.EFFECT_PLIST, GAME_ANIM.PLAYER6_CSB)
						elseif arg_1_1.player2.imageId == 7 then
							ccs.ArmatureDataManager:getInstance():addArmatureFileInfo(GAME_ANIM.PLAYER7_IMAGE, GAME_ANIM.PLAYER7_PLIST, GAME_ANIM.PLAYER7_CSB)
							ccs.ArmatureDataManager:getInstance():addArmatureFileInfo(GAME_ANIM.EFFECT_IMAGE, GAME_ANIM.EFFECT_PLIST, GAME_ANIM.PLAYER7_CSB)
						elseif arg_1_1.player2.imageId == 8 then
							ccs.ArmatureDataManager:getInstance():addArmatureFileInfo(GAME_ANIM.PLAYER8_IMAGE, GAME_ANIM.PLAYER8_PLIST, GAME_ANIM.PLAYER8_CSB)
							ccs.ArmatureDataManager:getInstance():addArmatureFileInfo(GAME_ANIM.EFFECT_IMAGE, GAME_ANIM.EFFECT_PLIST, GAME_ANIM.PLAYER8_CSB)
						elseif arg_1_1.player2.imageId == 9 then
							ccs.ArmatureDataManager:getInstance():addArmatureFileInfo(GAME_ANIM.PLAYER9_IMAGE, GAME_ANIM.PLAYER9_PLIST, GAME_ANIM.PLAYER9_CSB)
							ccs.ArmatureDataManager:getInstance():addArmatureFileInfo(GAME_ANIM.EFFECT_IMAGE, GAME_ANIM.EFFECT_PLIST, GAME_ANIM.PLAYER9_CSB)
						else
							ccs.ArmatureDataManager:getInstance():addArmatureFileInfo(GAME_ANIM.PLAYER1_IMAGE, GAME_ANIM.PLAYER1_PLIST, GAME_ANIM.PLAYER1_CSB)
							ccs.ArmatureDataManager:getInstance():addArmatureFileInfo(GAME_ANIM.EFFECT_IMAGE, GAME_ANIM.EFFECT_PLIST, GAME_ANIM.PLAYER1_CSB)
						end
					end
				end

				local function var_3_15()
					display.loadSpriteFrames("cui/image/jinggao.plist", "cui/image/jinggao.png")
					display.loadSpriteFrames("plist/zoom_effect.plist", "plist/zoom_effect.png")

					local var_6_0 = {}

					for iter_6_0 = 1, 7 do
						var_6_0[iter_6_0] = cc.SpriteFrameCache:getInstance():getSpriteFrame("up_0" .. iter_6_0 .. ".png")
					end

					cc.AnimationCache:getInstance():addAnimation(display.newAnimation(var_6_0, 0.1), "zoom_up")

					local var_6_1 = {}

					for iter_6_1 = 1, 7 do
						var_6_1[iter_6_1] = cc.SpriteFrameCache:getInstance():getSpriteFrame("up_0" .. 8 - iter_6_1 .. ".png")
					end

					cc.AnimationCache:getInstance():addAnimation(display.newAnimation(var_6_1, 0.1), "zoom_down")

					var_3_0 = false
				end

				local function var_3_16()
					arg_1_0:buffEffect()

					var_3_0 = false
				end

				local function var_3_17()
					arg_1_0:effect1()

					var_3_0 = false
				end

				local function var_3_18()
					arg_1_0:effect2()

					var_3_0 = false
				end

				local function var_3_19()
					display.loadSpriteFrames("cui/anim/tx_bianshen.plist", "cui/anim/tx_bianshen.png")
					cc.AnimationCache:getInstance():addAnimations("cui/anim/hero_bianshen.plist")

					var_3_0 = false

					display.loadSpriteFrames("plist/hit_bati.plist", "plist/hit_bati.png")

					local var_10_0 = {}

					for iter_10_0 = 1, 3 do
						var_10_0[iter_10_0] = cc.SpriteFrameCache:getInstance():getSpriteFrame("bati_0" .. iter_10_0 - 1 .. ".png")
					end

					cc.AnimationCache:getInstance():addAnimation(display.newAnimation(var_10_0, 0.1), "hit_bati")
					display.loadSpriteFrames("plist/bati.plist", "plist/bati.png")

					local var_10_1 = {}

					for iter_10_1 = 1, 3 do
						var_10_1[iter_10_1] = cc.SpriteFrameCache:getInstance():getSpriteFrame("bati_00" .. iter_10_1 .. ".png")
					end

					cc.AnimationCache:getInstance():addAnimation(display.newAnimation(var_10_1, 0.1), "bati")
				end

				local function var_3_20()
					display.loadSpriteFrames("plist/start_num.plist", "plist/start_num.pvr.ccz")
					display.loadSpriteFrames("image/baoji.plist", "image/baoji.png")
					display.loadSpriteFrames("plist/Plist.plist", "plist/Plist.png")

					local var_11_0 = {}

					for iter_11_0 = 1, 9 do
						var_11_0[iter_11_0] = cc.SpriteFrameCache:getInstance():getSpriteFrame("huixue_00" .. iter_11_0 .. ".png")
					end

					for iter_11_1 = 10, 11 do
						var_11_0[iter_11_1] = cc.SpriteFrameCache:getInstance():getSpriteFrame("huixue_01" .. iter_11_1 - 10 .. ".png")
					end

					cc.AnimationCache:getInstance():addAnimation(display.newAnimation(var_11_0, 0.08), "effect_restore")

					var_3_0 = false
				end

				local function var_3_21()
					display.loadSpriteFrames("plist/light_anim.plist", "plist/light_anim.pvr.ccz")

					local var_12_0 = {}

					for iter_12_0 = 1, 4 do
						var_12_0[iter_12_0] = cc.SpriteFrameCache:getInstance():getSpriteFrame("light" .. iter_12_0 .. ".png")
					end

					cc.AnimationCache:getInstance():addAnimation(display.newAnimation(var_12_0, 0.1), "light_anim")
					arg_1_0.player.anim:play("hit")
					performWithDelay(arg_1_0, function()
						arg_1_0:getApp():enterScene("MainScene", arg_1_1)
					end, 1.2)
				end

				function loaded()
					var_3_0 = true

					if var_3_1 <= #var_3_2 then
						cc.Director:getInstance():getTextureCache():addImageAsync(var_3_2[var_3_1] .. "0.png", var_3_13)
					elseif var_3_1 == #var_3_2 + 1 then
						if var_0_1:getImageId() == 1 then
							cc.Director:getInstance():getTextureCache():addImageAsync(GAME_ANIM.PLAYER1_IMAGE, var_3_14)
						elseif var_0_1:getImageId() == 2 then
							cc.Director:getInstance():getTextureCache():addImageAsync(GAME_ANIM.PLAYER2_IMAGE, var_3_14)
						elseif var_0_1:getImageId() == 3 then
							cc.Director:getInstance():getTextureCache():addImageAsync(GAME_ANIM.PLAYER3_IMAGE, var_3_14)
						elseif var_0_1:getImageId() == 4 then
							cc.Director:getInstance():getTextureCache():addImageAsync(GAME_ANIM.PLAYER4_IMAGE, var_3_14)
						elseif var_0_1:getImageId() == 5 then
							cc.Director:getInstance():getTextureCache():addImageAsync(GAME_ANIM.PLAYER5_IMAGE, var_3_14)
						elseif var_0_1:getImageId() == 6 then
							cc.Director:getInstance():getTextureCache():addImageAsync(GAME_ANIM.PLAYER6_IMAGE, var_3_14)
						elseif var_0_1:getImageId() == 7 then
							cc.Director:getInstance():getTextureCache():addImageAsync(GAME_ANIM.PLAYER7_IMAGE, var_3_14)
						elseif var_0_1:getImageId() == 8 then
							cc.Director:getInstance():getTextureCache():addImageAsync(GAME_ANIM.PLAYER8_IMAGE, var_3_14)
						elseif var_0_1:getImageId() == 9 then
							cc.Director:getInstance():getTextureCache():addImageAsync(GAME_ANIM.PLAYER9_IMAGE, var_3_14)
						else
							cc.Director:getInstance():getTextureCache():addImageAsync(GAME_ANIM.PLAYER1_IMAGE, var_3_14)
						end
					elseif var_3_1 == #var_3_2 + 2 then
						cc.Director:getInstance():getTextureCache():addImageAsync("cui/image/jinggao.png", var_3_15)
					elseif var_3_1 == #var_3_2 + 3 then
						cc.Director:getInstance():getTextureCache():addImageAsync("plist/buff_effect.png", var_3_16)
					elseif var_3_1 == #var_3_2 + 4 then
						cc.Director:getInstance():getTextureCache():addImageAsync("plist/effect1.png", var_3_17)
					elseif var_3_1 == #var_3_2 + 5 then
						cc.Director:getInstance():getTextureCache():addImageAsync("plist/effect2.png", var_3_18)
					elseif var_3_1 == #var_3_2 + 6 then
						cc.Director:getInstance():getTextureCache():addImageAsync("cui/anim/tx_bianshen.png", var_3_19)
					elseif var_3_1 == #var_3_2 + 7 then
						cc.Director:getInstance():getTextureCache():addImageAsync("plist/start_num.pvr.ccz", var_3_20)
					elseif var_3_1 == #var_3_2 + 8 then
						cc.Director:getInstance():getTextureCache():addImageAsync("plist/light_anim.pvr.ccz", var_3_21)
					end
				end

				local function var_3_22(arg_15_0)
					arg_1_0.player:onUpdate(0, 1140, 0, 0, 0, 0, arg_15_0)

					if var_3_0 then
						return
					end

					var_3_1 = var_3_1 + 1

					var_1_3:setPercent(math.floor(var_3_1 / (#var_3_2 + 8) * 100))
					var_1_4:setPosition(var_1_3:getContentSize().width * var_1_3:getPercent() / 100 + 10, var_1_3:getContentSize().height / 2)
					loaded()
				end

				arg_1_0:scheduleUpdateWithPriorityLua(var_3_22, 0)
			end, 0.5)
		end
	end)
end

function var_0_0.attackEffectLoad(arg_16_0, arg_16_1)
	if arg_16_1 == "demon_001" then
		display.loadSpriteFrames("plist/attack_effect1.plist", "plist/attack_effect1.png")

		local var_16_0 = {}

		for iter_16_0 = 1, 3 do
			var_16_0[iter_16_0] = cc.SpriteFrameCache:getInstance():getSpriteFrame("zhuaji_00" .. iter_16_0 .. ".png")
		end

		cc.AnimationCache:getInstance():addAnimation(display.newAnimation(var_16_0, 0.1), "attack_effect_1")
	elseif arg_16_1 == "demon_002" then
		display.loadSpriteFrames("plist/attack_effect3.plist", "plist/attack_effect3.png")

		local var_16_1 = {}

		for iter_16_1 = 3, 8 do
			var_16_1[iter_16_1] = cc.SpriteFrameCache:getInstance():getSpriteFrame("ddph_" .. iter_16_1 .. ".png")
		end

		cc.AnimationCache:getInstance():addAnimation(display.newAnimation(var_16_1, 0.1), "attack_effect_3")
		display.loadSpriteFrames("plist/attack_effect16.plist", "plist/attack_effect16.png")

		local var_16_2 = {}

		for iter_16_2 = 1, 6 do
			var_16_2[iter_16_2] = cc.SpriteFrameCache:getInstance():getSpriteFrame("baoz_attack_0" .. iter_16_2 .. ".png")
		end

		cc.AnimationCache:getInstance():addAnimation(display.newAnimation(var_16_2, 0.1), "attack_effect_16")
	elseif arg_16_1 == "demon_003" then
		-- block empty
	elseif arg_16_1 == "demon_004" then
		display.loadSpriteFrames("plist/attack_effect2.plist", "plist/attack_effect2.png")

		local var_16_3 = {}

		for iter_16_3 = 1, 5 do
			var_16_3[iter_16_3] = cc.SpriteFrameCache:getInstance():getSpriteFrame("xishou_0" .. iter_16_3 .. ".png")
		end

		cc.AnimationCache:getInstance():addAnimation(display.newAnimation(var_16_3, 0.08), "attack_effect_2_1")

		local var_16_4 = {}

		for iter_16_4 = 1, 8 do
			var_16_4[iter_16_4] = cc.SpriteFrameCache:getInstance():getSpriteFrame("x_jiguang_0000" .. iter_16_4 .. ".png")
		end

		cc.AnimationCache:getInstance():addAnimation(display.newAnimation(var_16_4, 0.1), "attack_effect_2")
	elseif arg_16_1 == "demon_005" then
		display.loadSpriteFrames("plist/attack_effect24.plist", "plist/attack_effect24.png")

		local var_16_5 = {}

		for iter_16_5 = 1, 4 do
			var_16_5[iter_16_5] = cc.SpriteFrameCache:getInstance():getSpriteFrame("qiangkou_0" .. iter_16_5 .. ".png")
		end

		cc.AnimationCache:getInstance():addAnimation(display.newAnimation(var_16_5, 0.08), "attack_effect_24_1")

		local var_16_6 = {}

		for iter_16_6 = 1, 3 do
			var_16_6[iter_16_6] = cc.SpriteFrameCache:getInstance():getSpriteFrame("guangqiu_0" .. iter_16_6 .. ".png")
		end

		cc.AnimationCache:getInstance():addAnimation(display.newAnimation(var_16_6, 0.1), "attack_effect_24_2")
	elseif arg_16_1 == "demon_006" then
		-- block empty
	elseif arg_16_1 == "demon_007" then
		display.loadSpriteFrames("plist/attack_effect16.plist", "plist/attack_effect16.png")

		local var_16_7 = {}

		for iter_16_7 = 1, 6 do
			var_16_7[iter_16_7] = cc.SpriteFrameCache:getInstance():getSpriteFrame("baoz_attack_0" .. iter_16_7 .. ".png")
		end

		cc.AnimationCache:getInstance():addAnimation(display.newAnimation(var_16_7, 0.1), "attack_effect_16")
	elseif arg_16_1 == "demon_008" then
		display.loadSpriteFrames("plist/attack_effect17.plist", "plist/attack_effect17.png")

		local var_16_8 = {}

		for iter_16_8 = 1, 9 do
			var_16_8[iter_16_8] = cc.SpriteFrameCache:getInstance():getSpriteFrame("guangq_attack_0" .. iter_16_8 - 1 .. ".png")
		end

		cc.AnimationCache:getInstance():addAnimation(display.newAnimation(var_16_8, 0.05), "attack_effect_17")
	elseif arg_16_1 == "demon_009" then
		display.loadSpriteFrames("plist/attack_effect16.plist", "plist/attack_effect16.png")

		local var_16_9 = {}

		for iter_16_9 = 1, 6 do
			var_16_9[iter_16_9] = cc.SpriteFrameCache:getInstance():getSpriteFrame("baoz_attack_0" .. iter_16_9 .. ".png")
		end

		cc.AnimationCache:getInstance():addAnimation(display.newAnimation(var_16_9, 0.1), "attack_effect_16")
		display.loadSpriteFrames("plist/attack_effect18.plist", "plist/attack_effect18.png")

		local var_16_10 = {}

		for iter_16_10 = 1, 3 do
			var_16_10[iter_16_10] = cc.SpriteFrameCache:getInstance():getSpriteFrame("yxian_0" .. iter_16_10 .. ".png")
		end

		cc.AnimationCache:getInstance():addAnimation(display.newAnimation(var_16_10, 0.1), "attack_effect_18")
	elseif arg_16_1 == "demon_010" then
		-- block empty
	elseif arg_16_1 == "demon_011" then
		display.loadSpriteFrames("plist/attack_effect19.plist", "plist/attack_effect19.png")

		local var_16_11 = {}

		for iter_16_11 = 1, 9 do
			var_16_11[iter_16_11] = cc.SpriteFrameCache:getInstance():getSpriteFrame("attack011_zadi_tx_0" .. iter_16_11 .. ".png")
		end

		for iter_16_12 = 10, 10 do
			var_16_11[iter_16_12] = cc.SpriteFrameCache:getInstance():getSpriteFrame("attack011_zadi_tx_" .. iter_16_12 .. ".png")
		end

		cc.AnimationCache:getInstance():addAnimation(display.newAnimation(var_16_11, 0.07), "attack_effect_19")
	elseif arg_16_1 == "demon_012" then
		-- block empty
	elseif arg_16_1 == "demon_013" then
		display.loadSpriteFrames("plist/attack_effect6.plist", "plist/attack_effect6.png")

		local var_16_12 = {}

		for iter_16_13 = 1, 5 do
			var_16_12[iter_16_13] = cc.SpriteFrameCache:getInstance():getSpriteFrame("zaikai_he_tx_0" .. iter_16_13 .. ".png")
		end

		cc.AnimationCache:getInstance():addAnimation(display.newAnimation(var_16_12, 0.1), "attack_effect_6")
	elseif arg_16_1 == "demon_014" then
		display.loadSpriteFrames("plist/attack_effect7.plist", "plist/attack_effect7.png")

		local var_16_13 = {}

		for iter_16_14 = 1, 5 do
			var_16_13[iter_16_14] = cc.SpriteFrameCache:getInstance():getSpriteFrame("tiaochu_0000" .. iter_16_14 - 1 .. ".png")
		end

		cc.AnimationCache:getInstance():addAnimation(display.newAnimation(var_16_13, 0.1), "attack_effect_7")
	elseif arg_16_1 == "demon_015" then
		display.loadSpriteFrames("plist/attack_effect8.plist", "plist/attack_effect8.png")

		local var_16_14 = {}

		for iter_16_15 = 1, 6 do
			var_16_14[iter_16_15] = cc.SpriteFrameCache:getInstance():getSpriteFrame("demon015_cd_tx_00" .. iter_16_15 .. ".png")
		end

		cc.AnimationCache:getInstance():addAnimation(display.newAnimation(var_16_14, 0.1), "attack_effect_8")
	elseif arg_16_1 == "demon_016" then
		display.loadSpriteFrames("plist/attack_effect20.plist", "plist/attack_effect20.png")

		local var_16_15 = {}

		for iter_16_16 = 1, 3 do
			var_16_15[iter_16_16] = cc.SpriteFrameCache:getInstance():getSpriteFrame("daoguang_0000" .. iter_16_16 .. ".png")
		end

		cc.AnimationCache:getInstance():addAnimation(display.newAnimation(var_16_15, 0.1), "attack_effect_20")
	elseif arg_16_1 == "demon_017" then
		display.loadSpriteFrames("plist/attack_effect21.plist", "plist/attack_effect21.png")

		local var_16_16 = {}

		for iter_16_17 = 1, 3 do
			var_16_16[iter_16_17] = cc.SpriteFrameCache:getInstance():getSpriteFrame("lg_0" .. iter_16_17 .. ".png")
		end

		cc.AnimationCache:getInstance():addAnimation(display.newAnimation(var_16_16, 0.1), "attack_effect_21")
	elseif arg_16_1 == "demon_018" then
		display.loadSpriteFrames("plist/attack_effect23.plist", "plist/attack_effect23.png")

		local var_16_17 = {}

		for iter_16_18 = 1, 3 do
			var_16_17[iter_16_18] = cc.SpriteFrameCache:getInstance():getSpriteFrame("dian_0000" .. iter_16_18 .. ".png")
		end

		cc.AnimationCache:getInstance():addAnimation(display.newAnimation(var_16_17, 0.1), "attack_effect_23")
	elseif arg_16_1 == "demon_019" then
		display.loadSpriteFrames("plist/attack_effect16.plist", "plist/attack_effect16.png")

		local var_16_18 = {}

		for iter_16_19 = 1, 6 do
			var_16_18[iter_16_19] = cc.SpriteFrameCache:getInstance():getSpriteFrame("baoz_attack_0" .. iter_16_19 .. ".png")
		end

		cc.AnimationCache:getInstance():addAnimation(display.newAnimation(var_16_18, 0.1), "attack_effect_16")
	elseif arg_16_1 == "demon_020" then
		display.loadSpriteFrames("plist/attack_effect5.plist", "plist/attack_effect5.png")

		local var_16_19 = {}

		for iter_16_20 = 1, 7 do
			var_16_19[iter_16_20] = cc.SpriteFrameCache:getInstance():getSpriteFrame("jianqi_0000" .. iter_16_20 - 1 .. ".png")
		end

		cc.AnimationCache:getInstance():addAnimation(display.newAnimation(var_16_19, 0.08), "attack_effect_5")
	elseif arg_16_1 == "demon_021" then
		-- block empty
	elseif arg_16_1 == "demon_022" then
		-- block empty
	elseif arg_16_1 == "demon_023" then
		display.loadSpriteFrames("plist/attack_effect11.plist", "plist/attack_effect11.png")

		local var_16_20 = {}

		for iter_16_21 = 1, 4 do
			var_16_20[iter_16_21] = cc.SpriteFrameCache:getInstance():getSpriteFrame("boss_dahuoqiu_0000" .. iter_16_21 .. ".png")
		end

		cc.AnimationCache:getInstance():addAnimation(display.newAnimation(var_16_20, 0.1), "attack_effect_11")
		display.loadSpriteFrames("plist/fire.plist", "plist/fire.png")

		local var_16_21 = {}

		for iter_16_22 = 1, 7 do
			var_16_21[iter_16_22] = cc.SpriteFrameCache:getInstance():getSpriteFrame("dishanghuo_00" .. iter_16_22 .. ".png")
		end

		cc.AnimationCache:getInstance():addAnimation(display.newAnimation(var_16_21, 0.1), "attack_effect_62")
	elseif arg_16_1 == "demon_024" then
		-- block empty
	elseif arg_16_1 == "demon_025" then
		display.loadSpriteFrames("plist/poison_gas.plist", "plist/poison_gas.png")

		local var_16_22 = {}

		for iter_16_23 = 1, 9 do
			var_16_22[iter_16_23] = cc.SpriteFrameCache:getInstance():getSpriteFrame("dishangkoushui_00" .. iter_16_23 .. ".png")
		end

		cc.AnimationCache:getInstance():addAnimation(display.newAnimation(var_16_22, 0.1), "attack_effect_63")
	elseif arg_16_1 == "boss_001" then
		display.loadSpriteFrames("plist/attack_effect6.plist", "plist/attack_effect6.png")

		local var_16_23 = {}

		for iter_16_24 = 1, 5 do
			var_16_23[iter_16_24] = cc.SpriteFrameCache:getInstance():getSpriteFrame("zaikai_he_tx_0" .. iter_16_24 .. ".png")
		end

		cc.AnimationCache:getInstance():addAnimation(display.newAnimation(var_16_23, 0.08), "attack_effect_6")
		display.loadSpriteFrames("plist/attack_effect16.plist", "plist/attack_effect16.png")

		local var_16_24 = {}

		for iter_16_25 = 1, 6 do
			var_16_24[iter_16_25] = cc.SpriteFrameCache:getInstance():getSpriteFrame("baoz_attack_0" .. iter_16_25 .. ".png")
		end

		cc.AnimationCache:getInstance():addAnimation(display.newAnimation(var_16_24, 0.1), "attack_effect_16")
		display.loadSpriteFrames("plist/attack_effect28.plist", "plist/attack_effect28.png")

		local var_16_25 = {}

		for iter_16_26 = 1, 2 do
			var_16_25[iter_16_26] = cc.SpriteFrameCache:getInstance():getSpriteFrame("dun_0" .. iter_16_26 - 1 .. ".png")
		end

		cc.AnimationCache:getInstance():addAnimation(display.newAnimation(var_16_25, 0.1), "attack_effect_28")
	elseif arg_16_1 == "boss_002" then
		display.loadSpriteFrames("plist/attack_effect10.plist", "plist/attack_effect10.png")

		local var_16_26 = {}

		for iter_16_27 = 1, 5 do
			var_16_26[iter_16_27] = cc.SpriteFrameCache:getInstance():getSpriteFrame("boss_xiaoguoqiu_0000" .. iter_16_27 .. ".png")
		end

		cc.AnimationCache:getInstance():addAnimation(display.newAnimation(var_16_26, 0.1), "attack_effect_10")
		display.loadSpriteFrames("plist/attack_effect29.plist", "plist/attack_effect29.png")

		local var_16_27 = {}

		for iter_16_28 = 1, 5 do
			var_16_27[iter_16_28] = cc.SpriteFrameCache:getInstance():getSpriteFrame("luan_0" .. iter_16_28 - 1 .. ".png")
		end

		cc.AnimationCache:getInstance():addAnimation(display.newAnimation(var_16_27, 0.1), "attack_effect_29")
		display.loadSpriteFrames("plist/attack_effect11.plist", "plist/attack_effect11.png")

		local var_16_28 = {}

		for iter_16_29 = 1, 4 do
			var_16_28[iter_16_29] = cc.SpriteFrameCache:getInstance():getSpriteFrame("boss_dahuoqiu_0000" .. iter_16_29 .. ".png")
		end

		cc.AnimationCache:getInstance():addAnimation(display.newAnimation(var_16_28, 0.1), "attack_effect_11")
		display.loadSpriteFrames("plist/attack_effect16.plist", "plist/attack_effect16.png")

		local var_16_29 = {}

		for iter_16_30 = 1, 6 do
			var_16_29[iter_16_30] = cc.SpriteFrameCache:getInstance():getSpriteFrame("baoz_attack_0" .. iter_16_30 .. ".png")
		end

		cc.AnimationCache:getInstance():addAnimation(display.newAnimation(var_16_29, 0.1), "attack_effect_16")
	elseif arg_16_1 == "boss_003" then
		-- block empty
	elseif arg_16_1 == "boss_004" then
		display.loadSpriteFrames("plist/attack_effect13.plist", "plist/attack_effect13.png")

		local var_16_30 = {}

		for iter_16_31 = 1, 8 do
			var_16_30[iter_16_31] = cc.SpriteFrameCache:getInstance():getSpriteFrame("boss_bingwu_0000" .. iter_16_31 - 1 .. ".png")
		end

		cc.AnimationCache:getInstance():addAnimation(display.newAnimation(var_16_30, 0.05), "attack_effect_13")
		display.loadSpriteFrames("plist/attack_effect15.plist", "plist/attack_effect15.png")

		local var_16_31 = {}

		for iter_16_32 = 1, 7 do
			var_16_31[iter_16_32] = cc.SpriteFrameCache:getInstance():getSpriteFrame("boss_huoyan_0001" .. iter_16_32 - 1 .. ".png")
		end

		cc.AnimationCache:getInstance():addAnimation(display.newAnimation(var_16_31, 0.1), "attack_effect_15")
		display.loadSpriteFrames("plist/attack_effect10.plist", "plist/attack_effect10.png")

		local var_16_32 = {}

		for iter_16_33 = 1, 5 do
			var_16_32[iter_16_33] = cc.SpriteFrameCache:getInstance():getSpriteFrame("boss_xiaoguoqiu_0000" .. iter_16_33 .. ".png")
		end

		cc.AnimationCache:getInstance():addAnimation(display.newAnimation(var_16_32, 0.1), "attack_effect_10")
		display.loadSpriteFrames("plist/attack_effect27.plist", "plist/attack_effect27.png")

		local var_16_33 = {}

		for iter_16_34 = 1, 4 do
			var_16_33[iter_16_34] = cc.SpriteFrameCache:getInstance():getSpriteFrame("bingsui_0" .. iter_16_34 - 1 .. ".png")
		end

		cc.AnimationCache:getInstance():addAnimation(display.newAnimation(var_16_33, 0.1), "attack_effect_27")
		display.loadSpriteFrames("plist/attack_effect24.plist", "plist/attack_effect24.png")

		local var_16_34 = {}

		for iter_16_35 = 1, 3 do
			var_16_34[iter_16_35] = cc.SpriteFrameCache:getInstance():getSpriteFrame("guangqiu_0" .. iter_16_35 .. ".png")
		end

		cc.AnimationCache:getInstance():addAnimation(display.newAnimation(var_16_34, 0.1), "attack_effect_24_2")
	elseif arg_16_1 == "boss_005" then
		display.loadSpriteFrames("plist/attack_effect14.plist", "plist/attack_effect14.png")

		local var_16_35 = {}

		for iter_16_36 = 1, 6 do
			var_16_35[iter_16_36] = cc.SpriteFrameCache:getInstance():getSpriteFrame("huaheng_0000" .. iter_16_36 .. ".png")
		end

		cc.AnimationCache:getInstance():addAnimation(display.newAnimation(var_16_35, 0.1), "attack_effect_14")
		display.loadSpriteFrames("plist/attack_effect15.plist", "plist/attack_effect15.png")

		local var_16_36 = {}

		for iter_16_37 = 1, 7 do
			var_16_36[iter_16_37] = cc.SpriteFrameCache:getInstance():getSpriteFrame("boss_huoyan_0001" .. iter_16_37 - 1 .. ".png")
		end

		cc.AnimationCache:getInstance():addAnimation(display.newAnimation(var_16_36, 0.1), "attack_effect_15")
		display.loadSpriteFrames("plist/attack_effect10.plist", "plist/attack_effect10.png")

		local var_16_37 = {}

		for iter_16_38 = 1, 5 do
			var_16_37[iter_16_38] = cc.SpriteFrameCache:getInstance():getSpriteFrame("boss_xiaoguoqiu_0000" .. iter_16_38 .. ".png")
		end

		cc.AnimationCache:getInstance():addAnimation(display.newAnimation(var_16_37, 0.1), "attack_effect_10")
		display.loadSpriteFrames("plist/attack_effect11.plist", "plist/attack_effect11.png")

		local var_16_38 = {}

		for iter_16_39 = 1, 4 do
			var_16_38[iter_16_39] = cc.SpriteFrameCache:getInstance():getSpriteFrame("boss_dahuoqiu_0000" .. iter_16_39 .. ".png")
		end

		cc.AnimationCache:getInstance():addAnimation(display.newAnimation(var_16_38, 0.1), "attack_effect_11")
		display.loadSpriteFrames("plist/attack_effect16.plist", "plist/attack_effect16.png")

		local var_16_39 = {}

		for iter_16_40 = 1, 6 do
			var_16_39[iter_16_40] = cc.SpriteFrameCache:getInstance():getSpriteFrame("baoz_attack_0" .. iter_16_40 .. ".png")
		end

		cc.AnimationCache:getInstance():addAnimation(display.newAnimation(var_16_39, 0.1), "attack_effect_16")
		display.loadSpriteFrames("plist/attack_effect3.plist", "plist/attack_effect3.png")

		local var_16_40 = {}

		for iter_16_41 = 3, 8 do
			var_16_40[iter_16_41] = cc.SpriteFrameCache:getInstance():getSpriteFrame("ddph_" .. iter_16_41 .. ".png")
		end

		cc.AnimationCache:getInstance():addAnimation(display.newAnimation(var_16_40, 0.1), "attack_effect_3")
	elseif arg_16_1 == "boss_huangdi" then
		display.loadSpriteFrames("plist/boss_effect.plist", "plist/boss_effect.png")

		local var_16_41 = {}

		for iter_16_42 = 1, 4 do
			var_16_41[iter_16_42] = cc.SpriteFrameCache:getInstance():getSpriteFrame("ZiDan_0000" .. iter_16_42 .. ".png")
		end

		cc.AnimationCache:getInstance():addAnimation(display.newAnimation(var_16_41, 0.1), "boss_effect_1")

		local var_16_42 = {}

		for iter_16_43 = 1, 9 do
			var_16_42[iter_16_43] = cc.SpriteFrameCache:getInstance():getSpriteFrame("BaoZha_0000" .. iter_16_43 .. ".png")
		end

		for iter_16_44 = 10, 13 do
			var_16_42[iter_16_44] = cc.SpriteFrameCache:getInstance():getSpriteFrame("BaoZha_000" .. iter_16_44 .. ".png")
		end

		cc.AnimationCache:getInstance():addAnimation(display.newAnimation(var_16_42, 0.06), "boss_effect_2")
		display.loadSpriteFrames("plist/attack_effect3.plist", "plist/attack_effect3.png")

		local var_16_43 = {}

		for iter_16_45 = 3, 8 do
			var_16_43[iter_16_45] = cc.SpriteFrameCache:getInstance():getSpriteFrame("ddph_" .. iter_16_45 .. ".png")
		end

		cc.AnimationCache:getInstance():addAnimation(display.newAnimation(var_16_43, 0.1), "attack_effect_3")
		display.loadSpriteFrames("plist/attack_effect16.plist", "plist/attack_effect16.png")

		local var_16_44 = {}

		for iter_16_46 = 1, 6 do
			var_16_44[iter_16_46] = cc.SpriteFrameCache:getInstance():getSpriteFrame("baoz_attack_0" .. iter_16_46 .. ".png")
		end

		cc.AnimationCache:getInstance():addAnimation(display.newAnimation(var_16_44, 0.1), "attack_effect_16")
	end
end

function var_0_0.buffEffect(arg_17_0)
	display.loadSpriteFrames("plist/wenhao.plist", "plist/wenhao.png")

	local var_17_0 = {}

	for iter_17_0 = 1, 4 do
		var_17_0[iter_17_0] = cc.SpriteFrameCache:getInstance():getSpriteFrame("wenhao_0" .. iter_17_0 .. ".png")
	end

	cc.AnimationCache:getInstance():addAnimation(display.newAnimation(var_17_0, 0.1), "buff_wenhao")
	display.loadSpriteFrames("plist/buff_effect.plist", "plist/buff_effect.png")

	local var_17_1 = {}

	for iter_17_1 = 1, 7 do
		var_17_1[iter_17_1] = cc.SpriteFrameCache:getInstance():getSpriteFrame("xuanyun_0" .. iter_17_1 .. ".png")
	end

	cc.AnimationCache:getInstance():addAnimation(display.newAnimation(var_17_1, 0.1), "buff_effect_1")

	local var_17_2 = {}

	for iter_17_2 = 1, 4 do
		var_17_2[iter_17_2] = cc.SpriteFrameCache:getInstance():getSpriteFrame("bingdong_2" .. iter_17_2 - 1 .. ".png")
	end

	cc.AnimationCache:getInstance():addAnimation(display.newAnimation(var_17_2, 0.15), "buff_effect_2")

	local var_17_3 = {}

	for iter_17_3 = 1, 5 do
		var_17_3[iter_17_3] = cc.SpriteFrameCache:getInstance():getSpriteFrame("bingdong_1" .. iter_17_3 .. ".png")
	end

	cc.AnimationCache:getInstance():addAnimation(display.newAnimation(var_17_3, 0.15), "buff_effect_2_2")

	local var_17_4 = {}

	for iter_17_4 = 1, 5 do
		var_17_4[iter_17_4] = cc.SpriteFrameCache:getInstance():getSpriteFrame("ranshao_0" .. iter_17_4 .. ".png")
	end

	cc.AnimationCache:getInstance():addAnimation(display.newAnimation(var_17_4, 0.1), "buff_effect_3")

	local var_17_5 = {}

	for iter_17_5 = 1, 7 do
		var_17_5[iter_17_5] = cc.SpriteFrameCache:getInstance():getSpriteFrame("zhongdu_0" .. iter_17_5 - 1 .. ".png")
	end

	cc.AnimationCache:getInstance():addAnimation(display.newAnimation(var_17_5, 0.1), "buff_effect_4")

	local var_17_6 = {}

	for iter_17_6 = 1, 2 do
		var_17_6[iter_17_6] = cc.SpriteFrameCache:getInstance():getSpriteFrame("kulou_0" .. iter_17_6 .. ".png")
	end

	cc.AnimationCache:getInstance():addAnimation(display.newAnimation(var_17_6, 0.1), "buff_effect_8")

	local var_17_7 = {}

	for iter_17_7 = 1, 8 do
		var_17_7[iter_17_7] = cc.SpriteFrameCache:getInstance():getSpriteFrame("xiaoshi_000" .. iter_17_7 .. ".png")
	end

	cc.AnimationCache:getInstance():addAnimation(display.newAnimation(var_17_7, 0.1), "hero_disappear_effect")

	local var_17_8 = {}

	for iter_17_8 = 1, 7 do
		var_17_8[iter_17_8] = cc.SpriteFrameCache:getInstance():getSpriteFrame("fagaung_0000" .. iter_17_8 .. ".png")
	end

	cc.AnimationCache:getInstance():addAnimation(display.newAnimation(var_17_8, 0.1), "door_light_effect")

	local var_17_9 = {}

	for iter_17_9 = 1, 8 do
		var_17_9[iter_17_9] = cc.SpriteFrameCache:getInstance():getSpriteFrame("chuchang_0" .. iter_17_9 .. ".png")
	end

	cc.AnimationCache:getInstance():addAnimation(display.newAnimation(var_17_9, 0.05), "chuchang")
end

function var_0_0.effect1(arg_18_0)
	display.loadSpriteFrames("plist/effect1.plist", "plist/effect1.png")

	local var_18_0 = {}

	for iter_18_0 = 1, 3 do
		var_18_0[iter_18_0] = cc.SpriteFrameCache:getInstance():getSpriteFrame("daoguang_a" .. iter_18_0 .. ".png")
	end

	cc.AnimationCache:getInstance():addAnimation(display.newAnimation(var_18_0, 0.1), "skill2_effect")

	local var_18_1 = {}

	for iter_18_1 = 1, 8 do
		var_18_1[iter_18_1] = cc.SpriteFrameCache:getInstance():getSpriteFrame("levelup_0000" .. iter_18_1 .. ".png")
	end

	cc.AnimationCache:getInstance():addAnimation(display.newAnimation(var_18_1, 0.15), "levelup_effect")

	local var_18_2 = {}

	for iter_18_2 = 1, 4 do
		var_18_2[iter_18_2] = cc.SpriteFrameCache:getInstance():getSpriteFrame("bossguanghuan_0" .. iter_18_2 .. ".png")
	end

	cc.AnimationCache:getInstance():addAnimation(display.newAnimation(var_18_2, 0.1), "show_effect_1")

	local var_18_3 = {}

	for iter_18_3 = 1, 4 do
		var_18_3[iter_18_3] = cc.SpriteFrameCache:getInstance():getSpriteFrame("tanhao_0" .. iter_18_3 .. ".png")
	end

	cc.AnimationCache:getInstance():addAnimation(display.newAnimation(var_18_3, 0.1), "guard")

	local var_18_4 = {}

	for iter_18_4 = 1, 4 do
		var_18_4[iter_18_4] = cc.SpriteFrameCache:getInstance():getSpriteFrame("z_0" .. iter_18_4 .. ".png")
	end

	cc.AnimationCache:getInstance():addAnimation(display.newAnimation(var_18_4, 0.3), "lazy")
end

function var_0_0.effect2(arg_19_0)
	display.loadSpriteFrames("plist/effect2.plist", "plist/effect2.png")

	local var_19_0 = {}

	for iter_19_0 = 1, 5 do
		var_19_0[iter_19_0] = cc.SpriteFrameCache:getInstance():getSpriteFrame("blood_effect_2" .. iter_19_0 .. ".png")
	end

	cc.AnimationCache:getInstance():addAnimation(display.newAnimation(var_19_0, 0.05), "anim_blood_effect_2")

	local var_19_1 = {}

	for iter_19_1 = 1, 3 do
		var_19_1[iter_19_1] = cc.SpriteFrameCache:getInstance():getSpriteFrame("hit_01_" .. iter_19_1 .. ".png")
	end

	cc.AnimationCache:getInstance():addAnimation(display.newAnimation(var_19_1, 0.07), "hero_hit")

	local var_19_2 = {}

	for iter_19_2 = 1, 7 do
		var_19_2[iter_19_2] = cc.SpriteFrameCache:getInstance():getSpriteFrame("shandian_000" .. iter_19_2 - 1 .. ".png")
	end

	cc.AnimationCache:getInstance():addAnimation(display.newAnimation(var_19_2, 0.08), "flash_effect")
end

return var_0_0
