-- 泰坦重铸时光服-时光2-法师-旺仔芒果/椰奶冻-2026.11.13--
if GetLocale() ~= "zhCN" then return end
local L

------------
-- Skeram --
------------
L = DBM:GetModLocalization("Skeram")

L:SetGeneralLocalization{
	name = "预言者斯克拉姆"
}

----------------
-- Three Bugs --
----------------
L = DBM:GetModLocalization("ThreeBugs")

L:SetGeneralLocalization{
	name = "安其拉三宝"
}
L:SetMiscLocalization{
	Yauj = "亚尔基公主",
	Vem = "维姆",
	Kri = "克里勋爵"
}
L:SetWarningLocalization({
    WarnBugDied = "%s死了（剩余%d只）"
})
L:SetOptionLocalization{
	WarnBugDied = "提示安其拉三宝虫剩余"
}

-------------
-- Sartura --
-------------
L = DBM:GetModLocalization("Sartura")

L:SetGeneralLocalization{
	name = "沙尔图拉"
}
L:SetWarningLocalization({
    WarnGuardDied = "沙尔图拉的皇家卫兵：%d/3" -- NPC ID 15984
})
L:SetOptionLocalization{
    WarnGuardDied = "提示剩余的沙尔图拉的皇家卫兵"
}

--------------
-- Fankriss --
--------------
L = DBM:GetModLocalization("Fankriss")

L:SetGeneralLocalization{
	name = "顽强的范克瑞斯"
}

--------------
-- Viscidus --
--------------
L = DBM:GetModLocalization("Viscidus")

L:SetGeneralLocalization{
	name = "维希度斯"
}
L:SetWarningLocalization{
	WarnFreeze	= "冰冻：%d/3",
	WarnShatter	= "打碎：%d/2"
}
L:SetOptionLocalization{
	WarnFreeze	= "提示冰冻状态",
	WarnShatter	= "提示打碎状态"
}
L:SetMiscLocalization{
	Slow		= "的速度慢下来了！",
	Freezing	= "冻结了！",
	Frozen		= "变成了坚硬的固体！",
	Phase4 		= "开始出现裂缝！",
	Phase5 		= "看起来就要碎裂了！",
	FrostHits	= "冰霜命中",
	FrostHitsPerSecond = "冰霜每秒命中次数",
	MeleeHitsPerSecond = "近战每秒命中次数"
}

-------------
-- Huhuran --
-------------
L = DBM:GetModLocalization("Huhuran")

L:SetGeneralLocalization{
	name = "哈霍兰公主"
}

---------------
-- Twin Emps --
---------------
L = DBM:GetModLocalization("TwinEmpsAQ")

L:SetGeneralLocalization{
	name = "双子皇帝"
}

------------
-- C'Thun --
------------
L = DBM:GetModLocalization("CThun")

L:SetGeneralLocalization{
	name = "克苏恩"
}
L:SetWarningLocalization{
	WarnEyeTentacle			= "眼球触须",
	WarnClawTentacle2		= "利爪触须",
	WarnGiantEyeTentacle	= "巨眼触须",
	WarnGiantClawTentacle	= "巨钩触须",
	SpecWarnWeakened		= "克苏恩的力量被削弱了！"
}
L:SetTimerLocalization{
	TimerEyeTentacle		= "眼球触须",
	TimerClawTentacle		= "利爪触须",
	TimerGiantEyeTentacle	= "巨眼触须",
	TimerGiantClawTentacle	= "巨钩触须",
	TimerWeakened			= "虚弱结束"
}
L:SetOptionLocalization{
	WarnEyeTentacle			= "为眼球触须显示警告",
	WarnClawTentacle2		= "为利爪触须显示警告",
	WarnGiantEyeTentacle	= "为巨眼触须显示警告",
	WarnGiantClawTentacle	= "为巨钩触须显示警告",
	SpecWarnWeakened		= "当首领虚弱时显示特别警告",
	TimerEyeTentacle		= "为下一次眼球触须显示计时器",
	TimerClawTentacle		= "为下一次利爪触须显示计时器",
	TimerGiantEyeTentacle	= "为下一次巨眼触须显示计时器",
	TimerGiantClawTentacle	= "为下一次巨钩触须显示计时器",
	TimerWeakened			= "为首领虚弱时间显示计时器"
}
L:SetMiscLocalization{
	Stomach		= "克苏恩的胃",
	FleshTent	= "血肉触须",
    NotValid	= "AQ40 击杀信息：%s首领未击杀。"
}

----------------
-- Ouro --
----------------
L = DBM:GetModLocalization("Ouro")

L:SetGeneralLocalization{
	name = "奥罗"
}
L:SetWarningLocalization{
	WarnSubmerge		= "钻地",
	WarnEmerge			= "现身"
}
L:SetTimerLocalization{
	TimerSubmerge		= "钻地",
	TimerEmerge			= "现身"
}
L:SetOptionLocalization{
	WarnSubmerge		= "为钻地显示警告",
	TimerSubmerge		= "为钻地显示计时器",
	WarnEmerge			= "为现身显示警告",
	TimerEmerge			= "为现身显示计时器",
	SpecWarnEye			= "为巨眼显示警告"
}

----------------
-- AQ40 Trash --
----------------
L = DBM:GetModLocalization("AQ40Trash")

L:SetGeneralLocalization{
	name = "安其拉神殿小怪"
}

L:SetTimerLocalization{
	TimerExplosion = "爆炸幽灵"
}

