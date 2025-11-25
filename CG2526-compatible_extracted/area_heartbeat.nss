#include "games_and_ai"
#include "stop_competition"

void UpdateScore( string sAltar )
{
    string sClaimer = ClaimerOf( sAltar );
    if (sClaimer == "")
        return;

    int iPoints = 1;
    string sDoubler = ClaimerOf( DOUBLER );
    if (sClaimer == sDoubler)
        iPoints = 2;

    object oAltar = GetObjectByTag( sAltar );
    if (!GetIsObjectValid( oAltar ))
        return;

    int iScore = GetLocalInt( oAltar, "SCORE_" + sClaimer );
    iScore = iScore + iPoints;
    SetLocalInt( oAltar, "SCORE_" + sClaimer, iScore );
}

void main()
{
    object oBrazier = GetObjectByTag( "BRAZIER" );
    if (!GetIsObjectValid( oBrazier ))
        return;

    if (!GetLocalInt( oBrazier, "NW_L_AMION" ))
        return;

    int iCompetitionLength = GetLocalInt( oBrazier, "COMPETITION_LENGTH" );
    if (iCompetitionLength > 0)
    {
        int iTimer = GetLocalInt( oBrazier, "TIMER" );
        iTimer += 6;
        if (iTimer >= iCompetitionLength)
        {
            StopCompetition();
            return;
        }
        SetLocalInt( oBrazier, "TIMER", iTimer );
    }

    effect eCreate = EffectVisualEffect( VFX_FNF_SUMMON_UNDEAD );
    effect eParalyze = EffectParalyze();

    int i;
    int j;
    for (i = 1; i <= 7; ++i)
    {
        for (j = 0; j < 2; ++j)
        {
            string sColor = COLOR_RED;
            if (j == 1)
                sColor = COLOR_BLUE;
            string sLowerCaseColor = GetStringLowerCase( sColor );

            object oNPC = GetObjectByTag( "NPC_" + sColor + "_" + IntToString( i ) );
            if (!GetIsObjectValid( oNPC ))
            {
                object oWP = GetObjectByTag( "WP_" + sColor + "_" + IntToString( i ) );
                if (GetIsObjectValid( oWP ))
                {
                    location oLocation = GetLocation( oWP );
                    ApplyEffectAtLocation( DURATION_TYPE_TEMPORARY, eCreate, oLocation );
                    object oNew = CreateObject( OBJECT_TYPE_CREATURE, "npc" + sLowerCaseColor + IntToString( i ), oLocation );
                    ApplyEffectToObject( DURATION_TYPE_TEMPORARY, eParalyze, oNew, 10.0 );
                }
            }
        }
    }

    UpdateScore( ALTAR_RED_1 );
    UpdateScore( ALTAR_RED_2 );
    UpdateScore( ALTAR_BLUE_1 );
    UpdateScore( ALTAR_BLUE_2 );

    string sScore = GetTeamName( COLOR_RED ) + ":" + IntToString( GetScore( COLOR_RED ) ) +
        " " + GetTeamName( COLOR_BLUE ) + ":" + IntToString( GetScore( COLOR_BLUE ) );
    AssignCommand( oBrazier, SpeakString( sScore, TALKVOLUME_SHOUT ) );

    ActivateArea(); // Activate area events for competing teams.
}
