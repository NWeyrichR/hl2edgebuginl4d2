#include <sourcemod>
#include <sdktools>

#pragma semicolon 1

// Variáveis para controlar o plugin
Handle g_ConVar_Edgebug = INVALID_HANDLE;
Handle g_ConVar_Edgebug_Height = INVALID_HANDLE;

public Plugin myinfo = 
{
    name = "Silent Edge Bug (No Idle)",
    author = "AI Assistant",
    description = "Reseta dano de queda ao tocar bordas sem entrar em modo IDLE",
    version = "1.1",
    url = ""
};

public void OnPluginStart()
{
    // Cria as ConVars para você poder configurar no console do jogo
    g_ConVar_Edgebug = CreateConVar("st_edgebug", "1", "Ligar/Desligar Edge Bug (1=Ligado, 0=Desligado)", FCVAR_NOTIFY);
    g_ConVar_Edgebug_Height = CreateConVar("st_edgebug_height", "680.0", "Velocidade mínima de queda para o plugin atuar", FCVAR_NOTIFY);
}

public Action OnPlayerRunCmd(int client, int &buttons, int &impulse, float vel[3], float angles[3], int &weapon)
{
    // Se o plugin estiver desligado, não faz nada
    if (!GetConVarBool(g_ConVar_Edgebug))
        return Plugin_Continue;

    // Verifica se o jogador é válido, está vivo e no time dos sobreviventes (Time 2)
    if (client > 0 && client <= MaxClients && IsClientInGame(client) && IsPlayerAlive(client) && GetClientTeam(client) == 2)
    {
        // Verifica se ele está usando a física normal (não está de noclip ou escada)
        if (GetEntityMoveType(client) == MOVETYPE_WALK)
        {
            // Se o jogador NÃO estiver tocando o chão
            if (!(GetEntityFlags(client) & FL_ONGROUND))
            {
                static float fPlayerVel[MAXPLAYERS + 1];
                float fVelocity = GetEntPropFloat(client, Prop_Data, "m_flFallVelocity");

                // Lógica do Edge Bug:
                // Se fVelocity parar de subir (fVelocity == fPlayerVel) indica que você bateu numa borda/pixel
                if (fVelocity > 0.0 && fVelocity == fPlayerVel[client] && fVelocity > GetConVarFloat(g_ConVar_Edgebug_Height))
                {
                    // RESET DE DANO:
                    // Seta a velocidade de queda acumulada para 0 no motor do jogo.
                    // Isso anula o dano acumulado até este impacto na borda.
                    SetEntPropFloat(client, Prop_Data, "m_flFallVelocity", 0.0);
                    
                    // Resetamos nosso rastreador para evitar repetições no mesmo frame
                    fPlayerVel[client] = 0.0;
                }
                else
                {
                    fPlayerVel[client] = fVelocity;
                }
            }
            else
            {
                // Se tocou o chão normalmente, reseta o rastreador
                static float fPlayerVel[MAXPLAYERS + 1];
                fPlayerVel[client] = 0.0;
            }
        }
    }
    return Plugin_Continue;
}