L:SetWarningLocalization{
	WarnExplosion = "单个爆炸幽灵出现 - 快躲开",
	SpecWarnExplosion = "爆炸幽灵 - 快躲开",
}
L:SetOptionLocalization{
	WarnExplosion = "为爆炸幽灵显示警报（$spell:1214871）",
	SpecWarnExplosion = "当多个爆炸幽灵出现时显示特殊警告（$spell:1214871）",
	TimerExplosion = "为多个爆炸幽灵出现显示计时条（$spell:1214871）"
}

---------------
-- Kurinnaxx --
---------------
L = DBM:GetModLocalization("Kurinnaxx")

L:SetGeneralLocalization{
	name 		= "库林纳克斯"
}

------------
-- Rajaxx --
------------
L = DBM:GetModLocalization("Rajaxx")

L:SetGeneralLocalization{
	name 		= "拉贾克斯将军"
}
L:SetWarningLocalization{
	WarnWave	= "进攻次数%s",
}
L:SetOptionLocalization{
	WarnWave	= "为下一次进攻显示提示"
}
L:SetMiscLocalization{
	Wave12		= "它们来了。尽量别被它们干掉，新兵。",
	Wave12Alt 	= "拉贾克斯，还记得我说过要杀光其它虫子之后再干掉你么？",
	Wave3		= "我们复仇的时刻到了！让敌人的内心被黑暗吞噬吧！",
	Wave4		= "我们不用再呆在这座石墙里面了！我们很快就能报仇了！在我们的怒火面前，就连那些龙也会战栗！",
	Wave5		= "让敌人胆战心惊吧！让他们在恐惧中死去！",
	Wave6		= "鹿盔将会呜咽着哀求我饶他一命，就像他那懦弱的儿子一样！一千年来的屈辱会在今天洗清！",
	Wave7		= "范达尔！你的死期到了！藏到翡翠梦境里去吧，祈祷我们永远都找不到你！",
	Wave8		= "无礼的蠢货！我会亲自要了你们的命！"
}

----------
-- Moam --
----------
L = DBM:GetModLocalization("Moam")

L:SetGeneralLocalization{
	name 		= "莫阿姆"
}

----------
-- Buru --
----------
L = DBM:GetModLocalization("Buru")

L:SetGeneralLocalization{
	name 		= "吞咽者布鲁"
}
L:SetWarningLocalization{
	WarnPursue		= ">%s<被追击了",
	SpecWarnPursue	= "你被追击了",
	WarnDismember	= "%s命中了>%s<(%s)"
}
L:SetOptionLocalization{
	WarnPursue		= "提示被追击的目标",
	SpecWarnPursue	= "当你被追击的时候显示特别警告",
	WarnDismember	= DBM_CORE_L.AUTO_ANNOUNCE_OPTIONS.spell:format(96)
}
L:SetMiscLocalization{
	PursueEmote 	= "凝视着"
}

-------------
-- Ayamiss --
-------------
L = DBM:GetModLocalization("Ayamiss")

L:SetGeneralLocalization{
	name 		= "狩猎者阿亚米斯"
}

--------------
-- Ossirian --
--------------
L = DBM:GetModLocalization("Ossirian")

L:SetGeneralLocalization{
	name 		= "无疤者奥斯里安"
}

----------------
-- AQ20 Trash --
----------------
L = DBM:GetModLocalization("AQ20Trash")

L:SetGeneralLocalization{
	name = "安其拉废墟小怪"
}

L:SetTimerLocalization{
	TimerExplosion = "爆炸幽灵"
}

L:SetWarningLocalization{
	WarnExplosion = "单个爆炸幽灵出现 - 快躲开",
	SpecWarnExplosion = "爆炸幽灵 - 快躲开",
}
L:SetOptionLocalization{
	WarnExplosion = "为爆炸幽灵显示警报（$spell:1214871）",
	SpecWarnExplosion = "当多个爆炸幽灵出现时显示特殊警告（$spell:1214871）",
	TimerExplosion = "为多个爆炸幽灵出现显示计时条（$spell:1214871）"
}

-----------------
--  Razorgore  --
-----------------
L = DBM:GetModLocalization("Razorgore")

L:SetGeneralLocalization{
	name = "狂野的拉佐格尔"
}

L:SetMiscLocalization{
	Pull 	= "入侵者闯进了孵化间！我们要不惜一切代价保护龙蛋！"
}

-------------------
--  Vaelastrasz  --
-------------------
L = DBM:GetModLocalization("Vaelastrasz")

L:SetGeneralLocalization{
	name	= "堕落的瓦拉斯塔兹"
}

L:SetMiscLocalization{
	Event	= "太晚了，朋友们！奈法利安的堕落力量已经生效……我无法……控制自己。"
}

-----------------
--  Broodlord  --
-----------------
L = DBM:GetModLocalization("Broodlord")

L:SetGeneralLocalization{
	name	= "勒什雷尔"
}

L:SetMiscLocalization{
	Pull	= "你怎么进来的？你们这种生物不能进来！我要毁灭你们！"
}

---------------
--  Firemaw  --
---------------
L = DBM:GetModLocalization("Firemaw")

L:SetGeneralLocalization{
	name = "费尔默"
}

---------------
--  Ebonroc  --
---------------
L = DBM:GetModLocalization("Ebonroc")

L:SetGeneralLocalization{
	name = "埃博诺克"
}

----------------
--  Flamegor  --
----------------
L = DBM:GetModLocalization("Flamegor")

L:SetGeneralLocalization{
	name = "弗莱格尔"
}

----------------
--  Ebonroc and Flamegor  --
----------------
L = DBM:GetModLocalization("EbonrocandFlamegor")

L:SetGeneralLocalization{
	name = "埃博诺克与弗莱格尔"
}

L:SetTimerLocalization{
	TimerBrandCD	= "烙印"
}
L:SetOptionLocalization{
	TimerBrandCD	= "为烙印冷却显示计时条"
}

