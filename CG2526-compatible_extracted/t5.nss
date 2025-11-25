#include "NW_I0_GENERIC"
#include "our_constants"

// Define the name of your team. This will be displayed in the game UI.
const string TEAM_NAME = "SPECIAL";

// -----------------------------------------------------------------------------
// HELPER FUNCTION: GET OBJECTIVE WAYPOINT TAG
// Determines where the character should go based on their role (class and index).
// -----------------------------------------------------------------------------
string GetObjectiveWaypointTag( object oPC )
{
    // --- 1. HOME ALTAR DEFENSE (One Wizard per Altar) ---

    // Wizard Left (Index 7) goes to the Left Home Altar (Altar 2)
    if (IsWizardLeft(oPC))
    {
        return WpClosestAltarLeft(oPC);
    }

    // Wizard Right (Index 1) goes to the Right Home Altar (Altar 1)
    if (IsWizardRight(oPC))
    {
        return WpClosestAltarRight(oPC);
    }

    // --- 2. DOUBLER CAPTURE (Master + Healer) ---
    if (IsMaster(oPC) || IsClericRight(oPC))
    {
        return WpDoubler();
    }

    // --- 3. ENEMY ALTAR ASSAULT (Fighters + Healer) ---

    // Fighters (Index 3, 5) and Cleric Left (Index 6) go for the specified enemy altar (Furthest Right).
    if (IsFighter(oPC) || IsClericLeft(oPC))
    {
        return WpFurthestAltarRight(oPC);
    }

    // Fallback: directs any unassigned unit to the center.
    return WpDoubler();
}

// -----------------------------------------------------------------------------
// CORE AI FUNCTION 1: COMBAT DECISIONS (Called when an enemy is nearby)
// -----------------------------------------------------------------------------
void T5_DetermineCombatRound( object oIntruder = OBJECT_INVALID, int nAI_Difficulty = 10 )
{
    object oPC = OBJECT_SELF;
    
    // Basic Attack Logic: If we have an intruder and are not already in combat, attack them.
    if (!GetIsFighting(oPC) && GetIsObjectValid(oIntruder))
    {
        ActionAttack(oIntruder);
        SpeakString(GetName(oPC) + " is engaging " + GetName(oIntruder));
    }

    return;
}

// -----------------------------------------------------------------------------
// CORE AI FUNCTION 2: TACTICAL MOVEMENT (Called on spawn, death, or heartbeat)
// -----------------------------------------------------------------------------
void T5_UserDefined( int Event )
{
    object oPC = OBJECT_SELF;

    // Clear all previous actions.
    // ClearAllActions(TRUE);

    // 1. Determine the target waypoint.
    string sWaypointTag = GetObjectiveWaypointTag(oPC);
    object oWaypoint = GetObjectByTag(sWaypointTag);

    // 2. DEBUG: Confirm the unit's role and target objective.
    string sDebugMessage = GetName(oPC) + " (" + GetStringLowerCase(MyColor(oPC)) + ") assigned to: " + sWaypointTag;
    ActionSpeakString(sDebugMessage);

    // 3. Command the character to move.
    if (GetIsObjectValid(oWaypoint))
    {
        // Queue the move action. It will execute after the wait.
        ActionMoveToLocation(GetLocation(oWaypoint), TRUE);
    }
    else
    {
        // DEBUG: Output if the target waypoint is invalid.
        ActionSpeakString("ERROR: Invalid Waypoint " + sWaypointTag + " for " + GetName(oPC) + ". Moving to Doubler.");
        ActionMoveToLocation(GetLocation(GetObjectByTag(WpDoubler())), TRUE);
    }

    return;
}

// -----------------------------------------------------------------------------
// CORE AI FUNCTION 3: INITIALIZATION (Called once at game start)
// -----------------------------------------------------------------------------
void T5_Initialize( string sColor )
{
    // Set the team name.
    SetTeamName( sColor, TEAM_NAME );
    PrintString(TEAM_NAME + " team is initialized as " + GetStringLowerCase(sColor));
}