#pragma semicolon 1
#include <sdkhooks> // 确保你已经安装了 SourceMod 和 SDKHooks

#define PLUGIN_VERSION "0.1"

// 存储玩家的出血状态，true 表示正在出血，false 表示未出血
new bool:g_bIsBleeding[MAXPLAYERS + 1];

public Plugin:myinfo =
{
	name = "[NMRiH] Bleeding Notification",
	author = "PLTAT",
	description = "Bleeding Notification for NMRiH",
	version = PLUGIN_VERSION,
	url = "http://pltat.github.io"
};

public OnPluginStart()
{
	decl String:game[16];
	GetGameFolderName(game, sizeof(game));
	if (strcmp(game, "nmrih", false) != 0)
	{
		SetFailState("插件仅支持NMRiH游戏!");
	}

	CreateConVar("sm_nmrih_bleeding_version", PLUGIN_VERSION, "[NMRiH] Bleeding Notification version", FCVAR_PLUGIN|FCVAR_SPONLY|FCVAR_REPLICATED|FCVAR_NOTIFY|FCVAR_DONTRECORD);
	LoadTranslations("nmrih_bleeding.phrases"); // 加载独立的语言文件

	// 注册事件钩子
	HookEvent("player_spawn", Event_PlayerSpawn);
	HookEvent("player_death", Event_PlayerDeath);

	// 启动定时器，定期检查玩家状态
	CreateTimer(0.2, Timer_CheckPlayerStatus, _, TIMER_REPEAT);
}

public OnPluginEnd()
{
    // 插件卸载时，清空所有玩家的出血状态，防止下次加载时状态异常
    for (new i = 1; i <= MAXPLAYERS; i++)
    {
        g_bIsBleeding[i] = false;
    }
}

public Action:Timer_CheckPlayerStatus(Handle:timer)
{
	for (new Client = 1; Client <= MaxClients; Client++) // 使用 MaxClients 来代替硬编码的 8
	{
		if (IsValidClient(Client)) // 检查客户端是否有效且在游戏中
		{
			// 检查玩家是否出血
			if (IsClientBleeding(Client))
			{
				// 如果玩家之前未出血，现在出血了，则发送通知
				if (!g_bIsBleeding[Client])
				{
					g_bIsBleeding[Client] = true;
					PrintToChatAll("\x01%N \x04%t", Client, "Notifi_Bleeding");
				}
			}
			else // 玩家未出血
			{
				g_bIsBleeding[Client] = false; // 确保状态为未出血
			}
		}
	}
	return Plugin_Continue;
}

public Event_PlayerSpawn(Handle:event, const String:name[], bool:dontBroadcast)
{
	new Client = GetClientOfUserId(GetEventInt(event, "userid"));
	if (IsValidClient(Client))
	{
		// 玩家重生时，重置出血状态
		g_bIsBleeding[Client] = false;
	}
}

public Action:Event_PlayerDeath(Handle:event, const String:name[], bool:dontBroadcast)
{
	new Client = GetClientOfUserId(GetEventInt(event, "userid"));
	if (IsValidClient(Client))
	{
		// 玩家死亡时，重置出血状态
		g_bIsBleeding[Client] = false;
	}
}

// 辅助函数：判断客户端是否有效并处于游戏中且存活
stock bool:IsValidClient(Client)
{
	return (Client > 0 && Client <= MaxClients && IsClientConnected(Client) && IsClientInGame(Client) && IsPlayerAlive(Client));
}

// 辅助函数：判断玩家是否出血
stock bool:IsClientBleeding(Client)
{
	// NMRiH 中出血的判断通常基于 "_bleedingOut" 属性
	// 当其值为 1 时表示正在出血
	return (GetEntProp(Client, Prop_Send, "_bleedingOut") == 1);
}

/*
在 addons/sourcemod/translations 目录下创建 nmrih_bleeding.phrases 文件，内容如下：

"Phrases"
{
	"Notifi_Bleeding"
	{
		"en"	"is bleeding!"
		"zh"	"流血了!"
	}
}
*/