L:SetMiscLocalization{
	Ebonroc		= "埃博诺克",
	Flamegor	= "弗莱格尔"
}

-----------------------
--  Vulnerabilities  --
-----------------------
-- Chromaggus, Death Talon Overseer and Death Talon Wyrmguard
L = DBM:GetModLocalization("BWLTrash")

L:SetGeneralLocalization{
	name = "黑翼之巢小怪"
}
L:SetWarningLocalization{
	WarnVulnerable		= "%s易伤"
}
L:SetOptionLocalization{
	WarnVulnerable		= "为法术易伤显示提示"
}
L:SetMiscLocalization{
	Fire		= "火焰",
	Nature		= "自然",
	Frost		= "冰霜",
	Shadow		= "暗影",
	Arcane		= "奥术",
	Holy		= "神圣"
}

------------------
--  Chromaggus  --
------------------
L = DBM:GetModLocalization("Chromaggus")

L:SetGeneralLocalization{
	name = "克洛玛古斯"
}
L:SetWarningLocalization{
	WarnBreath		= "%s",
	WarnVulnerable	= "%s易伤"
}
L:SetTimerLocalization{
	TimerBreathCD	= "%s",
	TimerBreath		= "%s",
	TimerVulnCD		= "易伤切换",
	TimerAllBreaths = "吐息连射"
}
L:SetOptionLocalization{
	WarnBreath			= "为克洛玛古斯其中一个吐息显示警告",
	WarnVulnerableNew	= "为法术易伤显示提示",
	TimerBreathCD		= "显示吐息冷却",
	TimerBreath			= "显示吐息施法",
	TimerVulnCD			= "显示易伤周期",
	TimerAllBreaths = "为吐息连射显示计时条"
}
L:SetMiscLocalization{
	Breath1		= "第一次吐息",
	Breath2		= "第二次吐息",
	VulnEmote	= "%s的皮肤闪着微光，它畏缩了。",
	Vuln		= "易伤",
	Fire		= "火焰",
	Nature		= "自然",
	Frost		= "冰霜",
	Shadow		= "暗影",
	Arcane		= "奥术",
	Holy		= "神圣"
}

----------------
--  Nefarian  --
----------------
L = DBM:GetModLocalization("Nefarian-Classic")

L:SetGeneralLocalization{
	name = "奈法利安"
}
L:SetWarningLocalization{
	WarnAddsLeft		= "还剩%d个小怪",
	WarnClassCall		= "点名%s",
	specwarnClassCall	= "你的职业被点名！"
}
L:SetTimerLocalization{
	TimerClassCall		= "点名%s结束"
}
L:SetOptionLocalization{
	TimerClassCall		= "为点名持续时间显示计时器",
	WarnAddsLeft		= "通报杀死的龙兽数量，直到进入第二阶段",
	WarnClassCall		= "提示职业点名",
	specwarnClassCall	= "警报：当你的职业被点名时显示警报。",
	WarnPhase			= "提示阶段转换"
}
L:SetMiscLocalization{
	YellP1 		= "比赛开始！",
	YellP2		= "干得好，我的手下。凡人的勇气开始消退了！现在，让我们看看他们如何应对黑石塔的真正主人的力量！！！",
	YellP3		= "不可能！出现吧，我的仆人！再次为你们的主人效力！",
	YellShaman	= "萨满祭司，让我看看你们的图腾到底是干什么用的！",
	YellPaladin	= "圣骑士……听说你们有无数条命。让我看看到底是怎么样的吧。",
	YellDruid	= "德鲁伊和你们愚蠢的变形法术。让我们看看有什么事情会发生吧！",
	YellPriest	= "牧师们！如果你们要继续这么治疗的话，那我们就来玩点有趣的东西吧！",
	YellWarrior	= "战士们，我知道你们应该更凶猛一些！让我们来见识一下吧！",
	YellRogue	= "潜行者？不要躲躲藏藏了，勇敢地面对我吧！",
	YellWarlock	= "术士们，不要随便去尝试那些你们根本不理解的法术。看到后果了吧？",
	YellHunter	= "猎人们，还有你们那些讨厌的玩具枪！",
	YellMage	= "你们也是法师？小心别玩火自焚……",
	YellDK		= "死亡骑士士们...来这。",
	YellMonk	= "武僧",
	YellDH		= "恶魔猎手？遮住眼睛还真奇怪。这样还看得到周围的世界吗？"
}

----------------------
--  SoD BWL Trials  --
----------------------
L = DBM:GetModLocalization("SoDBWLTrials")

L:SetGeneralLocalization{
	name = "探索赛季试炼"
}
L:SetWarningLocalization{
	SpecWarnBothBombs		= ">%s<同时中了蓝绿炸弹",
	SpecWarnBothBombsYou	= "你同时中了蓝绿炸弹",
}
L:SetTimerLocalization{
	TimerBombs				= DBM_COMMON_L.BOMBS
}
L:SetOptionLocalization{
	SpecWarnBothBombs		= "当同一玩家同时中了蓝绿炸弹时显示特殊警告。",
	SpecWarnBothBombsYou	= "当你同时中了蓝绿炸弹时显示特殊警告。",
	TimerBombs				= "为蓝绿试炼炸弹显示计时条"
}

L:SetMiscLocalization{
	BlueBomb = (DBM_COMMON_L.BLUE or "蓝") .. " " .. DBM_COMMON_L.BOMB,
	GreenBomb = (DBM_COMMON_L.GREEN or "绿") .. " " .. DBM_COMMON_L.BOMB,
	BlueTrial = "蓝色试炼",
	GreenTrial = "绿色试炼",
	GreenAndBlue = "同一玩家同时中蓝绿",
}

----------------
--  Lucifron  --
----------------
L = DBM:GetModLocalization("Lucifron")

