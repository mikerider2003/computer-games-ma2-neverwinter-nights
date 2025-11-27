#include "NW_I0_GENERIC"
#include "our_constants"

// Define the name of your team. This will be displayed in the game UI.
const string TEAM_NAME = "SPECIAL";


// -----------------------------------------------------------------------------
// COUNT ENEMIES NEAR DOUBLER
// -----------------------------------------------------------------------------
int CountEnemiesOnDoubler(object oPC = OBJECT_SELF)
{
    object oDoubler = GetObjectByTag(WpDoubler());
    if (!GetIsObjectValid(oDoubler))
        return 0;
    
    int nEnemyCount = 0;
    string sEnemyColor = OpponentColor(oPC);
    
    if (sEnemyColor == "")
        return 0;
    
    // Check each enemy individually (no arrays in NWScript)
    object oEnemy;
    
    // Enemy Right Wizard (Index 1)
    oEnemy = GetObjectByTag("NPC_" + sEnemyColor + "_1");
    if (GetIsObjectValid(oEnemy) && GetDistanceBetween(oEnemy, oDoubler) < 3.0)
        nEnemyCount++;
    
    // Enemy Right Cleric (Index 2)
    oEnemy = GetObjectByTag("NPC_" + sEnemyColor + "_2");
    if (GetIsObjectValid(oEnemy) && GetDistanceBetween(oEnemy, oDoubler) < 3.0)
        nEnemyCount++;
    
    // Enemy Right Fighter (Index 3)
    oEnemy = GetObjectByTag("NPC_" + sEnemyColor + "_3");
    if (GetIsObjectValid(oEnemy) && GetDistanceBetween(oEnemy, oDoubler) < 3.0)
        nEnemyCount++;
    
    // Enemy Master (Index 4)
    oEnemy = GetObjectByTag("NPC_" + sEnemyColor + "_4");
    if (GetIsObjectValid(oEnemy) && GetDistanceBetween(oEnemy, oDoubler) < 3.0)
        nEnemyCount++;
    
    // Enemy Left Fighter (Index 5)
    oEnemy = GetObjectByTag("NPC_" + sEnemyColor + "_5");
    if (GetIsObjectValid(oEnemy) && GetDistanceBetween(oEnemy, oDoubler) < 3.0)
        nEnemyCount++;
    
    // Enemy Left Cleric (Index 6)
    oEnemy = GetObjectByTag("NPC_" + sEnemyColor + "_6");
    if (GetIsObjectValid(oEnemy) && GetDistanceBetween(oEnemy, oDoubler) < 3.0)
        nEnemyCount++;
    
    // Enemy Left Wizard (Index 7)
    oEnemy = GetObjectByTag("NPC_" + sEnemyColor + "_7");
    if (GetIsObjectValid(oEnemy) && GetDistanceBetween(oEnemy, oDoubler) < 3.0)
        nEnemyCount++;
    
    return nEnemyCount;
}

// -----------------------------------------------------------------------------
// TEST COUNT ENEMIES FUNCTION
// -----------------------------------------------------------------------------
void TestEnemyCount()
{
    object oPC = OBJECT_SELF;
    
    int nEnemies = CountEnemiesOnDoubler(oPC);
    string sEnemyColor = OpponentColor(oPC);
    
    SpeakString("=== ENEMY COUNT TEST ===");
    SpeakString("Enemies on doubler: " + IntToString(nEnemies));
    SpeakString("Enemy team color: " + sEnemyColor);
    SpeakString("My team color: " + MyColor(oPC));
}

// -----------------------------------------------------------------------------
// SIMPLE HEALING FUNCTION
// -----------------------------------------------------------------------------
void SimpleHealing()
{
    object oPC = OBJECT_SELF;

    // Only clerics can heal
    if (!IsCleric(oPC))
        return;

    // Check if we're injured (health level 4)
    if (GetHealth(oPC) <= 4)
    {
        // Heal ourselves
        ActionCastSpellAtObject(SPELL_CURE_LIGHT_WOUNDS, oPC); // Changed to more basic spell
        // Other possible spells: SPELL_CURE_MODERATE_WOUNDS, SPELL_CURE_SERIOUS_WOUNDS
        return;
    }

    // Look for injured teammates nearby
    object oInjuredTeammate = OBJECT_INVALID;
    float fShortestDistance = 20.0; // Maximum healing range
    int i = 1;

    object oCreature = GetNearestObjectToLocation(OBJECT_TYPE_CREATURE, GetLocation(oPC), i);
    while (GetIsObjectValid(oCreature))
    {
        // Check if it's a teammate, not ourselves, and injured
        if (SameTeam(oCreature) &&
            oCreature != oPC &&
            GetHealth(oCreature) <= 4)
        {
            float fDistance = GetDistanceToObject(oCreature);
            if (fDistance < fShortestDistance)
            {
                oInjuredTeammate = oCreature;
                fShortestDistance = fDistance;
            }
        }

        i++;
        oCreature = GetNearestObjectToLocation(OBJECT_TYPE_CREATURE, GetLocation(oPC), i);
    }

    // Heal the injured teammate if found
    if (GetIsObjectValid(oInjuredTeammate))
    {
        ActionCastSpellAtObject(SPELL_CURE_LIGHT_WOUNDS, oInjuredTeammate);
        // Other possible spells: SPELL_CURE_MODERATE_WOUNDS, SPELL_CURE_SERIOUS_WOUNDS
    }
}

