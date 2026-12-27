local var_0_0 = require("app.views.dialog.Toast")
local var_0_1 = require("app.db.ShopDateReader")

Global = {}

local var_0_2 = cc.Application:getInstance():getTargetPlatform()
local var_0_3 = {
	["15"] = "1182",
	["30"] = "1179",
	["31"] = "1180",
	["2"] = "1161",
	["3"] = "1168",
	["16"] = "1181",
	["6"] = "1170",
	["9"] = "1173",
	["1"] = "1160",
	["8"] = "1172",
	["14"] = "1178",
	["13"] = "1151",
	["7"] = "1171",
	["12"] = "1164",
	["11"] = "1162",
	["5"] = "1304",
	["10"] = "1174",
	["4"] = "1183"
}
local var_0_4 = {
	["14"] = "1014",
	["13"] = "1013",
	["10"] = "1010",
	["2"] = "1002",
	["7"] = "1007",
	["3"] = "1003",
	["12"] = "1012",
	["11"] = "1011",
	["15"] = "1016",
	["16"] = "1015",
	["6"] = "1006",
	["9"] = "1009",
	["5"] = "1005",
	["1"] = "1001",
	["8"] = "1008",
	["4"] = "1004"
}
local var_0_5 = {
	["14"] = "1294",
	["13"] = "1293",
	["10"] = "1290",
	["2"] = "1282",
	["7"] = "1287",
	["3"] = "1283",
	["12"] = "1292",
	["11"] = "1291",
	["15"] = "1296",
	["16"] = "1295",
	["6"] = "1286",
	["9"] = "1289",
	["5"] = "1285",
	["1"] = "1281",
	["8"] = "1288",
	["4"] = "1284"
}
local var_0_6 = false

function Global.payFinished(arg_1_0)
	local var_1_0 = arg_1_0

	if var_1_0 > 14 then
		return
	end

	local var_1_1

	if var_1_0 >= 1 and var_1_0 <= 7 then
		var_1_1 = 3000 + var_1_0
	elseif var_1_0 >= 8 and var_1_0 <= 14 then
		var_1_1 = 4000 + (var_1_0 - 7)
	end

	local var_1_2 = cc.UserDefault:getInstance()
	local var_1_3 = var_1_2:getBoolForKey("IS_FIRST_BUY_" .. var_1_1, true)

	if PLATFORM == PLATFORM_IOS and IS_IOS_DIAMOND and var_1_3 then
		local var_1_4 = var_0_1:getData(var_1_1)

		var_1_2:setBoolForKey("IS_FIRST_BUY_" .. var_1_1, false)

		local var_1_5 = var_1_4.receive_good[2] + var_1_4.receive_good[3]

		if var_1_0 >= 1 and var_1_0 <= 7 then
			UserModelEx:addDiamonds(var_1_5)
			var_0_0.show("首冲双倍，奖励钻石:" .. var_1_5, 2)
		elseif var_1_0 >= 8 and var_1_0 <= 14 then
			UserModelEx:addCoins(var_1_5)
			var_0_0.show("首冲双倍，奖励金币:" .. var_1_5, 2)
		end

		UserModelEx:flushData()
	end

	local var_1_6 = cc.EventCustom:new("BUY_COIN_DIAMOND_FINISHED")

	var_1_6._userdata = arg_1_0

	cc.Director:getInstance():getEventDispatcher():dispatchEvent(var_1_6)
end