L:SetGeneralLocalization{
	name = "鲁西弗隆"
}
L:SetWarningLocalization({
	WarnGuardDied = "烈焰行者护卫：%d/2" -- NPC ID 12119
})
L:SetOptionLocalization{
	WarnGuardDied = "提示剩余的烈焰行者护卫"
}

----------------
--  Magmadar  --
----------------
L = DBM:GetModLocalization("Magmadar")

L:SetGeneralLocalization{
	name = "玛格曼达"
}

----------------
--  Gehennas  --
----------------
L = DBM:GetModLocalization("Gehennas")

L:SetGeneralLocalization{
	name = "基赫纳斯"
}
L:SetWarningLocalization({
	WarnGuardDied = "烈焰行者：%d/%d" -- NPC ID 11661
})
L:SetOptionLocalization{
	WarnGuardDied = "提示剩余的烈焰行者"
}

------------
--  Garr  --
------------
L = DBM:GetModLocalization("Garr-Classic")

L:SetGeneralLocalization{
	name = "加尔"
}
L:SetMiscLocalization{
	Firesworn = "火誓者"
}

--------------
--  Geddon  --
--------------
L = DBM:GetModLocalization("Geddon")

L:SetGeneralLocalization{
	name = "迦顿男爵"
}

----------------
--  Shazzrah  --
----------------
L = DBM:GetModLocalization("Shazzrah")

L:SetGeneralLocalization{
	name = "沙斯拉尔"
}

----------------
--  Sulfuron  --
----------------
L = DBM:GetModLocalization("Sulfuron")

L:SetGeneralLocalization{
	name = "萨弗隆先驱者"
}
L:SetWarningLocalization({
	WarnGuardDied = "烈焰行者祭司：%d/4" -- NPC ID 11662
})
L:SetOptionLocalization{
	WarnGuardDied = "提示剩余的烈焰行者祭司"
}

----------------
--  Golemagg  --
----------------
L = DBM:GetModLocalization("Golemagg")

L:SetGeneralLocalization{
	name = "焚化者古雷曼格"
}

-----------------
--  Majordomo  --
-----------------
L = DBM:GetModLocalization("Majordomo")

L:SetGeneralLocalization{
	name = "管理者埃克索图斯"
}
L:SetMiscLocalization{
	FlamewakerElite		= "烈焰行者精英",
	FlamewakerHealer	= "烈焰行者医师"
}
L:SetTimerLocalization{
	timerShieldCD		= "护盾"
}
L:SetOptionLocalization{
	timerShieldCD		= "为下一次伤害/魔法反射护盾显示计时器"
}

----------------
--  Ragnaros  --
----------------
L = DBM:GetModLocalization("Ragnaros-Classic")

L:SetGeneralLocalization{
	name = "拉格纳罗斯"
}
L:SetWarningLocalization{
	WarnSubmerge		= "隐没",
	WarnEmerge			= "现身",
	WarnGuardDied		= "烈焰之子：%d/8" -- NPC ID 12143
}
L:SetTimerLocalization{
	TimerSubmerge		= "隐没",
	TimerEmerge			= "现身",
	timerCombatStart	= DBM_CORE_L.AUTO_TIMER_TEXTS.combat
}
L:SetOptionLocalization{
	WarnSubmerge		= "为隐没显示警告",
	TimerSubmerge		= "为隐没显示计时器",
	WarnEmerge			= "为现身显示警告",
	TimerEmerge			= "为现身显示计时器",
	timerCombatStart	= DBM_CORE_L.AUTO_TIMER_OPTIONS.combat,
	WarnGuardDied		= "提示剩余的烈焰之子"
}
L:SetMiscLocalization{
	Submerge	= "出现吧，我的奴仆！ 保卫你们的主人！",
	Pull		= "你这个莽撞的家伙！你简直是自寻死路！看吧，你惊动了主人！"
}

-----------------
--  The Molten Core  --
-----------------
L = DBM:GetModLocalization("MoltenCore")

L:SetGeneralLocalization{
	name = "熔火之心"
}

L:SetOptionLocalization{
	YellHeartCleared	= "当灰烬/烬火之心被移除时大喊。",
	WarnBossPower		= "当首领能量达到50%、75%、90%和100%时显示警告"
}

L:SetWarningLocalization{
	WarnBossPower		= "首领能量达到%d%%"
}

-----------------
--  MC: Trash  --
-----------------
L = DBM:GetModLocalization("MCTrash")

L:SetGeneralLocalization{
	name = "熔火之心小怪"

}
-------------------
--  Venoxis  --
-------------------
L = DBM:GetModLocalization("Venoxis")

L:SetGeneralLocalization{
	name = "高阶祭司温诺希斯"
}

-------------------
--  Jeklik  --
-------------------
L = DBM:GetModLocalization("Jeklik")

L:SetGeneralLocalization{
	name = "高阶祭司耶克里克"
}

-------------------
--  Marli  --
-------------------
L = DBM:GetModLocalization("Marli")

L:SetGeneralLocalization{
	name = "高阶祭司玛尔里"
}

-------------------
--  Thekal  --
-------------------
L = DBM:GetModLocalization("Thekal")

L:SetGeneralLocalization{
	name = "高阶祭司塞卡尔"
}

L:SetWarningLocalization({
	WarnSimulKill	= "大约15秒内复活"
})

L:SetTimerLocalization({
	TimerSimulKill	= "复活术"
})

L:SetOptionLocalization({
	WarnSimulKill	= "通告第一个怪物倒下,马上将复活",
	TimerSimulKill	= "显示牧师复活计时器"
})

L:SetMiscLocalization({
	PriestDied	= "%s死了。",
	YellPhase2	= "西瓦尔拉，让我感受你的愤怒吧！"
})