// -----------------------------------------------------------------------------
// GET OBJECTIVE WAYPOINT TAG - UPDATED WITH DOUBLER DEFENSE STRATEGY
// -----------------------------------------------------------------------------
string GetObjectiveWaypointTag( object oPC )
{
    string sDoublerOwner = ClaimerOf(DOUBLER);
    string sMyColor = MyColor(oPC);
    int nEnemiesOnDoubler = CountEnemiesOnDoubler(oPC);
    
    // --- EMERGENCY: Doubler under enemy control with strong presence ---
    if (sDoublerOwner == OpponentColor(oPC) && nEnemiesOnDoubler > 2)
    {
        // Master retreats to left home altar for safety
        if (IsMaster(oPC))
        {
            SpeakString("Too many enemies at doubler! Retreating to left altar!");
            return WpClosestAltarLeft(oPC);
        }
        
        // Right cleric retreats to right home altar for defense
        if (IsClericRight(oPC))
        {
            SpeakString("Supporting home defense at right altar!");
            return WpClosestAltarRight(oPC);
        }
    }
    
    // --- NORMAL ROLE ASSIGNMENTS ---
    
    // --- 1. HOME ALTAR DEFENSE (One Wizard per Altar) ---
    if (IsWizardLeft(oPC))
        return WpClosestAltarLeft(oPC);

    if (IsWizardRight(oPC))
        return WpClosestAltarRight(oPC);

    // --- 2. DOUBLER CAPTURE (Master + Healer) ---
    if (IsMaster(oPC) || IsClericRight(oPC))
        return WpDoubler();

    // --- 3. ENEMY ALTAR ASSAULT (Fighters + Healer) ---
    if (IsFighter(oPC) || IsClericLeft(oPC))
        return WpFurthestAltarRight(oPC);

    // Fallback to center
    return WpDoubler();
}

// -----------------------------------------------------------------------------
// MOVEMENT FUNCTION - SEPARATED FOR REUSE
// -----------------------------------------------------------------------------
void ExecuteMovement()
{
    object oPC = OBJECT_SELF;

    // Don't move if we're in combat
    if (GetIsInCombat(oPC))
        return;

    // 1. Determine the target waypoint.
    string sWaypointTag = GetObjectiveWaypointTag(oPC);
    object oWaypoint = GetObjectByTag(sWaypointTag);

    // 2. Command the character to move.
    if (GetIsObjectValid(oWaypoint))
    {
        ActionMoveToLocation(GetLocation(oWaypoint), TRUE);
    }
    else
    {
        // Fallback to doubler
        ActionMoveToLocation(GetLocation(GetObjectByTag(WpDoubler())), TRUE);
    }
}

// -----------------------------------------------------------------------------
// COMBAT DECISIONS
// -----------------------------------------------------------------------------
void T5_DetermineCombatRound( object oIntruder = OBJECT_INVALID, int nAI_Difficulty = 10 )
{
    object oPC = OBJECT_SELF;

    // First priority: Healing if injured or teammate is injured
    if (IsCleric(oPC))
    {
        SimpleHealing();
    }

    // Second priority: Attack enemies
    if (!GetIsFighting(oPC) && GetIsObjectValid(oIntruder))
    {
        ActionAttack(oIntruder);
    }

    return;
}

// -----------------------------------------------------------------------------
// HEARTBEAT FUNCTION (Now includes movement)
// -----------------------------------------------------------------------------
void T5_HeartBeat()
{
    object oPC = OBJECT_SELF;

    // Healing check (only for clerics)
    if (IsCleric(oPC) && !GetIsInCombat(oPC))
    {
        SimpleHealing();
    }

    // Movement check for all characters
    ExecuteMovement();
    // TestEnemyCount();
}

// -----------------------------------------------------------------------------
// SPAWN FUNCTION - SEPARATED FOR CLARITY
// -----------------------------------------------------------------------------
void T5_Spawn()
{
    object oPC = OBJECT_SELF;

    // Debug message on spawn only (to avoid spam)
    string sWaypointTag = GetObjectiveWaypointTag(oPC);
    string sDebugMessage = GetName(oPC) + " (" + GetStringLowerCase(MyColor(oPC)) + ") assigned to: " + sWaypointTag;
    SpeakString(sDebugMessage);

    // Initial movement
    ExecuteMovement();
}

// -----------------------------------------------------------------------------
// MAIN EVENT HANDLER - FIXED VERSION
// -----------------------------------------------------------------------------
void T5_UserDefined( int Event )
{
    switch (Event)
    {
        // Every heartbeat (i.e., every six seconds).
        case EVENT_HEARTBEAT:
            T5_HeartBeat();
            break;

        // When the NPC has just been spawned.
        case EVENT_SPAWN:
            T5_Spawn();
            break;

        // Add other important events
        case EVENT_END_COMBAT_ROUND:
            // When combat ends, resume movement
            ExecuteMovement();
            break;

        case EVENT_DAMAGED:
            // If we take damage and are a cleric, consider healing
            if (IsCleric(OBJECT_SELF))
            {
                SimpleHealing();
            }
            break;
    }

    return;
}

// -----------------------------------------------------------------------------
// INITIALIZATION
// -----------------------------------------------------------------------------
void T5_Initialize( string sColor )
{
    SetTeamName( sColor, TEAM_NAME );
    PrintString(TEAM_NAME + " team is initialized as " + GetStringLowerCase(sColor));
}