function Global.pay(arg_2_0, arg_2_1)
	if var_0_6 then
		var_0_0.show("正在支付中,请稍等。", 1.5)

		return
	end

	if IS_YD_MM and arg_2_0 == 17 then
		arg_2_0 = 7
	end

	var_0_6 = true

	local function var_2_0(arg_3_0)
		var_0_6 = false

		if arg_3_0 == "1" then
			local var_3_0 = cc.EventCustom:new("CZCG")

			var_3_0.id = tonumber(arg_2_0)

			cc.Director:getInstance():getEventDispatcher():dispatchEvent(var_3_0)
			Global.payFinished(tonumber(arg_2_0))
			arg_2_1(arg_2_0, true)
		else
			arg_2_1(arg_2_0, false)
		end
	end

	-- ============================================================
	-- [PATCH] 内购破解：跳过爱游戏支付 SDK，直接模拟支付成功
	-- 原因：支付服务器已下线，EgamePay.pay 恒返回 payFailed
	--       「游戏已下线，不可正常计费。」
	-- 做法：直接调用成功回调 var_2_0("1")，不触达任何 SDK / 计费接口
	-- 注意：return 必须包在 do...end 里，否则后续语句不合法
	-- 影响：所有 Global.pay(id, cb) 调用方都会收到 cb(id, true)
	-- ============================================================
	do
		var_2_0("1")
		return
	end

	if var_0_2 == cc.PLATFORM_OS_ANDROID then
		local var_2_1 = require("cocos.cocos2d.luaj")
		local var_2_2 = "org/cocos2dx/lua/AppActivity"
		local var_2_3 = "pay"
		local var_2_4 = {
			arg_2_0,
			var_2_0
		}
		local var_2_5 = "(II)V"

		var_2_1.callStaticMethod(var_2_2, var_2_3, var_2_4, var_2_5)
	elseif var_0_2 == cc.PLATFORM_OS_IPHONE or var_0_2 == cc.PLATFORM_OS_IPAD then
		arg_2_0 = tostring(arg_2_0)

		local var_2_6

		if IS_IOS_DIAMOND then
			if IS_SHOW_AD then
				var_2_6 = var_0_4[arg_2_0]
			else
				var_2_6 = var_0_5[arg_2_0]
			end
		else
			var_2_6 = var_0_3[arg_2_0]
		end

		local var_2_7 = cc.Director:getInstance():getRunningScene()
		local var_2_8 = cc.LayerColor:create(cc.c4b(0, 0, 0, 200))

		var_2_7:addChild(var_2_8, 9999999)

		local var_2_9 = {
			payId = var_2_6
		}
		local var_2_10 = require("luaoc")
		local var_2_11 = "AppController"

		local function var_2_12(arg_4_0)
			var_2_8:removeFromParent()

			if arg_4_0 == "1" then
				var_2_0("1")
			else
				var_2_0("2")
			end
		end

		var_2_10.callStaticMethod(var_2_11, "registerScriptHandler", {
			scriptHandler = var_2_12
		})

		local var_2_13, var_2_14 = var_2_10.callStaticMethod(var_2_11, "pay", var_2_9)
		local var_2_15 = cc.EventListenerTouchOneByOne:create()
		local var_2_16 = var_2_8:getEventDispatcher()

		var_2_15:registerScriptHandler(function(arg_5_0, arg_5_1)
			return true
		end, cc.Handler.EVENT_TOUCH_BEGAN)
		var_2_15:setSwallowTouches(true)
		var_2_16:addEventListenerWithSceneGraphPriority(var_2_15, var_2_8)
	else
		var_2_0("1")
	end
end

function Global.umengLevelEvent(arg_6_0, arg_6_1)
	if var_0_2 == cc.PLATFORM_OS_ANDROID then
		local var_6_0 = require("cocos.cocos2d.luaj")
		local var_6_1 = "org/cocos2dx/lua/AppActivity"
		local var_6_2 = "umengLevelEvent"
		local var_6_3 = {
			arg_6_0,
			arg_6_1
		}
		local var_6_4 = "(Ljava/lang/String;I)V"

		var_6_0.callStaticMethod(var_6_1, var_6_2, var_6_3, var_6_4)
	elseif var_0_2 == cc.PLATFORM_OS_IPHONE or var_0_2 == cc.PLATFORM_OS_IPAD then
		local var_6_5 = {
			levelState = arg_6_0,
			level = arg_6_1
		}
		local var_6_6 = require("luaoc")
		local var_6_7 = "UMSDKHelper"

		var_6_6.callStaticMethod(var_6_7, "umengLevelEvent", var_6_5)
	end
end

function Global.umengEvent(arg_7_0)
	if var_0_2 == cc.PLATFORM_OS_ANDROID then
		local var_7_0 = require("cocos.cocos2d.luaj")
		local var_7_1 = "org/cocos2dx/lua/AppActivity"
		local var_7_2 = "umengEvent"
		local var_7_3 = {
			arg_7_0
		}
		local var_7_4 = "(Ljava/lang/String;)V"

		var_7_0.callStaticMethod(var_7_1, var_7_2, var_7_3, var_7_4)
	elseif var_0_2 == cc.PLATFORM_OS_IPHONE or var_0_2 == cc.PLATFORM_OS_IPAD then
		local var_7_5 = {
			leventId = arg_7_0
		}
		local var_7_6 = require("luaoc")
		local var_7_7 = "UMSDKHelper"

		var_7_6.callStaticMethod(var_7_7, "umengEvent", var_7_5)
	end
end

function Global.exit()
	if var_0_2 == cc.PLATFORM_OS_ANDROID then
		local var_8_0 = require("cocos.cocos2d.luaj")
		local var_8_1 = "org/cocos2dx/lua/AppActivity"
		local var_8_2 = "exit"
		local var_8_3 = {}
		local var_8_4 = "()V"

		var_8_0.callStaticMethod(var_8_1, var_8_2, var_8_3, var_8_4)
	else
		toEnd()
	end
end

function toEnd()
	local var_9_0

	var_9_0 = cc.Director:getInstance():getScheduler():scheduleScriptFunc(function()
		if var_9_0 ~= nil then
			cc.Director:getInstance():getScheduler():unscheduleScriptEntry(var_9_0)

			var_9_0 = nil

			cc.Director:getInstance():endToLua()
		end
	end, 0.05, false)
end

function Global.motor()
	if var_0_2 == cc.PLATFORM_OS_ANDROID then
		local var_11_0 = require("cocos.cocos2d.luaj")
		local var_11_1 = "org/cocos2dx/lua/AppActivity"
		local var_11_2 = "motor"
		local var_11_3 = {}
		local var_11_4 = "()V"

		var_11_0.callStaticMethod(var_11_1, var_11_2, var_11_3, var_11_4)
	end