-------------------
--  Arlokk  --
-------------------
L = DBM:GetModLocalization("Arlokk")

L:SetGeneralLocalization{
	name = "高阶祭司娅尔罗"
}

-------------------
--  Hakkar  --
-------------------
L = DBM:GetModLocalization("Hakkar")

L:SetGeneralLocalization{
	name = "哈卡"
}

-------------------
--  Bloodlord  --
-------------------
L = DBM:GetModLocalization("Bloodlord")

L:SetGeneralLocalization{
	name = "血领主曼多基尔"
}
L:SetMiscLocalization{
	GazeYell	= "我正在看着你"
}

-------------------
--  Edge of Madness  --
-------------------
L = DBM:GetModLocalization("EdgeOfMadness")

L:SetGeneralLocalization{
	name = "疯狂之缘"
}

-------------------
--  Gahz'ranka  --
-------------------
L = DBM:GetModLocalization("Gahzranka")

L:SetGeneralLocalization{
	name = "加兹兰卡"
}

-------------------
--  Jindo  --
-------------------
L = DBM:GetModLocalization("Jindo")

L:SetGeneralLocalization{
	name = "妖术师金度"
}

L:SetMiscLocalization{
	Ghosts = "幽灵"
}

--------------
--  Onyxia  --
--------------
L = DBM:GetModLocalization("OnyxiaVanilla")

L:SetGeneralLocalization{
	name 			= "奥妮克希亚"
}

L:SetWarningLocalization{
	WarnWhelpsSoon		= "奥妮克希亚雏龙即将出现"
}

L:SetTimerLocalization{
	TimerWhelps 		= "奥妮克希亚雏龙"
}

L:SetOptionLocalization{
	TimerWhelps			= "为奥妮克希亚雏龙显示计时条",
	WarnWhelpsSoon		= "为奥妮克希亚雏龙显示预警",
	SoundWTF3			= "为经典传奇式奥妮克希亚副本播放一些有趣的音效",
	WarnTargetCasts		= "当奥妮克希亚的巢穴守卫施法时显示警报（仅你的目标）"--AI translated (check me)
}

L:SetMiscLocalization{
	YellP1 			= "真是走运。通常我必须离开窝才能找到食物。",
	YellP2 			= "这毫无意义的行动让我很厌烦。我会从上空把你们都烧成灰！",
	YellP3 			= "看起来需要再给你一次教训，凡人！",
	SoDWarning = "欢迎来到%s。DBM 将在战斗中播放一些来自经典传奇团队的趣味音效。你可以在 DBM 界面中关闭它：输入 /dbm，前往团队副本 -> 经典，找到奥妮克希亚模块。"
}

-------------------
--  Anub'Rekhan  --
-------------------
L = DBM:GetModLocalization("AnubRekhanVanilla")

L:SetGeneralLocalization({
	name 				= "阿努布雷坎"
})

L:SetMiscLocalization({
	Pull1					= "对，跑吧！那样伤口出血就更多了！",
	Pull2					= "一些小点心……",
	Pull3					= "你们逃不掉的。"
})

----------------------------
--  Grand Widow Faerlina  --
----------------------------
L = DBM:GetModLocalization("FaerlinaVanilla")

L:SetGeneralLocalization({
	name 				= "黑女巫法琳娜"
})

L:SetMiscLocalization({
	Pull1					= "跪下求饶吧，懦夫！",
	Pull2					= "休想从我面前逃掉！",
	Pull3					= "以主人之名，杀了他们！",
	Pull4					= "逃啊！有本事就逃啊！"
})

---------------
--  Maexxna  --
---------------
L = DBM:GetModLocalization("MaexxnaVanilla")

L:SetGeneralLocalization({
	name 					= "迈克斯纳"
})

------------------------------
--  Noth the Plaguebringer  --
------------------------------
L = DBM:GetModLocalization("NothVanilla")

L:SetGeneralLocalization({
	name 					= "瘟疫使者诺斯"
})

L:SetWarningLocalization({
	WarningTeleportNow		= "传送",
	WarningTeleportSoon		= "20秒后传送"
})

L:SetTimerLocalization({
	TimerTeleport			= "传送",
	TimerTeleportBack		= "传送回来"
})

L:SetOptionLocalization({
	WarningTeleportNow		= "为传送显示警报",
	WarningTeleportSoon		= "为传送显示预警",
	TimerTeleport			= "为传送显示计时条",
	TimerTeleportBack		= "为传送回来显示计时条"
})

L:SetMiscLocalization({
	Pull1				= "死吧，入侵者！",
	Pull2				= "荣耀归于我主！",
	Pull3				= "我要没收你的生命！",
	AddsYell			= "起来吧，我的战士们！起来，再为主人尽忠一次！"
})

--------------------------
--  Heigan the Unclean  --
--------------------------
L = DBM:GetModLocalization("HeiganVanilla")

L:SetGeneralLocalization({
	name 				= "肮脏的希尔盖"
})

L:SetWarningLocalization({
	WarningTeleportNow		= "传送",
	WarningTeleportSoon		= "%d秒后传送"
})

L:SetTimerLocalization({
	TimerTeleport			= "传送"
})

L:SetOptionLocalization({
	WarningTeleportNow		= "为传送显示警报",
	WarningTeleportSoon		= "为传送显示提前警报",
	TimerTeleport			= "为传送显示计时条"
})

L:SetMiscLocalization({
	Pull1				= "你是我的了。",
	Pull2				= "我看到你了……",
	Pull3				= "你……就是下一个。"
})

---------------
--  Loatheb  --
---------------
L = DBM:GetModLocalization("LoathebVanilla")

