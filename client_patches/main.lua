cc.FileUtils:getInstance():setPopupNotify(false)
cc.FileUtils:getInstance():addSearchPath("src/")
cc.FileUtils:getInstance():addSearchPath("res/")
cc.FileUtils:getInstance():addSearchPath("res/cui/")
cc.FileUtils:getInstance():addSearchPath("res/map/")
cc.FileUtils:getInstance():addSearchPath("res/anim/enemy/")
require("config")
require("cocos.init")
require("channel")
require("app.config")

-- ============================================================
-- [PATCH] 关闭新手引导（v4，已实测通过）
-- SHIELDING_GUIDE = true   : WelcomeScene 直接进 LoginScene，跳过 level 50 新手引导关卡
-- IS_NEW_GUIDE_2  = false  : 关闭新版引导（打关卡过程中的引导弹窗）
-- 两者必须同时设置，实测可正常进入主界面
-- ============================================================
SHIELDING_GUIDE = true
IS_NEW_GUIDE_2 = false

-- ============================================================
-- [PATCH] 新增史莱姆怪物 + 出怪概率替换
-- 利用 Lua require 缓存，在读取器 require 之前往同一张表追加
-- id_99999，原有 1573 条敌人记录一条都不动。
-- 调试日志写 files/slime_debug.txt（print 会被系统日志冲掉）
-- ============================================================
do
	SLIME_SPAWN_CHANCE = 0.2    -- 20% 概率整关变成史莱姆关

	local function slimeLog(msg)
		pcall(function()
			local p = cc.FileUtils:getInstance():getWritablePath()
			local f = io.open(p .. "slime_debug.txt", "a")
			if f then
				f:write(tostring(msg) .. "\n")
				f:close()
			end
		end)
	end

	slimeLog("=== main.lua reached ===")

	local ok, err = pcall(function()
		local EPD = require("res.data.EnemyPropData")
		slimeLog("EnemyPropData type=" .. type(EPD))

		if type(EPD) == "table" and type(EPD.enemyProp) == "table" then
			local n = 0
			for _ in pairs(EPD.enemyProp) do n = n + 1 end
			slimeLog("enemyProp count before=" .. n)

			EPD.enemyProp["id_99999"] = {
				id = 99999, lv = 1, type = 1, mtype = 1, person = 1,
				hp = 5000, attack = 400, crit = 0.05, speed = 1.2,
				hard = 5, avoid = 0.02, scale = 1, float = 1,
				hz = 120, ldis = 500, img = "demon_019", naid = 1010,
				s1id = 0, s1hz = 0, s2id = 0, s2hz = 0,
				s3id = 0, s3hz = 0, s4id = 0, s4hz = 0,
				music = 0, name = "史莱姆",
				des = "来自异次元的果冻生物，柔软却异常坚韧。"
			}
			slimeLog("injected=" .. tostring(EPD.enemyProp["id_99999"] ~= nil))
		else
			slimeLog("ERROR: EPD structure unexpected, EPD=" .. tostring(EPD))
		end

		-- 主注入点：MainMap:getEnemyData() 返回本波敌人列表
		-- MainLayer.createEnemy 遍历它, 用 enemy.id 同时决定外观(img)和属性(EModel)
		-- 复用 demon_019 的 csb 骨架（已验证可加载），只换纹理。
		-- 按"整波"决定，避免同一屏里原怪和史莱姆抢同一份纹理。
		local MainMapCls = require("app.views.layers.MainMap")
		local ADM = ccs.ArmatureDataManager:getInstance()


		local origGetEnemyData = MainMapCls.getEnemyData
		if origGetEnemyData then
			MainMapCls.getEnemyData = function(self)
				local data = origGetEnemyData(self)

				-- 由 LoadingScene 在关卡加载时掷好的骰子决定（整关统一）
				if type(data) == "table" and #data > 0 and _G.SLIME_LEVEL then
					for i = 1, #data do
						if data[i] and data[i].id then
							data[i].id = 99999
						end
					end

					slimeLog("wave n=" .. #data .. " -> ALL SLIME (hp5000/atk400)")
				end

				return data
			end
			slimeLog("getEnemyData hook OK (texture-swap mode)")
		else
			slimeLog("ERROR: getEnemyData not found")
		end
	end)

	if ok then
		slimeLog("PATCH OK")
	else
		slimeLog("PATCH FAILED: " .. tostring(err))
	end
end

local var_0_0 = require("app.views.dialog.Toast")
local var_0_1 = false
local var_0_2 = {
	"tSNsfmbSNMXmuG7gIENg9iv+u3I=",
	"KHCDmgt/5fRAHq0yutteSRaAkf0",
	"ARgxM8ESmcGQED0pYv36XsMbV8I=",
	"EQrzxnjAFAjsgi3RKUztzMBitm0=",
	"bWeVJOGPVxddIjxq8hRueh/mwt4="
}

function showInfo(arg_1_0)
	if targetPlatform == cc.PLATFORM_OS_WINDOWS then
		print(arg_1_0)
	elseif targetPlatform == cc.PLATFORM_OS_ANDROID then
		local var_1_0 = "showInfo"
		local var_1_1 = {
			arg_1_0
		}
		local var_1_2 = "(Ljava/lang/String;)V"

		LuaJavaBridge.callStaticMethod("org.cocos2dx.lua.AppActivity", var_1_0, var_1_1, var_1_2)
	end
end

function checkSign(arg_2_0)
	showInfo(" tagggg sign = " .. arg_2_0)
	release_print("tagggg sign = xxrelease_print = " .. arg_2_0)

	for iter_2_0, iter_2_1 in ipairs(var_0_2) do
		if iter_2_1 == arg_2_0 then
			var_0_1 = true

			return
		end
	end

	var_0_1 = false
end

local var_0_3 = true

local function var_0_4()
	showInfo("tagggg = 111")

	if var_0_3 then
		if cc.Application:getInstance():getTargetPlatform() == cc.PLATFORM_OS_WINDOWS or cc.Application:getInstance():getTargetPlatform() == cc.PLATFORM_OS_IPHONE or cc.Application:getInstance():getTargetPlatform() == cc.PLATFORM_OS_IPAD then
			var_0_1 = true
		elseif cc.Application:getInstance():getTargetPlatform() == cc.PLATFORM_OS_ANDROID then
			showInfo("tagggg = main2")
			-- [PATCH] 原为 LuaJavaBridge.callStaticMethod(...handleCheckSignKeyId...)
			-- 跳过原生签名校验，直接标记为已通过
			var_0_1 = true
		end

		-- [PATCH] 无条件先建立空场景，保证 Director 有 runningScene
		-- （原版靠校验失败路径创建，改造后需显式创建，否则 WelcomeScene 无法 replaceScene）
		if true then
			local var_3_4 = display.newScene()

			if display.getRunningScene() == nil then
				cc.Director:getInstance():runWithScene(var_3_4)
			else
				cc.Director:getInstance():replaceScene(var_3_4)
			end
		end

		local var_3_5
		local var_3_6 = 0

		var_3_5 = cc.Director:getInstance():getScheduler():scheduleScriptFunc(function()
			if var_0_1 then
				showInfo("tagggg = main3")
				cc.Director:getInstance():getScheduler():unscheduleScriptEntry(var_3_5)
				require("app.MyApp"):create():run()
			else
				if var_3_6 == 0 then
					var_0_0.show("检测到数据异常", 1)
				end

				var_3_6 = var_3_6 + 1

				if var_3_6 == 60 then
					var_3_6 = 0
				end
			end
		end, 0.016666666666666666, false)
	else
		require("app.MyApp"):create():run()
	end
end

local var_0_5, var_0_6 = xpcall(var_0_4, __G__TRACKBACK__)

if not var_0_5 then
	print(var_0_6)
end