end

function Global.isHaveDongMan()
	if var_0_2 == cc.PLATFORM_OS_ANDROID then
		local var_12_0 = require("cocos.cocos2d.luaj")
		local var_12_1 = "org/cocos2dx/lua/AppActivity"
		local var_12_2 = "isHaveDongMan"
		local var_12_3 = {}
		local var_12_4 = "()Z"
		local var_12_5, var_12_6 = var_12_0.callStaticMethod(var_12_1, var_12_2, var_12_3, var_12_4)

		IS_DONGMAN = var_12_6
	else
		IS_DONGMAN = false
	end
end

function Global.more()
	if var_0_2 == cc.PLATFORM_OS_ANDROID then
		local var_13_0 = require("cocos.cocos2d.luaj")
		local var_13_1 = "org/cocos2dx/lua/AppActivity"
		local var_13_2 = "more"
		local var_13_3 = {}
		local var_13_4 = "()V"

		var_13_0.callStaticMethod(var_13_1, var_13_2, var_13_3, var_13_4)
	elseif var_0_2 == cc.PLATFORM_OS_IPHONE or var_0_2 == cc.PLATFORM_OS_IPAD then
		local var_13_5 = require("luaoc")
		local var_13_6 = "IOSHelper"
		local var_13_7 = {}

		var_13_5.callStaticMethod(var_13_6, "more", var_13_7)
	end
end

function Global.baiDuPause()
	if var_0_2 == cc.PLATFORM_OS_ANDROID and IS_BAIDU then
		local var_14_0 = require("cocos.cocos2d.luaj")
		local var_14_1 = "org/cocos2dx/lua/AppActivity"
		local var_14_2 = "bdgamePause"
		local var_14_3 = {}
		local var_14_4 = "()V"

		var_14_0.callStaticMethod(var_14_1, var_14_2, var_14_3, var_14_4)
	end
end

function Global.isValidStr(arg_15_0)
	if var_0_2 == cc.PLATFORM_OS_ANDROID then
		local var_15_0 = require("cocos.cocos2d.luaj")
		local var_15_1 = "org/cocos2dx/lua/AppActivity"
		local var_15_2 = "isValidStr"
		local var_15_3 = {
			arg_15_0
		}
		local var_15_4 = "(Ljava/lang/String;)Z"
		local var_15_5, var_15_6 = var_15_0.callStaticMethod(var_15_1, var_15_2, var_15_3, var_15_4)

		return var_15_6
	else
		return true
	end
end

function Global.login360()
	if var_0_2 == cc.PLATFORM_OS_ANDROID then
		local var_16_0 = require("cocos.cocos2d.luaj")
		local var_16_1 = "org/cocos2dx/lua/AppActivity"
		local var_16_2 = "login360"
		local var_16_3 = {}
		local var_16_4 = "()V"

		var_16_0.callStaticMethod(var_16_1, var_16_2, var_16_3, var_16_4)
	end
end

function Global.loginLK()
	if var_0_2 == cc.PLATFORM_OS_ANDROID then
		local var_17_0 = require("cocos.cocos2d.luaj")
		local var_17_1 = "org/cocos2dx/lua/AppActivity"
		local var_17_2 = "loginLK"
		local var_17_3 = {}
		local var_17_4 = "()V"

		var_17_0.callStaticMethod(var_17_1, var_17_2, var_17_3, var_17_4)
	end
end

function Global.logoutLK()
	if var_0_2 == cc.PLATFORM_OS_ANDROID then
		local var_18_0 = require("cocos.cocos2d.luaj")
		local var_18_1 = "org/cocos2dx/lua/AppActivity"
		local var_18_2 = "logoutLK"
		local var_18_3 = {}
		local var_18_4 = "()V"

		var_18_0.callStaticMethod(var_18_1, var_18_2, var_18_3, var_18_4)
	end
end

function toPause()
	if var_0_2 == cc.PLATFORM_OS_ANDROID then
		cc.Director:getInstance():pause()
	end
end

function toResume()
	if var_0_2 == cc.PLATFORM_OS_ANDROID then
		cc.Director:getInstance():resume()

		if not cc.UserDefault:getInstance():getBoolForKey("IsSound", false) then
			AudioUtil.muteEffect()
		end

		if not cc.UserDefault:getInstance():getBoolForKey("IsBgm", false) then
			AudioUtil.muteBGMusic()
		end
	end
end

function Global.shareToWX(arg_21_0)
	local var_21_0 = cc.FileUtils:getInstance():fullPathForFilename("cui/image/acxr_wq_body111.png")

	if var_0_2 == cc.PLATFORM_OS_ANDROID then
		local var_21_1 = require("cocos.cocos2d.luaj")
		local var_21_2 = "org/cocos2dx/lua/AppActivity"
		local var_21_3 = "shareToWX"
		local var_21_4 = {
			arg_21_0,
			var_21_0
		}
		local var_21_5 = "(Ljava/lang/String;Ljava/lang/String;)V"

		var_21_1.callStaticMethod(var_21_2, var_21_3, var_21_4, var_21_5)
	end