L:SetGeneralLocalization({
	name 				= "洛欧塞布"
})

L:SetWarningLocalization({
	WarningHealSoon			= "3秒后可以治疗",
	WarningHealNow			= "现在治疗"
})

L:SetOptionLocalization({
	WarningHealSoon			= "为3秒后可以治疗显示提前警报",
	WarningHealNow			= "为现在治疗显示警报",
	Sorting					= "排序",
	Alphabetical			= "按字母",
	Duration				= "持续时间"
})

-----------------
--  Patchwerk  --
-----------------
L = DBM:GetModLocalization("PatchwerkVanilla")

L:SetGeneralLocalization({
	name 				= "帕奇维克"
})

L:SetMiscLocalization({
	Pull1 				= "帕奇维克要跟你玩！",
	Pull2 				= "帕奇维克是克尔苏加德的战神！"
})

-----------------
--  Grobbulus  --
-----------------
L = DBM:GetModLocalization("GrobbulusVanilla")

L:SetGeneralLocalization({
	name 				= "格罗布鲁斯"
})

-------------
--  Gluth  --
-------------
L = DBM:GetModLocalization("GluthVanilla")

L:SetGeneralLocalization({
	name 				= "格拉斯"
})

----------------
--  Thaddius  --
----------------
L = DBM:GetModLocalization("ThaddiusVanilla")

L:SetGeneralLocalization({
	name 				= "塔迪乌斯"
})

L:SetMiscLocalization({
	Stalagg 	= "斯塔拉格",
	Feugen 		= "费尔根",
	Yell1P1		= "主人要吃了你！",
	Yell2P1		= "斯塔拉格要碾碎你！",
	Yell1P2 	= "咬碎……你的……骨头……",
	Yell2P2 	= "打……烂……你！",
	Yell3P2 	= "杀……",
	EmoteDies 	= "%s死了。",
	EmoteRevive = "%s被猛烈的电击复活了！"
})

L:SetOptionLocalization({
	WarningChargeChanged		= "当你的极性改变时显示特别警报",
	WarningChargeNotChanged		= "当你的极性没有改变时显示特别警报",
	AirowsEnabled				= "显示箭头 $spell:28089",
	Never						= "不要显示",
	TwoCamp						= "显示箭头 (正常 \"两边\" 站位打法)",
	ArrowsRightLeft				= "显示左/右箭头 给 \"四角\" 站位打法 (如果极性改变显示左箭头, 没变显示右箭头)",
	ArrowsInverse				= "显示反转的 \"四角\" 站位打法 (如果极性改变显示右箭头, 没变显示左箭头)"
})

L:SetWarningLocalization({
	WarningChargeChanged		= "极性变为%s",
	WarningChargeNotChanged		= "极性没有改变"
})

----------------------------
--  Instructor Razuvious  --
----------------------------
L = DBM:GetModLocalization("RazuviousVanilla")

L:SetGeneralLocalization({
	name 				= "教官拉苏维奥斯"
})

L:SetMiscLocalization({
	Pull1 				= "仁慈无用！",
	Pull2 				= "练习时间到此为止！都拿出真本事来！",
	Pull3 				= "按我教导的去做！",
	Pull4 				= "绊腿……有什么问题么？",
	Understudy			= "见习死亡骑士"
})

----------------------------
--  Gothik the Harvester  --
----------------------------
L = DBM:GetModLocalization("GothikVanilla")

L:SetGeneralLocalization({
	name 				= "收割者戈提克"
})

L:SetOptionLocalization({
	TimerWave				= "为下一波小怪显示计时条",
	WarningWaveSoon			= "为小怪出现显示提前警报",
	WarningWaveSpawned		= "为小怪出现显示警报",
	WarningRiderDown		= "当冷酷的骑兵死亡时显示警报",
	WarningKnightDown		= "当冷酷的死亡骑士死亡时显示警报"
})

L:SetTimerLocalization({
	TimerWave				= "第%d/18波",
})

L:SetWarningLocalization({
	WarningWaveSoon			= "3秒后第%d波：%s",
	WarningWaveSpawned		= "第%d波：%s出现了",
	WarningRiderDown		= "骑兵已死亡",
	WarningKnightDown		= "死亡骑士已死亡"
})

L:SetMiscLocalization({
	WarningWave1			= "%d %s",
	WarningWave2			= "%d %s 和 %d %s",
	WarningWave3			= "%d %s, %d %s 和 %d %s",
	Trainee					= "学徒",
	Knight					= "死亡骑士",
	Horse					= "鬼灵战马",
	Rider					= "骑兵"
})

---------------------
--  Four Horsemen  --
---------------------
L = DBM:GetModLocalization("HorsemenVanilla")

L:SetGeneralLocalization({
	name 				= "天启四骑士"
})

L:SetOptionLocalization({
	WarningMarkSoon				= "为印记显示提前警报",
	SpecialWarningMarkOnPlayer	= "当你印记叠加多于四层时显示特别警报",
	timerMark					= "为下一个印记显示计时器（含层数）",
	WarnHorsemanDied			= "提示天启四骑士剩余"
})

L:SetTimerLocalization({
	timerMark	= "印记%d"
})

L:SetWarningLocalization({
	WarningMarkSoon				= "3秒后印记%d",
	SpecialWarningMarkOnPlayer	= "%s：%s",
	WarnHorsemanDied 			= "%s死了（剩余%d只）"
})

L:SetMiscLocalization({
	Korthazz			= "库尔塔兹领主",
	Mograine			= "大领主莫格莱尼",
	Blaumeux			= "女公爵布劳缪克丝",
	Zeliek				= "瑟里耶克爵士"
})
-----------------
--  Sapphiron  --
-----------------
L = DBM:GetModLocalization("SapphironVanilla")