end

function Global.shareToWXTimeline(arg_22_0)
	local var_22_0 = cc.FileUtils:getInstance():fullPathForFilename("cui/image/acxr_wq_body111.png")

	if var_0_2 == cc.PLATFORM_OS_ANDROID then
		local var_22_1 = require("cocos.cocos2d.luaj")
		local var_22_2 = "org/cocos2dx/lua/AppActivity"
		local var_22_3 = "shareToWXTimeline"
		local var_22_4 = {
			arg_22_0,
			var_22_0
		}
		local var_22_5 = "(Ljava/lang/String;Ljava/lang/String;)V"

		var_22_1.callStaticMethod(var_22_2, var_22_3, var_22_4, var_22_5)
	end
end

function Global.shareImage(arg_23_0, arg_23_1, arg_23_2)
	local function var_23_0()
		arg_23_2()
	end

	if var_0_2 == cc.PLATFORM_OS_ANDROID then
		local var_23_1 = require("cocos.cocos2d.luaj")
		local var_23_2 = "org/cocos2dx/lua/AppActivity"
		local var_23_3 = "shareImage"
		local var_23_4 = {
			arg_23_0,
			arg_23_1,
			var_23_0
		}
		local var_23_5 = "(III)V"

		var_23_1.callStaticMethod(var_23_2, var_23_3, var_23_4, var_23_5)
	else
		var_23_0()
	end
end

function WXCallback(arg_25_0)
	if arg_25_0 == "true" then
		NetEx.getGameDate(function(arg_26_0, arg_26_1)
			if arg_26_0 == "true" and UserModelEx:isShared(arg_26_1) == false then
				UserModelEx:saveShared(arg_26_1)
				UserModelEx:addCoins(10000)
				UserModelEx:flushData()
				var_0_0.show("分享成功，奖励金币10000", 2)
			end
		end)
	else
		var_0_0.show("微信分享失败", 2)
	end
end

function Global.getVersion()
	if var_0_2 == cc.PLATFORM_OS_ANDROID then
		local var_27_0 = require("cocos.cocos2d.luaj")
		local var_27_1 = "org/cocos2dx/lua/AppActivity"
		local var_27_2 = "getVersion"
		local var_27_3 = {}
		local var_27_4 = "()Ljava/lang/String;"
		local var_27_5, var_27_6 = var_27_0.callStaticMethod(var_27_1, var_27_2, var_27_3, var_27_4)

		return var_27_6
	elseif var_0_2 == cc.PLATFORM_OS_IPHONE or var_0_2 == cc.PLATFORM_OS_IPAD then
		local var_27_7 = require("luaoc")
		local var_27_8 = "IOSHelper"
		local var_27_9 = {}
		local var_27_10, var_27_11 = var_27_7.callStaticMethod(var_27_8, "getVersion", var_27_9)

		if var_27_10 then
			var_27_11 = string.format("%.1f", var_27_11)
		else
			var_27_11 = "1.2"
		end

		print("IOS VerSion = " .. var_27_11)

		return var_27_11
	else
		return "1.9.3"
	end
end

function Global.getChannel()
	if var_0_2 == cc.PLATFORM_OS_ANDROID then
		local var_28_0 = require("cocos.cocos2d.luaj")
		local var_28_1 = "org/cocos2dx/lua/AppActivity"
		local var_28_2 = "getChannel"
		local var_28_3 = {}
		local var_28_4 = "()Ljava/lang/String;"
		local var_28_5, var_28_6 = var_28_0.callStaticMethod(var_28_1, var_28_2, var_28_3, var_28_4)

		return var_28_6
	else
		return "渠道测试"
	end
end

function Global.getLoadVersion()
	return (tonumber(string.sub(string.gsub(Global.getVersion(), "%.", "0"), 1, 5)))
end

function Global.submitIdfa()
	if var_0_2 == cc.PLATFORM_OS_IPHONE or var_0_2 == cc.PLATFORM_OS_IPAD then
		local var_30_0 = require("luaoc")
		local var_30_1 = "IOSHelper"
		local var_30_2 = {}

		var_30_0.callStaticMethod(var_30_1, "submitIdfa", var_30_2)
	end
end

function Global.ip()
	if var_0_2 == cc.PLATFORM_OS_IPHONE or var_0_2 == cc.PLATFORM_OS_IPAD then
		local var_31_0 = require("luaoc")
		local var_31_1 = "AppController"
		local var_31_2 = {}
		local var_31_3, var_31_4 = var_31_0.callStaticMethod(var_31_1, "ip", var_31_2)

		return var_31_4
	else
		return ""
	end
end

function Global.hasPopAd(arg_32_0, arg_32_1)
	local function var_32_0(arg_33_0)
		if arg_32_1 then
			if arg_33_0 == "1" then
				arg_32_1(true)
			else
				arg_32_1(false)
			end
		end
	end

	if var_0_2 == cc.PLATFORM_OS_IPHONE or var_0_2 == cc.PLATFORM_OS_IPAD then
		local var_32_1 = require("luaoc")
		local var_32_2 = "IOSHelper"
		local var_32_3 = {
			id = arg_32_0,
			scriptHandler = var_32_0
		}

		var_32_1.callStaticMethod(var_32_2, "hasPopAd", var_32_3)
	else
		var_32_0("1")
	end
end

function Global.showPopAd(arg_34_0, arg_34_1)
	local function var_34_0(arg_35_0)
		if arg_34_1 then
			arg_34_1(tonumber(arg_35_0))
		end
	end

	if var_0_2 == cc.PLATFORM_OS_IPHONE or var_0_2 == cc.PLATFORM_OS_IPAD then
		local var_34_1 = require("luaoc")
		local var_34_2 = "IOSHelper"
		local var_34_3 = {
			id = arg_34_0,
			scriptHandler = var_34_0
		}

		var_34_1.callStaticMethod(var_34_2, "showPopAd", var_34_3)
	else
		var_34_0("0")
	end
end

function Global.hasVedioAd(arg_36_0)
	local function var_36_0(arg_37_0)
		if arg_36_0 then
			if arg_37_0 == "1" then
				arg_36_0(true)
			else
				arg_36_0(false)
			end
		end
	end

	if var_0_2 == cc.PLATFORM_OS_IPHONE or var_0_2 == cc.PLATFORM_OS_IPAD then
		local var_36_1 = require("luaoc")
		local var_36_2 = "IOSHelper"
		local var_36_3 = {
			scriptHandler = var_36_0
		}

		var_36_1.callStaticMethod(var_36_2, "hasVedioAd", var_36_3)
	else
		var_36_0("0")
	end
end

function Global.showVedioAd(arg_38_0)
	local function var_38_0(arg_39_0)
		if arg_38_0 then
			arg_38_0(tonumber(arg_39_0))
		end
	end

	if var_0_2 == cc.PLATFORM_OS_IPHONE or var_0_2 == cc.PLATFORM_OS_IPAD then
		local var_38_1 = require("luaoc")
		local var_38_2 = "IOSHelper"
		local var_38_3 = {
			scriptHandler = var_38_0
		}

		var_38_1.callStaticMethod(var_38_2, "showVedioAd", var_38_3)
	else
		var_38_0("0")
	end
end

function Global.showWall()
	if var_0_2 == cc.PLATFORM_OS_IPHONE or var_0_2 == cc.PLATFORM_OS_IPAD then
		local var_40_0 = require("luaoc")
		local var_40_1 = "IOSHelper"
		local var_40_2 = {}

		var_40_0.callStaticMethod(var_40_1, "showWall", var_40_2)
	end
end

function Global.queryScore(arg_41_0)
	local function var_41_0(arg_42_0, arg_42_1)
		if arg_41_0 then
			for iter_42_0, iter_42_1 in pairs(arg_42_0) do
				arg_41_0(tonumber(iter_42_0), tonumber(iter_42_1))

				break
			end
		end
	end

	if var_0_2 == cc.PLATFORM_OS_IPHONE or var_0_2 == cc.PLATFORM_OS_IPAD then
		local var_41_1 = require("luaoc")
		local var_41_2 = "IOSHelper"
		local var_41_3 = {
			scriptHandler = var_41_0
		}

		var_41_1.callStaticMethod(var_41_2, "queryScore", var_41_3)
	else
		var_41_0({
			["0"] = "50"
		})
	end
end

function Global.reduceScore(arg_43_0, arg_43_1)
	local function var_43_0(arg_44_0)
		if arg_43_1 then
			arg_43_1(tonumber(arg_44_0))
		end
	end

	if var_0_2 == cc.PLATFORM_OS_IPHONE or var_0_2 == cc.PLATFORM_OS_IPAD then
		local var_43_1 = require("luaoc")
		local var_43_2 = "IOSHelper"
		local var_43_3 = {
			score = arg_43_0,
			scriptHandler = var_43_0
		}

		var_43_1.callStaticMethod(var_43_2, "reduceScore", var_43_3)
	else
		var_43_0("1")
	end
end

function Global.Split(arg_45_0, arg_45_1)
	local var_45_0 = 1
	local var_45_1 = 1
	local var_45_2 = {}

	while true do
		local var_45_3 = string.find(arg_45_0, arg_45_1, var_45_0)

		if not var_45_3 then
			var_45_2[var_45_1] = string.sub(arg_45_0, var_45_0, string.len(arg_45_0))

			break
		end

		var_45_2[var_45_1] = string.sub(arg_45_0, var_45_0, var_45_3 - 1)
		var_45_0 = var_45_3 + string.len(arg_45_1)
		var_45_1 = var_45_1 + 1
	end

	return var_45_2
end