L:SetGeneralLocalization({
	name 				= "萨菲隆"
})

L:SetOptionLocalization({
	WarningAirPhaseSoon		= "为空中阶段显示提前警报",
	WarningAirPhaseNow		= "提示空中阶段",
	WarningLanded			= "提示地上阶段",
	TimerAir				= "为空中阶段显示计时条",
	TimerLanding			= "为降落显示计时条"
})

L:SetWarningLocalization({
	WarningAirPhaseSoon		= "空中阶段即将开始",
	WarningAirPhaseNow		= "空中阶段",
	WarningLanded			= "萨菲隆降落了"
})

L:SetTimerLocalization({
	TimerAir				= "空中阶段",
	TimerLanding			= "降落"
})

------------------
--  Kel'Thuzad  --
------------------

L = DBM:GetModLocalization("KelThuzadVanilla")

L:SetGeneralLocalization({
	name 				= "克尔苏加德"
})

L:SetMiscLocalization({
	YellP1 				= "仆从们，侍卫们，隶属于黑暗与寒冷的战士们！听从克尔苏加德的召唤！"
})

-----------------
--  Naxx Trash --
-----------------

L = DBM:GetModLocalization("NaxxTrash")

L:SetGeneralLocalization({
	name = "纳克萨玛斯小怪"
})

--------------------
--  SoD Hardmode  --
--------------------

L = DBM:GetModLocalization("SoD_NaxxHardmode")

L:SetGeneralLocalization({
	name = "探索赛季困难模式"
})

L:SetOptionLocalization({
	AutomateEmote		= "尝试为行军令自动触发正确的表情动作（可能因暴雪修复而失效）",
	AffixTimer			= "为困难模式词缀显示计时条",
	WarnEggs			= "显示虫卵生成的警报（蜘蛛区困难模式）",
	SpecWarnOrders		= "当 DBM 无法自动执行行军令时显示特别警告"
})

L.MarchingOrderTranslationComplete = true
L:SetMiscLocalization({
	Affixes				= "词缀",
	ConstructAffix		= "闪电炸弹",
	SpiderAffix			= "爆炸虫卵",
	UnsupportedLocale	= [[欢迎来到强化军事区！
此处的困难模式机制会随机选择玩家，要求他们做出指定的表情动作。
我们对你的客户端语言 %s 的支持仍不完整，DBM 可能会漏掉一些表情动作。
你可以帮忙！把困难模式机制中使用的确切文本（截图、视频、Transcriptor 日志）分享到 discord.gg/deadlybossmods 给我们。
]],
	AutomatedEmote		= "DBM 尝试为行军令自动执行表情动作 %s（可能因暴雪阻止自动化而失效）。",
	AutomatedEmoteGuess	= "DBM 基于猜测尝试为行军令自动执行表情动作 %s。这正确吗？请在 discord.gg/deadlybossmods 告诉我们",
	OrderDance			= "给我跳舞！",
	OrderRoar			= "让我听听你最响的咆哮！",
	OrderSalute			= "敬礼，蛆虫！",
	OrderBow			= "向我鞠躬，凡人！",
	OrderPray			= "跪下祈祷！",
	OrderKneel			= nil,
	GuessOrderDance		= nil,
	GuessOrderRoar		= nil,
	GueesOrderSalute	= nil,
	GuessOrderBow		= nil,
	GuessOrderPray		= nil,
	GuessOrderKneel		= nil,
})

L:SetWarningLocalization({
	WarnEggs		= "虫卵出现",
	SpecWarnOrders	= "行军令：%s"
})

L:SetTimerLocalization({
	AffixTimer	= "词缀"
})


---------------------------
--  Season of Discovery  --
---------------------------

---------------------------
--  Blackfathom Deeps  --
---------------------------

------------------
--  Baron Aquanis  --
------------------
L = DBM:GetModLocalization("BaronAuanisSoD")

L:SetGeneralLocalization({
	name = "阿奎尼斯男爵"
})

L:SetMiscLocalization({
	Water		= "水"
})

------------------
--  Ghamoo-ra  --
------------------
L = DBM:GetModLocalization("GhamooraSoD")

L:SetGeneralLocalization({
	name = "加摩拉"
})

------------------
--  Lady Sarevess  --
------------------
L = DBM:GetModLocalization("LadySarevessSoD")

L:SetGeneralLocalization({
	name = "萨利维丝"
})

------------------
--  Gelihast  --
------------------
L = DBM:GetModLocalization("GelihastSoD")

L:SetGeneralLocalization({
	name = "格里哈斯特"
})

L:SetTimerLocalization{
	TimerImmune = "免疫结束"
}

L:SetOptionLocalization({
	TimerImmune	= "为格里哈斯特在阶段转换期间免疫的持续时间显示计时条。"
})

------------------
--  Lorgus Jett  --
------------------
L = DBM:GetModLocalization("LorgusJettSoD")

L:SetGeneralLocalization({
	name = "洛古斯·杰特"
})

L:SetWarningLocalization({
	warnPriestRemaining		= "还剩%s名女祭司"
})

L:SetOptionLocalization({
	warnPriestRemaining	= "显示黑渊潮汐女祭司剩余数量的警告"
})

------------------
--  Twilight Lord Kelris  --
------------------
L = DBM:GetModLocalization("TwilightLordKelrisSoD")

L:SetGeneralLocalization({
	name = "暮光领主克尔里斯"
})

------------------
--  Aku'mai  --
------------------
L = DBM:GetModLocalization("AkumaiSoD")

L:SetGeneralLocalization({
	name = "阿库麦尔"
})

------------------
--  Gnomeregan  --
------------------