function Global.getDeviceInfo()
	if var_0_2 == cc.PLATFORM_OS_ANDROID then
		local var_46_0 = require("cocos.cocos2d.luaj")
		local var_46_1 = "org/cocos2dx/lua/AppActivity"
		local var_46_2 = "getDeviceInfo"
		local var_46_3 = {}
		local var_46_4 = "()Ljava/lang/String;"
		local var_46_5, var_46_6 = var_46_0.callStaticMethod(var_46_1, var_46_2, var_46_3, var_46_4)

		return (Global.Split(var_46_6, ","))
	else
		return {
			"imei码",
			"imsi码",
			0,
			0
		}
	end
end

function Global.reStarApp()
	if var_0_2 == cc.PLATFORM_OS_ANDROID then
		local var_47_0 = require("cocos.cocos2d.luaj")
		local var_47_1 = "org/cocos2dx/lua/AppActivity"
		local var_47_2 = "reStarApp"
		local var_47_3 = {}
		local var_47_4 = "()V"

		var_47_0.callStaticMethod(var_47_1, var_47_2, var_47_3, var_47_4)
	end
end

function Global.getXmlData()
	if var_0_2 == cc.PLATFORM_OS_ANDROID then
		local var_48_0 = require("cocos.cocos2d.luaj")
		local var_48_1 = "org/cocos2dx/lua/AppActivity"
		local var_48_2 = "getPreferences"
		local var_48_3 = {}
		local var_48_4 = "()Ljava/lang/String;"
		local var_48_5, var_48_6 = var_48_0.callStaticMethod(var_48_1, var_48_2, var_48_3, var_48_4)
		local var_48_7 = Global.Split(var_48_6, "|")
		local var_48_8 = {}

		for iter_48_0, iter_48_1 in ipairs(var_48_7) do
			if iter_48_1 ~= "" then
				local var_48_9 = Global.Split(iter_48_1, ",")
				local var_48_10 = {
					name = var_48_9[1],
					value = var_48_9[2]
				}

				table.insert(var_48_8, var_48_10)
			end
		end

		return var_48_8
	else
		local var_48_11 = "Test1,true|Test2,true|Test3,1|"
		local var_48_12 = Global.Split(var_48_11, "|")
		local var_48_13 = {}

		for iter_48_2, iter_48_3 in ipairs(var_48_12) do
			if iter_48_3 ~= "" then
				local var_48_14 = Global.Split(iter_48_3, ",")
				local var_48_15 = {
					name = var_48_14[1],
					value = var_48_14[2]
				}

				table.insert(var_48_13, var_48_15)
			end
		end

		return var_48_13
	end
end

function Global.clearXmlData()
	if var_0_2 == cc.PLATFORM_OS_ANDROID then
		local var_49_0 = require("cocos.cocos2d.luaj")
		local var_49_1 = "org/cocos2dx/lua/AppActivity"
		local var_49_2 = "clearSharedPreferences"
		local var_49_3 = {}
		local var_49_4 = "()V"

		var_49_0.callStaticMethod(var_49_1, var_49_2, var_49_3, var_49_4)
	end
end

function Global.giveMeFive()
	if var_0_2 == cc.PLATFORM_OS_IPHONE or var_0_2 == cc.PLATFORM_OS_IPAD then
		local var_50_0 = require("luaoc")
		local var_50_1 = "IOSHelper"
		local var_50_2 = {}

		var_50_0.callStaticMethod(var_50_1, "goToAppStore", var_50_2)
	end
end

function Global.qqGroup()
	if var_0_2 == cc.PLATFORM_OS_IPHONE or var_0_2 == cc.PLATFORM_OS_IPAD then
		local var_51_0 = require("luaoc")
		local var_51_1 = "IOSHelper"
		local var_51_2 = {}

		var_51_0.callStaticMethod(var_51_1, "addQQGroup", var_51_2)
	end
end

function Global.judgeChannel()
	local var_52_0 = Global.getChannel()

	if var_52_0 == "小米" then
		IS_XIAOMI = true
	elseif var_52_0 == "小米基地" then
		IS_XIAOMI = true
		IS_SHOW_TITLE = true
	elseif var_52_0 == "沃商店" then
		IS_WOOD = true
		IS_SHOW_TITLE = true
	elseif var_52_0 == "爱游戏" then
		IS_EGAME = true
		IS_SHOW_TITLE = true
	elseif var_52_0 == "360" then
		IS_360 = true
	elseif var_52_0 == "武汉手盟" or var_52_0 == "武汉手盟910app" then
		IS_SHOUMENG = true
	elseif var_52_0 == "箩筐平台" then
		IS_LK = true
	elseif var_52_0 == "移动MM" or var_52_0 == "手盟MM" then
		-- block empty
	elseif var_52_0 == "移动MM" then
		IS_SHOW_TITLE = true
	elseif var_52_0 == "基地平台" then
		IS_SHOW_TITLE = true
	end
end

function Global.queryPushReward()
	if var_0_2 == cc.PLATFORM_OS_IPHONE or var_0_2 == cc.PLATFORM_OS_IPAD then
		local var_53_0 = require("luaoc")
		local var_53_1 = "PushService"
		local var_53_2 = {}
		local var_53_3, var_53_4 = var_53_0.callStaticMethod(var_53_1, "checkExistRemotePush", var_53_2)

		if var_53_3 and var_53_4 == 1 then
			HAS_PUSH_REWARD = true
		else
			HAS_PUSH_REWARD = false
		end
	else
		HAS_PUSH_REWARD = false
	end
end

function nativePushReward()
	HAS_PUSH_REWARD = true

	local var_54_0 = cc.EventCustom:new("PUSH_REWARD")

	cc.Director:getInstance():getEventDispatcher():dispatchEvent(var_54_0)
end

function Global.GiveItem(arg_55_0)
	local var_55_0 = arg_55_0

	if var_55_0 > 14 then
		return
	end

	local var_55_1

	if var_55_0 >= 1 and var_55_0 <= 7 then
		var_55_1 = 3000 + var_55_0
	elseif var_55_0 >= 8 and var_55_0 <= 14 then
		var_55_1 = 4000 + (var_55_0 - 7)
	end

	local var_55_2 = cc.UserDefault:getInstance()
	local var_55_3 = var_55_2:getBoolForKey("IS_FIRST_BUY_" .. var_55_1, true)

	if PLATFORM == PLATFORM_IOS and IS_IOS_DIAMOND then
		var_55_2:setBoolForKey("IS_FIRST_BUY_" .. var_55_1, false)

		local var_55_4 = var_0_1:getData(var_55_1)
		local var_55_5 = var_55_4.receive_good[2] + var_55_4.receive_good[3]

		if var_55_3 then
			var_55_5 = var_55_5 * 2
		end

		if var_55_0 >= 1 and var_55_0 <= 7 then
			UserModelEx:addDiamonds(var_55_5)
			var_0_0.show("成功补送钻石" .. var_55_5, 2)
		elseif var_55_0 >= 8 and var_55_0 <= 14 then
			UserModelEx:addCoins(var_55_5)
			var_0_0.show("成功补送金币:" .. var_55_5, 2)
		end

		UserModelEx:flushData()
	end

	local var_55_6 = cc.EventCustom:new("BUY_COIN_DIAMOND_FINISHED")

	var_55_6._userdata = arg_55_0

	cc.Director:getInstance():getEventDispatcher():dispatchEvent(var_55_6)
end

function AutoGiveItem()
	local var_56_0 = Global.getPayId()

	if var_56_0 ~= 0 then
		for iter_56_0, iter_56_1 in pairs(var_0_5) do
			if iter_56_1 == tostring(var_56_0) then
				var_0_0.show("漏单补送")

				local var_56_1 = tonumber(iter_56_0)

				if var_56_1 > 14 then
					if var_56_1 == 15 then
						UserModelEx:buySuitAndEquipByPoower()
					elseif var_56_1 == 16 then
						UserModelEx:addCoins(580000)
						UserModelEx:addPotionsNum(58)
						UserModelEx:flushData()
					end
				else
					Global.GiveItem(var_56_1)
				end

				local var_56_2 = cc.EventCustom:new("CZCG")

				var_56_2.id = var_56_1

				cc.Director:getInstance():getEventDispatcher():dispatchEvent(var_56_2)

				break
			end
		end
	end
end

function Global.getPayId()
	if var_0_2 == cc.PLATFORM_OS_IPHONE or var_0_2 == cc.PLATFORM_OS_IPAD then
		local var_57_0 = require("luaoc")
		local var_57_1 = "OrderHelper"
		local var_57_2 = {}
		local var_57_3, var_57_4 = var_57_0.callStaticMethod(var_57_1, "getGamePayId", var_57_2)

		if var_57_3 then
			return var_57_4
		else
			return 0
		end
	end
end

function Global.loginTBT()
	if var_0_2 == cc.PLATFORM_OS_IPHONE or var_0_2 == cc.PLATFORM_OS_IPAD then
		local var_58_0 = require("luaoc")
		local var_58_1 = "IOSHelper"
		local var_58_2 = {}

		var_58_0.callStaticMethod(var_58_1, "loginTBT", var_58_2)
	end
end

function Global.logoutTBT()
	if var_0_2 == cc.PLATFORM_OS_IPHONE or var_0_2 == cc.PLATFORM_OS_IPAD then
		local var_59_0 = require("luaoc")
		local var_59_1 = "IOSHelper"
		local var_59_2 = {}

		var_59_0.callStaticMethod(var_59_1, "logoutTBT", var_59_2)
	end
end

if var_0_2 == cc.PLATFORM_OS_WINDOWS then
	Global.SUB_TEST = cc.UserDefault:getInstance():getBoolForKey("SUB_TEST", false)
end