---------------------------
--  Crowd Pummeler 9-60  --
---------------------------
L = DBM:GetModLocalization("CrowdPummellerSoD")

L:SetGeneralLocalization({
	name = "群体打击者9-60"
})

---------------
--  Grubbis  --
---------------
L = DBM:GetModLocalization("GrubbisSoD")

L:SetGeneralLocalization({
	name = "格鲁比斯"
})

L:SetMiscLocalization({
	FirstPull = "在诺莫瑞根各地，还有一些会喷出辐射性物质的通风井。",
	Pull = "糟了！这样的震颤只能代表一件事……"
})
----------------------------
--  Electrocutioner 6000  --
----------------------------
L = DBM:GetModLocalization("ElectrocutionerSoD")

L:SetGeneralLocalization({
	name = "电刑器6000型"
})

-----------------------
--  Viscous Fallout  --
-----------------------
L = DBM:GetModLocalization("ViscousFalloutSoD")

L:SetGeneralLocalization({
	name = "粘性辐射尘"
})

----------------------------
--  Mechanical Menagerie  --
----------------------------
L = DBM:GetModLocalization("MechanicalMenagerieSoD")

L:SetGeneralLocalization({
	name = "机械博览馆"
})

L:SetMiscLocalization{
	Sheep		= "羊",
	Whelp		= "雏龙",
	Squirrel	= "松鼠",
	Chicken		= "鸡"
}

-----------------------------
--  Mekgineer Thermaplugg  --
-----------------------------
L = DBM:GetModLocalization("ThermapluggSoD")

L:SetGeneralLocalization({
	name = "机械师瑟玛普拉格"
})

L:SetTimerLocalization{
	timerTankCD = "坦克技能"
}

L:SetOptionLocalization({
	timerTankCD	= "为第4阶段随机坦克技能冷却显示计时条"
})

------------------
--  Sunken Temple  --
------------------

--------------
-- ST Trash --
--------------
L = DBM:GetModLocalization("STTrashSoD")

L:SetGeneralLocalization{
	name = "沉没的神庙小怪"
}

---------------------------
--  Atal'alarion  --
---------------------------
L = DBM:GetModLocalization("AtalalarionSoD")

L:SetGeneralLocalization({
	name = "阿塔拉利恩"
})

---------------------------
--  Festering Rotslime  --
---------------------------
L = DBM:GetModLocalization("FesteringRotslimeSoD")

L:SetGeneralLocalization({
	name = "腐溃烂泥"
})

---------------------------
--  Atal'ai Defenders  --
---------------------------
L = DBM:GetModLocalization("AtalaiDefendersSoD")

L:SetGeneralLocalization({
	name = "阿塔莱防御者"
})

L:SetOptionLocalization({
	SetIconsOnGhosts = "为幽灵首领设置图标"
})

---------------------------
--  Dreamscythe and Weaver  --
---------------------------
L = DBM:GetModLocalization("DreamscytheAndWeaverSoD")

L:SetGeneralLocalization({
	name = "德姆塞卡尔与德拉维沃尔"
})

---------------------------
--  Avatar of Hakkar  --
---------------------------
L = DBM:GetModLocalization("AvatarofHakkarSoD")

L:SetGeneralLocalization({
	name = "哈卡的化身"
})

---------------------------
--  Jammal'an and Ogom  --
---------------------------
L = DBM:GetModLocalization("JammalanAndOgomSoD")

L:SetGeneralLocalization({
	name = "迦玛兰和奥戈姆"
})

---------------------------
--  Morphaz and Hazzas  --
---------------------------
L = DBM:GetModLocalization("MorphazandHazzasSoD")

L:SetGeneralLocalization({
	name = "摩弗拉斯和哈扎斯"
})

---------------------------
--  Shade of Eranikus  --
---------------------------
L = DBM:GetModLocalization("ShadeofEranikusSoD")

L:SetGeneralLocalization({
	name = "伊兰尼库斯的阴影"
})

-----------------------------
--  Scarlet Enclave (SoD)  --
-----------------------------

L = DBM:GetModLocalization("Balnazzar")

L:SetMiscLocalization{
	OtherPlayer = "另一名玩家",
	Tick = "跳数"
}

L = DBM:GetModLocalization("Solistrasza")


L = DBM:GetModLocalization("Beatrix")

L:SetMiscLocalization{
	YellFroggers1 = "冲破他们的阵线",
	YellFroggers2 = "准备好骑枪",
	CannonMistress = "炮台女主人林德",
	YellPhase2 = "我们团结一致！让敌人在我们的力量面前颤抖吧！",
	Footmen = "步兵",
	Horses = "战马",
	YellMeteor = "奥术师，把他们化为灰烬",
}


L = DBM:GetModLocalization("RebornCouncil")


L = DBM:GetModLocalization("Caldoran")


L = DBM:GetModLocalization("LillianVoss")


L = DBM:GetModLocalization("Beastmaster")

L:SetOptionLocalization({
	TimerMark = "为下一次吸取/点燃印记显示计时条（带计数）",
	WarnMark = "为吸取/点燃印记显示警告（带计数）"
})

L:SetTimerLocalization({
	TimerMark	= "印记%d",
})

L:SetWarningLocalization({
	WarnMark = "印记%d"
})


L = DBM:GetModLocalization("Mason")

L:SetMiscLocalization{
	Cannons1 = "开火！",
	Cannons2 = "自由开火！",
}

L = DBM:GetModLocalization("SE_Trash")
L:SetGeneralLocalization{
	name = "血色领地小怪"
}

L:SetOptionLocalization{
	FlightTimer = "为狮鹫飞行显示计时条",
}

L:SetMiscLocalization{
	CentralTower = "中央塔",
	Prison = "监狱",
	Cathedral = "大教堂"
}