function Global.queryDXVIP(arg_60_0)
	local function var_60_0(arg_61_0)
		local var_61_0 = json.decode(arg_61_0)

		if var_61_0.res_code == 0 then
			UserModelEx:setDXVipQueryState(-1)
			UserModelEx:setIsDXVip(false)
			var_0_0.show("获取尊享会员信息失败, 请确保您的网络畅通", 2)
		else
			UserModelEx:setDXVipQueryState(0)

			if var_61_0.status == 1 then
				UserModelEx:setIsDXVip(true)

				local var_61_1 = string.sub(var_61_0.order_time, 1, 10)

				UserModelEx:setDXOrderTime(var_61_1)

				if UserModelEx:getLastReceiveTime() == "" or UserModelEx:getLastReceiveTime() == nil then
					local var_61_2 = var_61_1
					local var_61_3 = string.sub(var_61_2, 1, 4)
					local var_61_4 = string.sub(var_61_2, 6, 7)
					local var_61_5 = string.sub(var_61_2, 9, 10)
					local var_61_6 = os.time({
						year = var_61_3,
						month = var_61_4,
						day = var_61_5
					}) - 86400
					local var_61_7 = os.date("*t", var_61_6)
					local var_61_8 = string.format("%d%02d%02d", var_61_7.year, var_61_7.month, var_61_7.day)

					UserModelEx:setLastReceiveTime(var_61_8)
				end
			else
				UserModelEx:setIsDXVip(false)
				UserModelEx:setDXOrderTime("")
				UserModelEx:setLastReceiveTime("")
			end
		end

		if arg_60_0 then
			arg_60_0()
		end

		UserModelEx:flushData()
	end

	if var_0_2 == cc.PLATFORM_OS_ANDROID then
		local var_60_1 = require("cocos.cocos2d.luaj")
		local var_60_2 = "org/cocos2dx/lua/AppActivity"
		local var_60_3 = "queryDXVIP"
		local var_60_4 = {
			var_60_0
		}
		local var_60_5 = "(I)V"

		var_60_1.callStaticMethod(var_60_2, var_60_3, var_60_4, var_60_5)
	elseif var_0_2 == cc.PLATFORM_OS_WINDOWS then
		if Global.SUB_TEST then
			var_60_0("{'res_code':1,'status':1,'order_time':'2016-02-23 10:10'}")
		else
			var_60_0("{'res_code':1,'status':0,'order_time':'2016-02-23 10:10'}")
		end
	end
end

function Global.subscribeDXVIP(arg_62_0)
	local function var_62_0(arg_63_0)
		if arg_63_0 == "1" then
			if var_0_2 == cc.PLATFORM_OS_WINDOWS then
				Global.SUB_TEST = true

				cc.UserDefault:getInstance():setBoolForKey("SUB_TEST", true)
				cc.UserDefault:getInstance():flush()
			end

			if arg_62_0 then
				arg_62_0(true)
			end

			var_0_0.show("订购尊享会员成功", 2)
		else
			if arg_62_0 then
				arg_62_0(false)
			end

			var_0_0.show("订购尊享会员失败", 2)
		end
	end

	if var_0_2 == cc.PLATFORM_OS_ANDROID then
		local var_62_1 = require("cocos.cocos2d.luaj")
		local var_62_2 = "org/cocos2dx/lua/AppActivity"
		local var_62_3 = "subscribeDXVIP"
		local var_62_4 = {
			var_62_0
		}
		local var_62_5 = "(I)V"

		var_62_1.callStaticMethod(var_62_2, var_62_3, var_62_4, var_62_5)
	else
		var_62_0("1")
	end
end

function Global.unsubscribeDXVIP()
	local function var_64_0(arg_65_0)
		if arg_65_0 == "1" then
			UserModelEx:setDXVipQueryState(-1)
			UserModelEx:setIsDXVip(false)
			UserModelEx:setDXOrderTime("")
			UserModelEx:setLastReceiveTime("")
			UserModelEx:flushData()
			var_0_0.show("退订尊享会员成功", 2)

			if var_0_2 == cc.PLATFORM_OS_WINDOWS then
				Global.SUB_TEST = false

				cc.UserDefault:getInstance():setBoolForKey("SUB_TEST", false)
				cc.UserDefault:getInstance():flush()
			end
		else
			var_0_0.show("退订尊享会员失败", 2)
		end
	end

	if var_0_2 == cc.PLATFORM_OS_ANDROID then
		local var_64_1 = require("cocos.cocos2d.luaj")
		local var_64_2 = "org/cocos2dx/lua/AppActivity"
		local var_64_3 = "unsubscribeDXVIP"
		local var_64_4 = {
			var_64_0
		}
		local var_64_5 = "(I)V"

		var_64_1.callStaticMethod(var_64_2, var_64_3, var_64_4, var_64_5)
	else
		var_64_0("1")
	end
end

function Global.isHaveDXVIP()
	if var_0_2 == cc.PLATFORM_OS_ANDROID then
		local var_66_0 = require("cocos.cocos2d.luaj")
		local var_66_1 = "org/cocos2dx/lua/AppActivity"
		local var_66_2 = "isHaveDXVIP"
		local var_66_3 = {}
		local var_66_4 = "()Z"
		local var_66_5, var_66_6 = var_66_0.callStaticMethod(var_66_1, var_66_2, var_66_3, var_66_4)

		return var_66_6
	else
		return true
	end
end

Global.isHaveDongMan()
