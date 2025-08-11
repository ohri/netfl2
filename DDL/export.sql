--------------------------------------------------------
--  File created - Monday-June-30-2025   
--------------------------------------------------------
--------------------------------------------------------
--  DDL for Package BLOCKING
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE PACKAGE "NETFL"."BLOCKING" is
  function calculate_blocking_ratings( pWeekId tblWeeks.oid%TYPE ) return number;
  function reprocess_blocking_data( pSeason tblWeeks.season%TYPE, pWeek tblWeeks.weeknumber%TYPE ) return number;
--  function cache_ol_starters( pWeek tblWeeks.weeknumber%TYPE, pSeason number ) return number;
  function calc_run_bonus( pAverage number ) return number;
  function get_ol_run_rating( pTeamAverage number, pLeagueAverage number ) return number;
  function get_tefb_run_rating( pTeamAverage number, pLeagueAverage number ) return number;
  function get_pass_rating( pPassPlaysPerSack number, pLeaguePassPlaysPerSack number ) return number;
--  procedure populate_ol_starters( pWeekId tblWeeks.oid%TYPE );
--  procedure update_starter_list( pWeekid tblWeeks.oid%TYPE );
  procedure do_all_blocking_stuff( pSeason tblweeks.season%TYPE, pWeek tblWeeks.weeknumber%TYPE );
end;

/
--------------------------------------------------------
--  DDL for Package CONSTANTS
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE PACKAGE "NETFL"."CONSTANTS" is

    -- email stuff
    cMyDomain constant varchar2(200) := 'netfl.org';
    cMailHost constant varchar2(200) := '192.168.1.53';
    cMailPort constant varchar2(200) := '25';
    cReturnDraftAddress constant varchar2(200) := 'draft@netfl.org';
    cReturnTradesAddress constant varchar2(200) := 'trades@netfl.org';
    cReturnLineupAddress constant varchar2(200) := 'lineups@netfl.org';
    cReturnDraftName constant varchar2(200) := 'NetFL Draft Center';
    cReturnTradesName constant varchar2(200) := 'NetFL Trade Center';
    cReturnLineupName constant varchar2(200) := 'NetFL Lineup Submission';
    cLeagueAddress constant varchar2(200) := 'netfl@googlegroups.com';

    -- misc
    cNewLine constant varchar2(1) := chr(10); -- '\n'
    cRetiredId constant number := 32;

    cSelectedBySystem constant varchar2( 100 ) := 'system via draft list';

end;

/
--------------------------------------------------------
--  DDL for Package CONST_FUNCS
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE PACKAGE "NETFL"."CONST_FUNCS" as

  function is_blocking_sp( pPosition tblPositions.position%TYPE ) return number;
  function is_ol( pPosition tblPositions.position%TYPE ) return number;
  function is_retired( pRealTeamId tblRealTeams.oid%TYPE ) return number;

  c_DefaultLeagueId constant tblLeagues.oid%TYPE := 1;
end;

/
--------------------------------------------------------
--  DDL for Package DRAFT
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE PACKAGE "NETFL"."DRAFT" as
  procedure draft_webhook( pContent varchar2 );
  function fetch_all_picks( pSeason tblDraftPicks.PickYear%TYPE, pPicks out basic_types.curvar_type ) return number;
  function fetch_picks_by_round( pSeason tblDraftPicks.PickYear%TYPE, pRound tblDraftPicks.PickRound%TYPE, pPicks out basic_types.curvar_type ) return number;
  function get_draft_status return number;
  function set_draft_Status( pIsOpen number ) return number;
  function fetch_picks_by_team( pSeason tblDraftPicks.PickYear%TYPE, pTeamId tblTeams.oid%TYPE, pPicks out basic_types.curvar_type ) return number;
  function fetch_draft_pick_info( pPickId tblDraftPicks.oid%TYPE, pPicks out basic_Types.curvar_Type ) return number;
  function draft_player( pPickId tblDraftPicks.oid%TYPE, pPlayerId tblPlayers.oid%TYPE, pComment varchar2 := null, pWhoDunnit varchar2 := constants.cSelectedBySystem ) return number;
  function fetch_next_pick( pSeason tblDraftPicks.PickYear%TYPE, pRound tblDraftPicks.PickRound%TYPE, pPosition tblDraftPicks.Position%TYPE, pPicks out basic_types.curvar_type ) return number;
  function undo_pick( pRound tblDraftPicks.pickround%TYPE, pPosition tblDraftPicks.position%TYPE, pSeason tblDraftPicks.pickyear%TYPE ) return number;
  function has_pick_been_made( pPickId tblDraftPicks.oid%TYPE ) return number;
  function is_player_available( pPlayerId tblPlayers.oid%TYPE ) return number;
  function get_next_round( pRound tblDraftPicks.pickround%TYPE, pSeason tblDraftPicks.pickyear%TYPE ) return number;
  function get_previous_round( pRound tblDraftPicks.pickround%TYPE, pSeason tblDraftPicks.pickyear%TYPE ) return number;
  function move_pick( pPickId tblDraftPicks.oid%TYPE, pNewTeamId tblTeams.oid%TYPE ) return number;
  function populate_draft_season( pSeason tblDraftPicks.PickYear%TYPE ) return number;
  function fetch_draft_seasons( pSeasons out basic_types.curvar_type ) return number;
  procedure set_draft_positions( pSeason tblDraftPicks.PickYear%TYPE );
  function add_supp_pick( pSuppRound float, pPosition number, pTeam varchar2, pSeason number ) return number;
  procedure set_times_for_round( pSeason number, pRound number, pStartTime date, pInterval number );
  procedure set_times_for_supps( pSeason number, pStartTime date);  
  procedure send_pick_mail( pPickId tblDraftPicks.oid%TYPE, pWhoDunnit varchar2, pComment varchar2 );
  function fetch_all_rounds( pSeason tblDraftPicks.PickYear%TYPE, pRounds out basic_types.curvar_type ) return number;
  function get_current_round( pSeason tblDraftPicks.PickYear%TYPE ) return number;
  function set_pick_rating( pPickId tblDraftPicks.oid%TYPE, pRating tblPickRatings.rating%TYPE, pUsername varchar2 ) return number;
  function fetch_my_ratings( pSeason tblDraftPicks.PickYear%TYPE, 
                             pRound tblDraftPicks.PickRound%TYPE,
                             pUsername varchar2,
                             pRatings out basic_types.curvar_type ) return number;
  procedure fetch_pretty_team_picks( pTeamId tbldraftpicks.owningteamid%TYPE,
                                     pRatings out basic_types.curvar_type );
end;

/
--------------------------------------------------------
--  DDL for Package DRAFT_LIST
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE PACKAGE "NETFL"."DRAFT_LIST" is

  function validate_list_deletion( pListId tblDraftLists.oid%TYPe, pTeamId tblDraftLists.teamid%TYPE )
      return number;
  procedure delete_draft_list( pListId tblDraftLists.oid%TYPE );
  
  procedure save_list_contents( 
      pTeamId tblTeams.oid%TYPE,
      pListId tblDraftLists.oid%TYPE, 
      pListName tblDraftLists.listname%TYPE, 
      pPlayerIds number_table );

  procedure execute_draft_list( pPickId tblDraftPicks.oid%TYPE );
      
  procedure fetch_draft_lists( pTeamId tblTeams.oid%TYPE, pLists out sys_refcursor );
      
  procedure fetch_draft_list_contents( 
      pDraftListId tblDraftLists.oid%TYPE, 
      pListContents out sys_refcursor );
      
  function get_list_name( pDraftListId tblDraftLists.oid%TYPE )
      return varchar2;
      
  function validate_list_assignment(
      pListId tblDraftLists.oid%TYPE, 
      pPickId tblDraftPicks.oid%TYPE,
      pTeamId tblDraftLists.teamid%TYPE )
      return number;

  procedure set_pick_list_assignment( 
      pDraftListId tblDraftLists.oid%TYPE, 
      pDraftPickId tblDraftPicks.oid%TYPE );
      
  procedure try_to_pick;
  procedure start_draft_job;
  procedure stop_draft_job;

end;

/
--------------------------------------------------------
--  DDL for Package ERRNUMS
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE PACKAGE "NETFL"."ERRNUMS" as
--------------------------------------------------------------------------------
-- Package: ErrNums
--
-- Description: This package contains all the user defined error numbers as well
--              as the exceptions made from those numbers.
--
-- Modified: 03/16/04 DPC Created
--------------------------------------------------------------------------------

--------------------------------------------------------------------------------
-- Base cases: Reuse base cases.
--             Apparently, if you want to manually raise a "NO_DATA_FOUND" or
--             a "TOO_MANY_ROWS", you have to define your own.  These are the
--             correct numbers gotten from sys.standard.  If we go with the
--             method of covering all non-20k messages, we'll switch these to
--             our own numbers.
--------------------------------------------------------------------------------
no_data_found constant number := 100;
no_data_found_error EXCEPTION;
PRAGMA EXCEPTION_INIT( no_data_found_error, 100 );

too_many_rows constant number := -1422;
too_many_rows_error EXCEPTION;
PRAGMA EXCEPTION_INIT( too_many_rows_error, -1422 );

--------------------------------------------------------------------------------
-- Failed errors: These are base cases for failure.
--------------------------------------------------------------------------------
create_failed constant number := -20010;
create_failed_error EXCEPTION;
PRAGMA EXCEPTION_INIT( create_failed_error, -20010 );

update_failed constant number := -20011;
update_failed_error EXCEPTION;
PRAGMA EXCEPTION_INIT( update_failed_error, -20011 );

delete_failed constant number := -20012;
delete_failed_error EXCEPTION;
PRAGMA EXCEPTION_INIT( delete_failed_error, -20012 );

--------------------------------------------------------------------------------
-- Data errors: The part already exists within the system.
--------------------------------------------------------------------------------
data_too_long constant number := -20020;
data_too_long_error EXCEPTION;
PRAGMA EXCEPTION_INIT( data_too_long_error, -20020 );

data_too_short constant number := -20021;
data_too_short_error EXCEPTION;
PRAGMA EXCEPTION_INIT( data_too_short_error, -20021 );

--------------------------------------------------------------------------------
-- part_exists: The part already exists within the system.
--------------------------------------------------------------------------------
part_exists constant number := -20030;
part_exists_error EXCEPTION;
PRAGMA EXCEPTION_INIT( part_exists_error, -20030 );

end;

/
--------------------------------------------------------
--  DDL for Package EXCEPTIONS
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE PACKAGE "NETFL"."EXCEPTIONS" as
--------------------------------------------------------------------------------
-- Package: exceptions
--
-- Description: This package contains all the user defined error numbers as well
--              as the exceptions made from those numbers.  These error numbers
--              are raised to the UI level along with an error message that can
--              be displayed for the system user.
--
-- Modified: 03/16/04 DPC Created
--------------------------------------------------------------------------------

--------------------------------------------------------------------------------
-- Base cases: Reuse base cases.
-- Notes: Apparently, if you want to manually raise a "NO_DATA_FOUND" or a
--        "TOO_MANY_ROWS", you have to define your own since you can't call
--        raise_apprication_error() with anything other then a number in the
--        20000-20999 range.
--------------------------------------------------------------------------------
unknown constant number := -20000;
unknown_error EXCEPTION;
PRAGMA EXCEPTION_INIT( unknown_error, -20000 );

no_data_found constant number := -20001;
no_data_found_error EXCEPTION;
PRAGMA EXCEPTION_INIT( no_data_found_error, -20001 );

too_many_rows constant number := -20002;
too_many_rows_error EXCEPTION;
PRAGMA EXCEPTION_INIT( too_many_rows_error, -20002 );

--------------------------------------------------------------------------------
-- Failed errors: These exception are base cases for general types of failures.
--------------------------------------------------------------------------------
create_failed constant number := -20010;
create_failed_error EXCEPTION;
PRAGMA EXCEPTION_INIT( create_failed_error, -20010 );

update_failed constant number := -20011;
update_failed_error EXCEPTION;
PRAGMA EXCEPTION_INIT( update_failed_error, -20011 );

delete_failed constant number := -20012;
delete_failed_error EXCEPTION;
PRAGMA EXCEPTION_INIT( delete_failed_error, -20012 );

--------------------------------------------------------------------------------
-- Data errors: Data validation errors.
--------------------------------------------------------------------------------
data_wrong_type constant number := -20020;
data_wrong_type_error EXCEPTION;
PRAGMA EXCEPTION_INIT( data_wrong_type_error, -20020 );

data_wrong_size constant number := -20021;
data_wrong_size_error EXCEPTION;
PRAGMA EXCEPTION_INIT( data_wrong_size_error, -20021 );

data_too_long constant number := -20022;
data_too_long_error EXCEPTION;
PRAGMA EXCEPTION_INIT( data_too_long_error, -20022 );

data_too_short constant number := -20023;
data_too_short_error EXCEPTION;
PRAGMA EXCEPTION_INIT( data_too_short_error, -20023 );

data_too_large constant number := -20024;
data_too_large_error EXCEPTION;
PRAGMA EXCEPTION_INIT( data_too_large_error, -20024 );

data_too_small constant number := -20025;
data_too_small_error EXCEPTION;
PRAGMA EXCEPTION_INIT( data_too_small_error, -20025 );

data_less_than constant number := -20026;
data_less_than_error EXCEPTION;
PRAGMA EXCEPTION_INIT( data_less_than_error, -20026 );

data_greater_than constant number := -20027;
data_greater_than_error EXCEPTION;
PRAGMA EXCEPTION_INIT( data_greater_than_error, -20027 );

data_not_initialized constant number := -20028;
data_not_initialized_error EXCEPTION;
PRAGMA EXCEPTION_INIT( data_not_initialized_error, -20028 );

data_not_valid constant number := -20029;
data_not_valid_error EXCEPTION;
PRAGMA EXCEPTION_INIT( data_not_valid_error, -20029 );

--------------------------------------------------------------------------------
-- Failed Permission: They user doesn't have permission to see these items.
--------------------------------------------------------------------------------
perm_fail_unspecified constant number := -20106;
perm_fail_unspecified_error EXCEPTION;
PRAGMA EXCEPTION_INIT( perm_fail_unspecified_error, -20106 );

end;

/
--------------------------------------------------------
--  DDL for Package FA
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE PACKAGE "NETFL"."FA" as
  
  -- free agent transaction item types
  c_SignPlayer constant number := 1;
  c_CutPlayer constant number := 2;
  c_IRPlayer constant number := 3;
  c_PUPPlayer constant number := 4;
  c_ActivatePlayer constant number := 5;
  
  function constant_signplayer return number;
  function constant_cutplayer  return number;
  function constant_irplayer   return number;
  function constant_pupplayer  return number;
  function constant_activateplayer return number;

  c_ResultUnknown constant number := null;
  c_ResultNotExecuted constant number := 0;
  c_ResultActivated constant number := 1;
  c_ResultPUPed constant number := 2;
  c_ResultPUPLimitReached constant number := 3;
  c_ResultPUPNoRoom constant number := 4;
  c_ResultIRed constant number := 5;
  c_ResultSigned constant number := 6;
  c_ResultCutForActivation constant number := 7;
  c_ResultCutForSigning constant number := 7;
  c_ResultNotActivatedNoRoom constant number := 8;
  c_ResultCut constant number := 9;
  c_ResultNotSignedNotAvailable constant number := 10;
  c_ResultNotSignedNoRoom constant number := 11;
  
  function get_fa_status return number;
  function set_fa_Status( pIsOpen number ) return number;
  
  procedure fetch_team_transactions( pTeamId tblTeams.oid%TYPE, pTransactions out basic_types.curvar_type );
--  function fetch_team_transactions( pTeamId tblTeams.oid%TYPE, pTransactions out basic_types.curvar_type ) return number;
  function fetch_transaction_items( pTransactionId tblFAs.oid%TYPE, pTransactionType number, pTransactionItems out basic_types.curvar_type ) return number;
  function get_next_ordernum( pTransactionID tblFAs.oid%TYPE, pTransactionType number ) return number;
  
  function set_number_to_sign( pTransactionId tblFAs.oid%TYPE, pNum number ) return number;
  function get_number_to_sign( pTransactionId tblFAs.oid%TYPE ) return number;
  function set_number_to_cut( pTransactionId tblFAs.oid%TYPE, pNum number ) return number;
  function get_number_to_cut( pTransactionId tblFAs.oid%TYPE ) return number;

  function update_fa_items( pTransactionId tblFAs.oid%TYPE, pOids varchar2, pTransactionType number ) return number;
  
  function process_transactions( pCutOff date ) return number;
  
  function fetch_potential_activations( pTransactionId tblFAs.oid%TYPE, pTeamId tblTeams.oid%TYPE, pActivations out basic_types.curvar_type ) return number;
  
  function get_num_pending_moves( pTeamId tblTeams.oid%TYPE ) return number;
end;

/
--------------------------------------------------------
--  DDL for Package LINEUP
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE PACKAGE "NETFL"."LINEUP" as
  function set_starter_status(pPlayerID in tblPlayers.oid%TYPE, pStatus in varchar2) return number;
  function get_lineup_status return number;
  function get_lineup_statistics( pTeamId tblLineups.TeamId%TYPE, pGameId tblLineups.GameId%TYPE) return varchar2;
  function set_lineup_status( pIsOpen number ) return number;
  function set_lineup_player_status(pLineupId in tblLineups.oid%TYPE, pStatus in varchar2) return number;
  function set_lineup_ishb(pLineupId in tblLineups.oid%TYPE, pisHB in number) return number;
  function fetch_lineup_byteam_and_game(pTeamId in tblTeams.oid%TYPE, pGameId in tblGames.oid%TYPE, pPlayers out basic_types.curvar_type) return number;
  function fetch_lineups_byweek(pWeekId in tblWeeks.oid%TYPE, pSeason in number, pPlayers out basic_types.curvar_type) return number;
  function delete_bad_lineup_recs( pGameId tblGames.oid%TYPE, pTeamId tblTeams.oid%TYPE ) return number;
  function add_missing_lineup_recs( pGameId tblGames.oid%TYPE, pTeamId tblTeams.oid%TYPE ) return number;
  function fetch_lineup_bytmgame(pTeamId in tblTeams.oid%TYPE, pGameId in tblGames.oid%TYPE, pPlayers out basic_types.curvar_type) return number;
  function can_change_lineup_for_player( pPlayerid in tblPlayers.oid%TYPE, pWeekId in tblNFLGames.WeekId%TYPE) return number;
  function get_nfl_opponent( pWeekId tblWeeks.oid%TYPE, pTeamId tblRealTeams.oid%TYPE ) return varchar2;
end;

/
--------------------------------------------------------
--  DDL for Package LOG
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE PACKAGE "NETFL"."LOG" as
  function fetch_logs(pLogs out basic_types.curvar_type) return number;
  function fetch_logs_bysubmitter(pSubmitter in tblLogEntries.submitter%TYPE, pLogs out basic_types.curvar_type) return number;
  function fetch_logs_bydescription(pDesc in tblLogEntries.description%TYPE, pLogs out basic_types.curvar_type) return number;
  function fetch_logs_bydaterange(pStartDate in tblLogEntries.whenoccured%TYPE, pEndDate in tblLogEntries.whenoccured%TYPE, pLogs out basic_types.curvar_type) return number;
end;

/
--------------------------------------------------------
--  DDL for Package MAIL
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE PACKAGE "NETFL"."MAIL" is

    procedure send(
        pRecipients varchar2,
        pSubject varchar2,
        pBody varchar2,
        pSender varchar2 );

end;

/
--------------------------------------------------------
--  DDL for Package NEWS
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE PACKAGE "NETFL"."NEWS" as
  function fetch_news(pNews out basic_types.curvar_type) return number;
  function fetch_latest_news(pNews out basic_types.curvar_type) return number;
end;

/
--------------------------------------------------------
--  DDL for Package ONEOFFS
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE PACKAGE "NETFL"."ONEOFFS" is

-- ATTENTION!
-- Don't run these without a good reason ... as the name implies,
-- they were to be run once, but are colllected here just in case
-- and to reflect on the beautiful pl/sql we write for this site...

procedure pop_player_history_w_trades;
procedure pop_player_history_w_draft;
procedure pop_player_history_w_protects;

end;

/
--------------------------------------------------------
--  DDL for Package OWNER
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE PACKAGE "NETFL"."OWNER" as
  function fetch_owners(pOwners out basic_types.curvar_type) return number;
  function fetch_owner_byid(pOwnerId in tblOwners.oid%TYPE, pOwners out basic_types.curvar_type) return number;
  function fetch_owner_byuserid(pUsername in tblSecurity.username%TYPE, pOwners out basic_types.curvar_type) return number;
  function fetch_owners_byteam(pTeamId in tblTeams.oid%TYPE, pOwners out basic_types.curvar_type) return number;
  function fetch_team_byuserid(pUsername in tblSecurity.username%TYPE, pTeam out basic_types.curvar_type) return number;
end;

/
--------------------------------------------------------
--  DDL for Package PICKEM
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE PACKAGE "NETFL"."PICKEM" as  
  procedure set_pickem_tiebreaker( pWeekId tblWeeks.oid%TYPE );
  procedure generate_netfl_pickem;   
  procedure generate_nfl_pickem;   
  procedure fetch_pickem_by_week(pType in tblPickemTypes.Name%type, pWeekID in tblPickemGames.WeekId%TYPE, pGames out basic_types.curvar_type);
  procedure fetch_entries_for_team(pType in tblPickemTypes.Name%type, pTeamId in tblPickemEntries.TeamID%type, pWeekID in tblPickemGames.WeekId%TYPE, pGames out basic_types.curvar_type);
  procedure fetch_weekly_winners(pType tblPickemTypes.Name%type, pSeason in tblgames.Season%Type, pResults out basic_types.curvar_type);  
  procedure fetch_summary(pType tblPickemTypes.Name%type, pSeason in tblgames.Season%Type, pResults out basic_types.curvar_type);
  function cannot_update_pickem(pWeekID in tblNFLGames.WeekId%TYPE) return number;  
  procedure set_pickem_for_team(pTeamId in tblPickemEntries.TeamID%type, pGameID in tblPickemGames.oid%TYPE, pSelection in tblPickemEntries.selection%TYPE, pTiebreaker in tblPickemEntries.tiebreaker%TYPE);
  procedure set_nfl_score(pSeason in tblWeeks.Season%type, pWeek in tblWeeks.WeekNumber%type, pVisitorScore in tblNFLGames.VisitorScore%type, pVisitingTeam in tblRealTeams.TeamName%type, pHomeScore in tblNFLGames.HomeScore%type, pHomeTeam in tblRealTeams.TeamName%type);
end;

/
--------------------------------------------------------
--  DDL for Package PLAYER
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE PACKAGE "NETFL"."PLAYER" as
  function fetch_player_byid(pPlayerId in tblPlayers.oid%TYPE, pPlayer out sys_refcursor) return number;
  function fetch_players_byteam(pTeamID in tblTeams.oid%TYPE, pPlayers out sys_refcursor) return number;
  procedure fetch_players_byrealteam(pRealTeamID in tblRealTeams.oid%TYPE, pPlayers out sys_refcursor);
  function fetch_players(pPlayers out sys_refcursor) return number;
  function fetch_players_no_ol(pPlayers out sys_refcursor) return number;
  function fetch_players_by_position(pPosition in varchar2, pPlayers out sys_refcursor) return number;
  function fetch_available_players_bypos(pPosition in varchar2, pPlayers out sys_refcursor) return number;
  function fetch_avail_players_byposid(pPositionId tblPositions.oid%TYPE, pPlayers out sys_refcursor) return number;
  function fetch_avail_players_bylastname( pLastName tblPlayers.LastName%TYPE, pPlayers out sys_refcursor) 
    return number;
  function fetch_nonstartingol_byteam(pTeamId in tblTeams.oid%TYPE, pPlayers out sys_refcursor) return number;
  function search_players(pSearch in varchar2, pPlayers out sys_refcursor) return number;
  function fetch_ol_starters(pPlayers out sys_refcursor) return number;
  function fetch_tefb_starters(pPlayers out sys_refcursor) return number;
  function fetch_eligible_ol(pPlayers out sys_refcursor) return number;
  function fetch_eligible_tefb(pPlayers out sys_refcursor) return number;
  function sign_player(pPlayerId in tblPlayers.oid%TYPE, pTeamId in tblTeams.oid%TYPE) return number;
  function waive_player( pPlayerId tblPlayers.oid%TYPE ) return number;
  function transfer_player( pPlayerId tblPlayers.oid%TYPE, pTeamId tblTeams.oid%TYPE ) return number;
  function add_player( pTeam varchar2, pFirstName varchar2, pLastName varchar2, pPosition varchar2 ) return number;
  function add_player2( pRealTeamId tblRealTeams.oid%TYPE, pTeamId tblTeams.oid%TYPE, pFirstName varchar2, pLastName varchar2, pPositionId tblPositions.oid%TYPE, pGSISID tblPlayers.gsis%TYPE ) return number;
  function get_weekly_score(pPlayerId in tblPerformances.PlayerId%TYPE, pWeek in tblWeeks.Week%TYPE) return number; 
  function get_probowl_info(pPlayerId in tblPerformances.PlayerId%TYPE) return number;
  function get_record_info(pPlayerId in tblPerformances.PlayerId%TYPE) return number;
  function fetch_available_players( pPlayers out sys_refcursor ) return number;
  procedure fetch_avail_players_byposarea( pPositionArea in varchar2, pPlayers out sys_refcursor );
  procedure fetch_retired_players( pPlayers out sys_refcursor );
  function get_pretty_player_by_id( pPlayerId in tblPlayers.oid%TYPE ) return varchar;
  procedure fetch_history( pPlayerId in tblPlayers.oid%TYPE, pHistory out sys_refcursor );
  
  function get_avail_multipurpose_slots( pTeamId tblTeams.oid%TYPE ) return number;
  function get_player_by_gamebook(pRealTeamId in tblPlayers.RealTeamId%TYPE, pLastName in tblPlayers.LastName%TYPE, pFirstName in varchar2) return number;
  function get_st_bypos_teamname(pPositionId in tblPlayers.PositionId%TYPE, pTeamName in tblRealTeams.TeamName%TYPE) return number;
  procedure clear_injuries;
  procedure set_injury_status(pTeamAbbreviation in tblRealTeams.TeamAbbreviation%TYPE, 
                              pName in varchar2,  
                              pInjuryStatus in tblPlayers.InjuryStatus%TYPE,
                              pPracticeStatus in tblPlayers.PracticeStatus%TYPE,
                              pInjury in tblPlayers.Injury%TYPE); 
  procedure fetch_playerinfo_byteam(pTeamID in mvw_playerinfo.oid%TYPE, pPlayers out sys_refcursor); 
  function get_roster_json(pTeamId in tblTeams.oid%TYPE, firstRecord in number) return clob;
  procedure get_roster_byteam(pTeamId in tblTeams.oid%TYPE, firstRecord in number, pPlayers out sys_refcursor);
  function search_for_playerid( pFirst tblPlayers.firstname%TYPE,
						   pLast tblPlayers.lastname%TYPE, 
						   pTeamAbbrev tblRealTeams.TeamAbbreviation%TYPE )return number;
  procedure jersey_update( pOid tblplayers.oid%TYPE, pJersey tblplayers.jerseynumber%TYPE, 
	pNFLURL tblplayers.nflurl%TYPE );
  function get_st_playerid( pOD char, pTeamId tblPlayers.realteamid%TYPE ) return number;
  procedure merge_players( pFromPlayerOid tblPlayers.oid%TYPE, pToPlayerOid tblPlayers.oid%TYPE );
end;

/
--------------------------------------------------------
--  DDL for Package POSITION
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE PACKAGE "NETFL"."POSITION" as
  function fetch_positions( pPositions out basic_types.curvar_type) return number;
  function fetch_positions_functional( pPositions out basic_types.curvar_type) return number;
  function fetch_offensive_formations( pFormations out basic_types.curvar_type) return number;
  function fetch_defensive_formations( pFormations out basic_types.curvar_type) return number;
  function set_team_formations( pOffensiveFormationId tblFormations.oid%TYPE, pDefensiveFormationId tblFormations.oid%TYPE, pTeamId tblTeams.oid%TYPE ) return number;
  function get_team_formations( pOffensiveFormationId out tblFormations.oid%TYPE, pDefensiveFormationId out tblFormations.oid%TYPE, pTeamId tblTeams.oid%TYPE ) return number;
  procedure set_alt_offense( pFormationId tblFormations.oid%TYPE, pTeamId tblTeams.oid%TYPE );
  procedure set_alt_defense( pFormationId tblFormations.oid%TYPE, pTeamId tblTeams.oid%TYPE );
end;

/
--------------------------------------------------------
--  DDL for Package PROTECTED
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE PACKAGE "NETFL"."PROTECTED" as
  function set_protected_list( pProtectedList varchar2 ) return number;
  function add_protected_player( pPlayerId tblPlayers.oid%TYPE, pTeamId tblTeams.oid%TYPE, pSeason tblProtectedPlayers.season%TYPE ) return number;
  function fetch_protection_info( pTeamId tblTeams.oid%TYPE, pProtectionInfo out basic_types.curvar_type ) return number;
  function execute_protected_lists( pSeason number ) return number;
  procedure process_lists ( pSeason tblProtectedPlayers.season%TYPE );
end;

/
--------------------------------------------------------
--  DDL for Package ROSTER_LIMITS
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE PACKAGE "NETFL"."ROSTER_LIMITS" as

  c_RosterLimit constant number := 60;

  c_PUPMinimum constant number := 6;
  c_PUPLimit constant number := 2;
  
  c_ReservedSlotsQB constant number := 6;
  c_ReservedSlotsOL constant number := 8;
  c_ReservedSlotsST constant number := 6;

  c_MaxPerSpecialTeams constant number := 2;

  c_ReservedSlots constant number := c_ReservedSlotsQB + c_ReservedSlotsOL + c_ReservedSlotsST;
  c_MaxMultiPurposeSlots constant number := c_RosterLimit - c_ReservedSlots;

  function get_avail_multipurpose_slots( pTeamId tblTeams.oid%TYPE ) return number;
  
  function is_roster_valid( pTeamId tblTeams.oid%TYPE, pIsRegSeason boolean := true ) return number;
  function get_total_active_players( pTeamId tblTeams.oid%TYPE ) return number;
  function get_distinct_qb_teams( pTeamId tblTeams.oid%TYPE ) return number;
  function get_max_st( pTeamId tblTeams.oid%TYPE ) return number;
  function get_num_on_pup( pTeamId tblTeams.oid%TYPE ) return number;

end;

/
--------------------------------------------------------
--  DDL for Package SCHEDULE
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE PACKAGE "NETFL"."SCHEDULE" as

  function fetch_game(pSeason in tblWeeks.season%TYPE, pTeamID in tblTeams.oid%TYPE, pWeek in vwGames.week%TYPE, pGames out basic_types.curvar_type) return number;
  function fetch_games_byseason(pSeason in tblWeeks.season%TYPE, pGames out basic_types.curvar_type) return number;

  function fetch_games_byweek(pWeek in vwGames.weeknumber%TYPE, pSeason in tblWeeks.season%TYPE, pGames out basic_types.curvar_type) return number;

  function fetch_games_byteam(pTeamID in tblTeams.oid%TYPE, pSeason in tblWeeks.season%TYPE, pGames out basic_types.curvar_type) return number;

  function fetch_game_byid(pGameID in tblGames.oid%TYPE, pGames out basic_types.curvar_type) return number;

  function fetch_current_week(pWeek out basic_types.curvar_type) return number; 
  function get_current_week return number;
  function get_current_weekid return number;

  function fetch_week_byseason_week(pSeason in tblWeeks.season%TYPE, pWeekIn in tblWeeks.weeknumber%TYPE) return number; 
  procedure fetch_weeks_byseason(pSeason in tblWeeks.season%type, pWeeks out basic_types.curvar_type);
  procedure fetch_standard_weeks( pWeeks out basic_types.curvar_type );
  
  function fetch_current_standings(pStandings out basic_types.curvar_type) return number; 
  function fetch_standings(pSeason number, pStandings out basic_types.curvar_type) return number; 

  function fetch_current_power_rankings(pPowerRankings out basic_types.curvar_type) return number; 
  function fetch_power_rankings(pSeason number, pPowerRankings out basic_types.curvar_type) return number; 

  function fetch_seasons(pSeasons out basic_types.curvar_type) return number; 

  function get_current_season return number;

  function get_draft_season return number;
  
  function get_stat_season return number;

  function get_sos( pTeamId tblTeams.oid%TYPE, pSeason number ) return varchar;
  function get_sos_points( pTeamId tblTeams.oid%TYPE, pSeason number ) return number;
  function is_inseason( pSeason tblWeeks.season%TYPE ) return number;
  
  function get_opponent( pGameId tblGames.oid%TYPE, pTeamId tblTeams.oid%TYPE ) return varchar;
  procedure division_a_vs_b( pWeekId tblWeeks.oid%TYPE, pHost number, pVisitor number);
  procedure conference_a_vs_b( pWeekId tblWeeks.oid%TYPE, pA number, pB number);
  procedure interconference; 
  procedure generate_netfl_schedule;                                   
  
  procedure create_nfl_game( 
      pWeek TBLWEEKS.WEEKNUMBER%TYPE, 
      pSeason TBLWEEKS.SEASON%TYPE, 
      pHomeTeamId tblNFLGames.HomeTeamId%TYPE,
  		pVisitingTeamId tblNFLGames.VisitingTeamId%TYPE, 
      pKickoffTime varchar2 );
  		  
  procedure fetch_record_versus( pTeamId tblTeams.oid%TYPE, pRegularSeason number, pRecord out basic_types.curvar_type );
  function fetch_team_record( pTeamId in tblTeams.oid%TYPE, pSeason in number, pRecord out basic_types.curvar_type ) return number;

  procedure create_netfl_schedule( pSeason tblWeeks.Season%TYPE, pStartWeek tblWeeks.oid%TYPE );

  function get_last_weekid
    return tblWeeks.oid%TYPE;

end;

/
--------------------------------------------------------
--  DDL for Package SCORING
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE PACKAGE "NETFL"."SCORING" is
  procedure do_final_scoring( pWeekId tblWeeks.oid%TYPE );
  procedure do_interim_scoring( pWeekId tblWeeks.oid%TYPE );
  procedure fetch_stattypes( pStatTypes out sys_refcursor );
  procedure process_scores( pWeekId tblRawStats.WeekId%TYPE);
  function calc_offensive_bonus( pWeekId tblRawStats.WeekId%TYPE, pPlayerId tblRawStats.PlayerId%TYPE) return number;
  function calc_defensive_bonus( pWeekId tblRawStats.WeekId%TYPE, pPlayerId tblRawStats.PlayerId%TYPE) return number;
  function calc_st_bonus( pWeekId tblRawStats.WeekId%TYPE, pPlayerId tblRawStats.PlayerId%TYPE) return number;
  function calc_ost_score( pWeekId tblRawStats.WeekId%TYPE, pPlayerId tblRawStats.PlayerId%TYPE) return number;
  function calc_dst_score( pWeekId tblRawStats.WeekId%TYPE, pPlayerId tblRawStats.PlayerId%TYPE, pRealTeamId tblRawStats.RealTeamId%TYPE) return number;
  procedure add_raw_stats( pPlayerId tblRawStats.PlayerId%TYPE, pRealTeamId tblRawStats.RealTeamId%TYPE, pOpponent tblRawStats.OpponentId%TYPE, pWeekId tblRawStats.WeekId%TYPE, pStatId tblRawStatEntries.StatId%TYPE, pValue tblRawStatEntries.Value%TYPE);
  procedure add_blocking_stats( pRealTeamId tblBlockingPerformances.RealTeamId%TYPE,
                                pWeekId tblBlockingPerformances.WeekId%TYPE,
                                pTotalCarries tblBlockingPerformances.TotalCarries%TYPE,
                                pTotalRushYards tblBlockingPerformances.TotalRushYards%TYPE,
                                pCarriesMiddle tblBlockingPerformances.CarriesMiddle%TYPE,
                                pYardsMiddle tblBlockingPerformances.YardsMiddle%TYPE,
                                pCarriesLeft tblBlockingPerformances.CarriesLeft%TYPE,
                                pYardsLeft tblBlockingPerformances.YardsLeft%TYPE,
                                pCarriesRight tblBlockingPerformances.CarriesRight%TYPE,
                                pYardsRight tblBlockingPerformances.YardsRight%TYPE,
                                pPassAttempts tblBlockingPerformances.PassAttempts%TYPE,
                                pSacksAllowed tblBlockingPerformances.SacksAllowed%TYPE,
                                pPassYards tblBlockingPerformances.PassYards%TYPE,
                                pRushTDS tblBlockingPerformances.RushTDS%TYPE);
  procedure purge_fgs( pPlayerId tblRawStats.PlayerId%TYPE, pWeekId tblRawStats.WeekId%TYPE );
  procedure add_raw_stat_by_gamebook(pRealTeamId in tblPlayers.RealTeamId%TYPE, pLastName in tblPlayers.LastName%TYPE, pFirstName in varchar2, pOpponent tblRawStats.OpponentId%TYPE, pWeekId tblRawStats.WeekId%TYPE);
  procedure update_ol_starter(pRealTeamId in tblPlayers.RealTeamId%TYPE, pStarter in tblPlayers.Starter%type, pLastName in tblPlayers.LastName%TYPE, pFirstName in varchar2);
  procedure add_statsinc_player(pPlayerId in tblStatsINCPlayers.PlayerId%TYPE, pStatsIncId in tblStatsINCPlayers.StatsIncId%TYPE);
  procedure add_sacksallowed_data(pStatsIncId in tblStatsINCPlayers.StatsIncId%TYPE, 
                                  pSeason in tblWeeks.Season%TYPE, 
                                  pWeek in tblWeeks.WeekNumber%TYPE, 
                                  pYTDSA in tblOLStats.YTDSacksAllowed%TYPE, 
                                  pYTDFS in tblOLStats.YTDFalseStarts%TYPE, 
                                  pYTDH in tblOLStats.YTDHolding%TYPE);
  procedure fetch_statsinc_players( pPlayers out sys_refcursor );
--  procedure check_cached_ol( pWeekId tblBlockingStarts.WeekId%TYPE );
  procedure update_boxscores;
  procedure lock_score_processing;
  procedure unlock_score_processing;
  function can_process_scores return number;
  procedure fetch_game_information( pSeason in tblWeeks.Season%type, 
                                    pWeek in tblWeeks.WeekNumber%type,
                                    pHome in tblRealTeams.teamabbreviation%type,
                                    pVisitor in tblRealTeams.teamabbreviation%type,
                                    gameInfo out sys_refcursor);
  procedure add_play( pGameID in tblNFLGames.oid%type,
                      pTeamID in tblRealTeams.oid%type,
                      pWhen in tblPlays.whenoccured%type,
                      pText in tblPlays.text%type);
  procedure unprocessed_plays_by_week( pSeason in tblWeeks.Season%type, 
                                       pWeek in tblWeeks.WeekNumber%type,
                                       gameInfo out sys_refcursor);
  function get_opponent( pTeamId in tblRealTeams.oid%type, pGameId in tblNFLGames.oid%type) return tblRealTeams.oid%type;
  function get_player_id(pGameId in tblNFLgames.oid%TYPE, pJerseyNum in tblplayers.JerseyNumber%type, pLastName in tblPlayers.LastName%type, pFirstName in varchar2) return tblPlayers.oid%type;                   
  function get_player_id_nj(pGameId in tblNFLgames.oid%TYPE, pTeamId in tblPlayers.RealTeamId%type, pLastName in tblPlayers.LastName%type, pFirstName in varchar2) return tblPlayers.oid%type;                   
  function get_st_player_id(pType in tblPositions.position%type, pTeamId in tblPlayers.RealTeamId%type) return tblPlayers.oid%type;                   
  procedure get_game_info( pPlayer in tblPlayers.oid%type, 
                           pGameId in tblNFLGames.oid%type,
                           gameInfo out sys_refcursor)  ;  
  function fetch_gameid_for_team( pSeason in tblWeeks.Season%type, 
                                  pWeek in tblWeeks.WeekNumber%type,
                                  pTeamId in tblRealTeams.oid%type) return tblnflgames.oid%type;
                                  
 procedure gsis_add_player_raw_stat( pGSIS tblplayers.gsis%TYPE, 
                                      pSeason tblWeeks.season%TYPE, 
                                      pWeek tblWeeks.week%TYPE, 
                                      pStatId tblStatTypes.oid%TYPE,
                                      pValue tblRawStatEntries.value%TYPE );
  procedure gsis_add_blocking_performance( pTeamAbbrev nvarchar2,
                              pSeason tblWeeks.Season%TYPE,
                              pWeek tblWeeks.Week%TYPE,
                              pTotalCarries tblBlockingPerformances.TotalCarries%TYPE,
                              pTotalRushYards tblBlockingPerformances.TotalRushYards%TYPE,
                              pCarriesMiddle tblBlockingPerformances.CarriesMiddle%TYPE,
                              pYardsMiddle tblBlockingPerformances.YardsMiddle%TYPE,
                              pCarriesLeft tblBlockingPerformances.CarriesLeft%TYPE,
                              pYardsLeft tblBlockingPerformances.YardsLeft%TYPE,
                              pCarriesRight tblBlockingPerformances.CarriesRight%TYPE,
                              pYardsRight tblBlockingPerformances.YardsRight%TYPE,
                              pPassAttempts tblBlockingPerformances.PassAttempts%TYPE,
                              pSacksAllowed tblBlockingPerformances.SacksAllowed%TYPE,
                              pPassYards tblBlockingPerformances.PassYards%TYPE,
                              pRushTDS tblBlockingPerformances.RushTDS%TYPE);

    procedure add_player_snaps( pGSIS tblplayers.gsis%TYPE, 
                                      pSeason tblWeeks.season%TYPE, 
                                      pWeek tblWeeks.week%TYPE, 
                                      pOffSnaps tblRawStatEntries.value%TYPE,
                                      pOffPct tblRawStatEntries.value%TYPE,
                                      pDefSnaps tblRawStatEntries.value%TYPE,
                                      pDefPct tblRawStatEntries.value%TYPE,
                                      pSTSnaps tblRawStatEntries.value%TYPE,
                                      pSTPct tblRawStatEntries.value%TYPE
                                      );
                                      
  procedure UpsertRawStatEntry( pRawStatId tblRawStats.oid%TYPE, 
                                pStatTypeId tblStatTypes.oid%TYPE,
                                pValue tblRawStatEntries.value%TYPE );

end;

/
--------------------------------------------------------
--  DDL for Package SECURITY
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE PACKAGE "NETFL"."SECURITY" as
  function fetch_security(pSecurity out basic_types.curvar_type) return number;
  function fetch_security_as_login(pUserName in tblSecurity.username%TYPE, pPassword in tblSecurity.password%TYPE, pSecurity out basic_types.curvar_type) return number;
  function fetch_security_byid(pID in number, pSecurity out basic_types.curvar_type) return number;
  function set_password(pUserName in tblSecurity.username%TYPE, pPassword in tblSecurity.password%TYPE) return number;
  function is_admin(pUserName in tblSecurity.username%TYPE) return number;
end;

/
--------------------------------------------------------
--  DDL for Package STATS
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE PACKAGE "NETFL"."STATS" is
  function add_player_performance( pPlayerId tblPlayers.oid%TYPE, pPoints number, pRushYards number, pRushTDs number, pWeek tblWeeks.weeknumber%TYPE, pSeason number ) return number;
  function fetch_report_list( pReports out sys_refcursor ) return number;
  function fetch_custom_report( pReportId tblReports.oid%TYPE, pOutputData out sys_refcursor ) return number;
  function fetch_detailed_player_stats( pPlayerId tblPlayers.oid%TYPE, pSeason number, pStats out sys_refcursor ) return number;
  function get_report_name( pReportId tblReports.oid%TYPE ) return tblReports.ReportName%TYPE;
  function update_player_averages( pSeason number := null ) return number;
  function generate_score_report( pWeek tblWeeks.weeknumber%TYPE, pSeason tblWeeks.season%TYPE ) return number;
  function calc_offensive_total( pGameId tblGames.oid%TYPE, pTeamId tblTeams.oid%TYPE ) return number;
  function calc_defensive_total( pGameId tblGames.oid%TYPE, pTeamId tblTeams.oid%TYPE ) return number;
  function fetch_offensive_scores( pGameId tblGames.oid%TYPE, pTeamId tblTeams.oid%TYPE, pStats out sys_refcursor ) return number;
  function fetch_defensive_scores( pGameId tblGames.oid%TYPE, pTeamId tblTeams.oid%TYPE, pStats out sys_refcursor ) return number;  
  function find_or_create_performance( pPlayerId tblPlayers.oid%TYPE, pWeekId tblWeeks.oid%TYPE ) return number;
  function fetch_best_players_bypos(pPosition tblPositions.Position%TYPE, pPlayers out sys_refcursor) return number;
  function fetch_best_fas_bypos(pPosition tblPositions.Position%TYPE, pPlayers out sys_refcursor) return number;
  function fetch_past_averages( pPlayerId tblPlayers.oid%TYPE, pAverages out sys_refcursor ) return number;
  function fetch_player_graph( pPlayerId tblPlayers.oid%TYPE, pAverages out sys_refcursor ) return number; 
  function fetch_player_graph_3_years( pPlayerId tblPlayers.oid%TYPE, pStartYear tblWeeks.Season%TYPE, pAverages out sys_refcursor ) return number;
  procedure fetch_player_lastyeargraph( pPlayerId tblPlayers.oid%TYPE, pAverages out sys_refcursor );
  function fetch_team_graph( pTeamId tblTeams.oid%TYPE, pAverages out sys_refcursor ) return number;
  function fetch_pr_graph( pAverages out sys_refcursor ) return number;
  function fetch_pr_graph_byteam( pTeamId tblTeams.oid%TYPE, pAverages out sys_refcursor ) return number;
  procedure fetch_stattypes( pStatTypes out sys_refcursor );
  function get_top_players_byteam_week( pTeamId tblPlayers.TeamId%TYPE, pWeekId tblGames.WeekId%TYPE) return varchar2;
  procedure fetch_boxscores( pWeekId tblGames.WeekId%TYPE, pGames out sys_refcursor);
  procedure fetch_individual_records(pType in tblIndividualRecords.IsPlayoff%TYPE, pRecords out sys_refcursor );
  procedure fetch_team_records(pType in varchar2, pRecords out sys_refcursor );
  procedure fetch_record_streaks(pRecords out sys_refcursor ); 
  procedure fetch_challenged_players(pRecords out sys_refcursor );
  function fetch_player_performances( pPerformances out sys_refcursor ) return number;
  function fetch_pos_rankings_all( pSeason tblWeeks.season%TYPE, pRankings out sys_refcursor ) return number;
  function fetch_pos_rankings_starters( pSeason tblWeeks.season%TYPE, pRankings out sys_refcursor ) return number;
  function fetch_brag_board( pTeamId in tblTeamRecords.TeamId%TYPE ) return varchar2;
  procedure fetch_extended_power( pTeamId in tblTeams.oid%TYPE, pData out sys_refcursor ); 
  function get_player_info( pPlayerId tblPlayers.oid%TYPE, pWeekId tblRawStats.WeekId%TYPE )return varchar;
  function get_player_position( pPlayerId tblPlayers.oid%TYPE, pWeekId tblWeeks.oid%TYPE )return varchar;
  function get_player_team( pPlayerId tblPlayers.oid%TYPE, pWeekId tblWeeks.oid%TYPE )return varchar;    
  procedure fetch_all_player_stats( pPlayerId tblPlayers.oid%TYPE, pData out sys_refcursor ); 
  procedure fetch_nfl_opponentid( pPlayerId tblPlayers.oid%TYPE, pData out sys_refcursor );
  procedure fetch_player_history_versus( pPlayerId tblPlayers.oid%TYPE, pNFLTeamId tblRealTeams.oid%TYPE,
        pData out sys_refcursor );
  procedure fetch_position_history_versus( pPositionId tblPositions.oid%TYPE, pNFLTeamId tblRealTeams.oid%TYPE,
        pData out sys_refcursor );
  procedure fetch_team_blocking( pRealTeamId tblRealTeams.oid%TYPE, pSeason tblWeeks.season%TYPE, pData out sys_refcursor );
  procedure fetch_weekly_blocking( pWeek tblWeeks.oid%TYPE, pSeason tblWeeks.season%TYPE, pData out sys_refcursor );
  procedure find_or_create_rawstat( 
      pPlayerId tblRawStats.playerid%TYPE, 
      pRealTeamId tblRawStats.realteamid%TYPE,
      pOpponentId tblRawStats.opponentid%TYPE,
      pWeekId tblRawStats.weekid%TYPE,
      pPositionId tblRawStats.positionid%TYPE,
      pPositionText tblRawStats.positiontext%TYPE,
      pStatus tblRawStats.status%TYPE );
function fetch_starter_scores( pGameId tblGames.oid%TYPE, pTeamId tblTeams.oid%TYPE, pStats out sys_refcursor ) return number ;
function fetch_backup_scores( pGameId tblGames.oid%TYPE, pTeamId tblTeams.oid%TYPE, pStats out sys_refcursor ) return number ;
function fetch_inactives( pGameId tblGames.oid%TYPE, pTeamId tblTeams.oid%TYPE, pStats out sys_refcursor ) return number ;
  function fetch_raw_stats( pPlayerId tblRawStats.PlayerId%TYPE, pWeekId tblRawStats.WeekId%TYPE,
    pData out sys_refcursor ) return number;
  function get_stat_details( pWeekId tblRawStats.WeekId%TYPE, pPlayerId tblRawStats.PlayerId%TYPE )
    return nvarchar2;
  procedure add_playoff_achievements( pSeason in tblWeeks.season%TYPE );

end;

/
--------------------------------------------------------
--  DDL for Package TABLE_BASICS
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE PACKAGE "NETFL"."TABLE_BASICS" as
--------------------------------------------------------------------------------
-- Package: Table_Basics
--
-- Description: This package manages the generation of all the basic
--              functionality that surrounds a table upon it's creation
--
-- Notes: Call the make function from the command line, passing in the table
--        name and the schema to grant permissions to if needed.  Since moving
--        from the t56 to the 2100 systems, grantie has stopped being used.
--
-- Modified: 09/17/02 DPC Created.
--           11/08/02 DPC Nulling grant commands.
--           03/24/04 ABC copied to NetFL
--------------------------------------------------------------------------------

------------------------------------------------------------------------
-- Package variables.
------------------------------------------------------------------------
-- SYS.OBJ table, column Name is a varchar2 of size 30
-- gMaxNameLength the max length a table name can be to allow for our
--   auto-generated database objects: 30 - length of "seq_" and "_oid"
gMaxNameLength constant number := 22;
gOwnerScheme constant varchar2(7) := 'NETFL';

-- Member variables.
cursor gColumns ( lTableName in varchar2 ) is
    select *
    from sys.all_tab_columns
    where owner=gOwnerScheme
      and table_name=lTableName; 

-- Member function.
--procedure fix_name( pTableName in out varchar2 );
--procedure make_del( pTableName in varchar2, pGrantie in varchar2 );
--procedure make_upd( pTableName in varchar2, pGrantie in varchar2 );
--procedure make_add( pTableName in varchar2, pGrantie in varchar2 );
--procedure make_trigger( pTableName in varchar2 );
--procedure make_sequence( pTableName in varchar2, pGrantie in varchar2 );
procedure make( pTableName in varchar2, pGrantie in varchar2 := null );
end;

/
--------------------------------------------------------
--  DDL for Package TEAM
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE PACKAGE "NETFL"."TEAM" as
  function fetch_teams(pTeams out basic_types.curvar_type) return number;
  function fetch_teams_not_own(pTeamID in tblTeams.oid%TYPE, pTeams out basic_types.curvar_type) return number;
  function fetch_formations(pFormations out basic_types.curvar_type) return number;
  function fetch_team_byid(pTeamID in tblTeams.oid%TYPE, pTeams out basic_types.curvar_type) return number;
  function fetch_roster_stats(pStats out basic_types.curvar_type) return number;
  function fetch_roster_stats_byteam(pTeamID in tblTeams.oid%TYPE, pStats out basic_types.curvar_type) return number;
  function fetch_real_teams(pRealTeams out basic_types.curvar_type) return number;
  function fetch_real_team_by_name(pTeamName in tblRealTeams.TeamName%TYPE) return number;
  procedure fetch_rivalry_by_team(pTeamid in tblRivalries.TeamId%TYPE, pRivalries out basic_types.curvar_type);
  procedure fetch_rivalry_list(pRivalries out basic_types.curvar_type);
  procedure set_rival(pTeamId in tblRivalries.TeamId%TYPE, pRatedTeam in tblRivalries.RatedTeam%TYPE, pRating in tblRivalries.Rating%TYPE);
  function fetch_nflteamid_byname( pTeamName tblRealTeams.TeamName%TYPE ) return number;
  procedure fetch_nflteam( pTeamId tblRealTeams.oid%TYPE, pTeam out basic_types.curvar_type );
  function fetch_real_teams_clean(pRealTeams out basic_types.curvar_type) return number;

end;

/
--------------------------------------------------------
--  DDL for Package TRADE
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE PACKAGE "NETFL"."TRADE" as
  function fetch_all_completed_trades( pTrades out basic_types.curvar_type) return number;
  function fetch_trades(pTrades out basic_types.curvar_type) return number;
  function fetch_recent_trades(pTeamId in tblTeams.oid%TYPE, pTrades out basic_types.curvar_type) return number;
  function fetch_recent_completed_trades(pTeamId in tblTeams.oid%TYPE, pTrades out basic_types.curvar_type) return number;
  function fetch_active_trades(pTeamId in tblTeams.oid%TYPE, pTrades out basic_types.curvar_type) return number;
  function fetch_all_my_trades( pTeamId in tblTeams.oid%TYPE, pTrades out basic_types.curvar_type ) return number;
  function fetch_trade_byid(pTradeId in tblTrades.oid%TYPE, pTrade out basic_types.curvar_type) return number;
  function fetch_trade_details(pTradeId in tblTradeItems.TradeId%TYPE, pTradeDetails out basic_types.curvar_type) return number;
  function fetch_details_bytrade_and_team(pTeamId in tblTradeItems.SendingTeam%TYPE, pTradeId in tblTradeItems.TradeId%TYPE, pTradeDetails out basic_types.curvar_type) return number;
  function fetch_unlisted_players_byteam(pTradeId in tblTrades.oid%TYPE, pTeamID in tblTeams.oid%TYPE, pPlayers out basic_types.curvar_type) return number;
  function fetch_unlisted_picks_byteam(pTradeId in tblTrades.oid%TYPE, pTeamID in tblTeams.oid%TYPE, pPicks out basic_types.curvar_type) return number;
  function set_trade_confirm_byteam(pTradeId in tblTrades.oid%TYPE, pTeamID in tblTeams.oid%TYPE) return number;
  function update_trade_summary(pTradeId in tblTrades.oid%TYPE, pSummary in tblTrades.TradeSummary%TYPE) return number;
  function set_conditional(pTradeId in tblTrades.oid%TYPE, pConditional in tblTrades.ConditionalNotes%TYPE) return number;
  function clear_confirmations(pTradeId in tblTrades.oid%TYPE) return number;
  function reject_trade(pTradeId in tblTrades.oid%TYPE, pTeamID in tblTeams.oid%TYPE) return number;
  function announce_trade(pTradeId in tblTrades.oid%TYPE) return number;
  function get_num_pending_trades( pTeamid in tblTeams.oid%TYPE ) 
      return number;
end;

/
--------------------------------------------------------
--  DDL for Package BASIC_TYPES
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE PACKAGE "NETFL"."BASIC_TYPES" as
  type curvar_type is ref cursor;
end;

/
--------------------------------------------------------
--  DDL for Package Body BLOCKING
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE PACKAGE BODY "NETFL"."BLOCKING" is
--------------------------------------------------------------------------------------------------------
  function calculate_blocking_ratings( pWeekId tblWeeks.oid%TYPE )
    return number
  as
    lAvgYPCT float;
    lAvgYPCL float;
    lAvgYPCR float;
    lAvgYPCM float; 
    lAvgPPPS float;
    lAvgYPCO float; 
    lAvgYPCLG float; 
    lAvgYPCRG float;
    
    lPassRating number;
  
     cursor lTeams( lWeekId tblWeeks.oid%TYPE ) is
       select   
        oid, 
         case
           when CarriesLeft = 0 then 0
           else YardsLeft / CarriesLeft
         end as LTAvg,
         ( YardsLeft + YardsMiddle )/ ( CarriesLeft + CarriesMiddle ) as LGAvg,
         case
           when CarriesMiddle = 0 then 0
           else YardsMiddle / CarriesMiddle
         end as OCAvg,
         ( YardsRight + YardsMiddle ) / ( CarriesRight + CarriesMiddle ) as RGAvg,
         case
           when CarriesRight = 0 then 0
           else YardsRight / CarriesRight
         end as RTAvg,
         ( YardsLeft + YardsRight ) / ( CarriesLeft + CarriesRight ) as OutAvg,
         TotalRushYards / TotalCarries as FBAvg,
         SacksAllowed,
         case 
           when SacksAllowed = 0 then PassAttempts
           else PassAttempts/SacksAllowed
         end as PPPS
       from tblBlockingPerformances
       where weekid=lWeekId;
      
  begin
  
    -- determine league average year to date numbers
    select  
      sum(TotalRushYards) / sum(TotalCarries) ,
      sum(YardsLeft)      / sum(CarriesLeft),
      sum(YardsRight)     / sum(CarriesRight),
      sum(YardsMiddle)    / sum(CarriesMiddle),
      sum(PassAttempts)   / sum(SacksAllowed),
      ( sum(YardsRight)  + sum(YardsLeft)   ) / ( sum(CarriesRight)  + sum(CarriesLeft)   ),
      ( sum(YardsMiddle) + sum(YardsLeft)   ) / ( sum(CarriesMiddle) + sum(CarriesLeft)   ),
      ( sum(YardsRight)  + sum(YardsMiddle) ) / ( sum(CarriesRight)  + sum(CarriesMiddle) ) 
      into lAvgYPCT, lAvgYPCL, lAvgYPCR, lAvgYPCM, lAvgPPPS, lAvgYPCO, lAvgYPCLG, lAvgYPCRG
    from tblBlockingPerformances bp
      join tblWeeks w
      on w.oid=bp.weekid
    where season=schedule.get_current_season();

    -- loop through the teams
    for rec in lTeams( pWeekId ) loop
    
      if rec.SacksAllowed <> 0 then
        lPassRating := get_pass_rating( rec.ppps, lAvgPPPS );
      else
        lPassRating := 6;
      end if;
      
      -- determine ratings by comparing to league average thresholds
      -- and save the blocking ratings to tblBlockingPerformances
      update tblBlockingPerformances
      set   
        LTRunRating = get_ol_run_rating( rec.ltavg, lAvgYPCL ),
        LGRunRating = get_ol_run_rating( rec.lgavg, lAvgYPCLG ),
        OCRunRating = get_ol_run_rating( rec.ocavg, lAvgYPCM ),
        RGRunRating = get_ol_run_rating( rec.rgavg, lAvgYPCRG ),
        RTRunRating = get_ol_run_rating( rec.rtavg, lAvgYPCR ),
        FBRunRating = get_tefb_run_rating( rec.fbavg, lAvgYPCT ),
        TERunRating = get_tefb_run_rating( rec.outavg, lAvgYPCO ),
        PassRating = lPassRating
      where oid = rec.oid;
        
    end loop;
    
    return 0;
  end;
--------------------------------------------------------------------------------------------------------
  function reprocess_blocking_data( pSeason tblWeeks.season%TYPE, pWeek tblWeeks.weeknumber%TYPE ) 
    return number
  as
    cursor lTeams( pWeekId tblWeeks.oid%TYPE ) is
      select   
        RealTeamId, 
        TotalCarries, 
        TotalRushYards, 
        PassAttempts, 
        SacksAllowed, 
        PassYards,
        ltrunrating, 
        lgrunrating, 
        ocrunrating, 
        rgrunrating, 
        rtrunrating, 
        terunrating, 
        fbrunrating, 
        passrating, 
        rushtds
      from tblBlockingPerformances 
      where weekid=pWeekId;
      
    cursor lStarter( pWeekId tblWeeks.oid%TYPE, pRealTeamId tblRealTeams.oid%TYPE ) is
      select 
        bs.playerid,
        bs.starter
      from 
        tblBlockingStarts bs
        join tblPlayers p
        on p.oid = bs.playerid
      where 
        weekid = pWeekid
        and realteamid = pRealTeamId;
        
    lRunBonus number(6,3) := 0;
    lPassPoints number(6,3) := 0;
    lPassBonus number := 0;
    lRunPoints number(6,3) := 0;
    lPerfId tblPerformances.oid%TYPE;
    lMyYards number(6,3);
    lMyTDs number(6,3);
    lIsHB number;
    lPoints number(6,3);
    lRunRating number(6,3);
    lPassRating number(6,3);
    lWeekId tblWeeks.oid%TYPE;
    lStatus number;
    
  begin
  
    select oid into lWeekId
    from tblWeeks
    where season = pSeason and weeknumber = pWeek;
  
    lStatus := calculate_blocking_ratings( lWeekId );
  
    for team_rec in lTeams( lWeekId ) loop
dbms_output.put_line( 'Teamid is ' || team_rec.realteamid );    

      lRunBonus := calc_run_bonus( team_rec.TotalRushYards / team_rec.TotalCarries ) + team_rec.rushtds;

      -- did they earn a no-sacks bonus?
      lPassBonus := 0;
      if team_rec.sacksallowed = 0 then
        if team_rec.passattempts > 40 then
          lPassBonus := 2;
        else
          lPassBonus := 1;
        end if;
      end if;

      for starter_rec in lStarter( lWeekId, team_rec.realteamid ) loop

        lPerfId := stats.find_or_create_performance( starter_rec.playerid, lWeekId );

        -- use the correct run rating
        case starter_rec.starter
          when 'LT' then lRunRating := team_rec.ltrunrating;
          when 'LG' then lRunRating := team_rec.lgrunrating;
          when 'OC' then lRunRating := team_rec.ocrunrating;
          when 'RG' then lRunRating := team_rec.rgrunrating;
          when 'RT' then lRunRating := team_rec.rtrunrating;
          when 'FB' then lRunRating := team_rec.fbrunrating;
          when 'TE' then lRunRating := team_rec.terunrating;
        end case;

        case 
          when starter_rec.starter = 'LT'
            or starter_rec.starter = 'LG'
            or starter_rec.starter = 'OC'
            or starter_rec.starter = 'RG'
            or starter_rec.starter = 'RT' then            

            -- calculate it all
            lRunPoints := lRunRating * team_rec.totalrushyards / 150.0 + lRunBonus;
            lPassPoints := team_rec.passrating * team_rec.passyards / 300.0 + lPassBonus - ( 2.0 * team_rec.sacksallowed ) / 5.0;
            lPoints := lRunPoints + lPassPoints;
dbms_output.put_line( 'player: ' || starter_rec.playerid || ' run: ' || lRunPoints || ' pass: ' || lPassPoints || ' total: ' || lPoints );
          when starter_rec.starter = 'FB' or starter_rec.starter = 'TE' then
          
            -- get yards and td's to factor into the equation
            select 
                nvl( rushyards, 0 ),
                nvl( rushtds, 0 )
--              case rushyards when null then 0 else rushyards end, 
--              case rushtds when null then 0 else rushtds end
              into lMyYards, lMyTDs
            from tblPerformances
            where oid = lPerfId;
            
            begin
              select ishb into lIsHB
              from tblLineups l
                join tblGames g
                on g.oid = l.gameid
              where 
                l.playerid = starter_rec.playerid 
                and g.weekid = lWeekId; 
            exception
              when no_data_found then
                -- this is ok, they aren't in anyone's lineup in this case
                lIsHB := 0;  
              --when others then
               --  return starter_rec.playerid;
            end;
              
            -- adjust for HB if neccesary
            lPassRating := team_rec.passrating;
            if lIsHB = 1 then
              lRunRating := lRunRating - 1;
              lPassRating := lPassRating - 1;
            end if;
            
            lRunPoints := lRunRating * ( team_rec.totalrushyards - lMyYards ) / 150.0
                     + lRunBonus - lMyTDs;
            lPassPoints := team_rec.passrating * team_rec.passyards / 300.0;
            lPoints := lPassPoints + lRunPoints;
dbms_output.put_line( 'player: ' || starter_rec.playerid || ' run: ' || lRunPoints || ' pass: ' || lPassPoints || ' total: ' || lPoints );
          
        end case;
        
        -- stash it
        update tblPerformances
        set blockingpoints = round( lPoints, 0 )
        where oid = lPerfId;
    
      end loop;
    
    end loop;
  
    return 0;
  end;
  
--------------------------------------------------------------------------------------------------------
--  function cache_ol_starters( pWeek tblWeeks.weeknumber%TYPE, pSeason number ) 
--    return number
--  as
--  
--    lWeekId tblWeeks.oid%TYPE;
--  
--  begin
--  
--    -- lookup the week
--    select oid into lWeekId
--    from tblWeeks
--    where weeknumber = pWeek and season = pSeason;
--
--    -- make sure there arent any others  
--    delete from tblBlockingStarts
--    where weekid = lWeekId;
--  
--    -- copy over the blocking information for this week
--    insert into tblBlockingStarts
--    ( weekid, playerid, starter )
--    ( select lWeekId, oid, starter
--      from tblPlayers
--      where Starter is not null );
--    
--    return 0;
--  end;
  --------------------------------------------------------------------------------------------------------    
  function calc_run_bonus( pAverage number ) 
    return number
  as
    lBonus number := 0;
  begin
  
    if pAverage >= 5.0 then
      lBonus := 2;
    elsif pAverage >= 4.0 then
      lBonus := 1;
    end if;
  
    return lBonus;
  end;
  --------------------------------------------------------------------------------------------------------
  function get_ol_run_rating( pTeamAverage number, pLeagueAverage number ) 
    return number
  as
    lRating number := 2;
  begin
  
    if pTeamAverage / pLeagueAverage > 1.2 then
      lRating := 5;
    elsif pTeamAverage / pLeagueAverage > 0.9 then
      lRating := 4;
    elsif pTeamAverage / pLeagueAverage > 0.6 then
      lRating := 3;
    end if;
  
    return lRating;
  end;
  
--------------------------------------------------------------------------------------------------------
  function get_tefb_run_rating( pTeamAverage number, pLeagueAverage number ) 
    return number
  as
    lRating number := 2;
  begin
  
    if pTeamAverage / pLeagueAverage > 1.15 then
      lRating := 5;
    elsif pTeamAverage / pLeagueAverage > 0.95 then
      lRating := 4;
    elsif pTeamAverage / pLeagueAverage > 0.75 then
      lRating := 3;
    end if;
  
    return lRating;
  end;
  
--------------------------------------------------------------------------------------------------------
  function get_pass_rating( pPassPlaysPerSack number, pLeaguePassPlaysPerSack number ) 
    return number
  as
    lRating number := 1;
  begin
  
    if pPassPlaysPerSack / pLeaguePassPlaysPerSack >= 2.5 then
      lRating := 6;
    elsif pPassPlaysPerSack / pLeaguePassPlaysPerSack >= 1.5 then
      lRating := 5;
    elsif pPassPlaysPerSack / pLeaguePassPlaysPerSack >= 1.0 then
      lRating := 4;
    elsif pPassPlaysPerSack / pLeaguePassPlaysPerSack >= 0.75 then
      lRating := 3;
    elsif pPassPlaysPerSack / pLeaguePassPlaysPerSack >= 0.5 then
      lRating := 2;
    end if;
  
    return lRating;  
  end;
--------------------------------------------------------------------------------------------------------
--  procedure populate_ol_starters( pWeekId tblWeeks.oid%TYPE )
--  as
--  begin
--
--    delete from tblblockingstarts
--    where weekid = pWeekId and starter in ( 'LT', 'LG', 'OC', 'RG', 'RT' );
--
--    insert into tblblockingstarts
--    ( playerid, weekid, starter )
--        select 
--            playerid, 
--            pWeekId,
--            case 
--                when status = 'ROT' then 'RT'
--                when status = 'LOT' then 'LT'  
--                when status = 'C' then 'OC'
--                else status
--            end
--        from tblrawstats r
--            join tblpositions p
--                join tblpositiongroups pg
--                on pg.oid = p.positiongroup
--            on p.oid = r.positionid
--        where weekid = pWeekId and pg.oid = 2 and status = 'S' and positiontext not in ('TE', 'FB');
--
--  end;
--------------------------------------------------------------------------------------------------------        
-- procedure update_starter_list( pWeekid tblWeeks.oid%TYPE )
--  as
--  begin
--	
--	update tblplayers set starter=null 
--	where starter in ('LT', 'LG', 'OC', 'C', 'RG', 'RT') and oid in (
--		select playerid from tblrawstats 
--	    where weekid=pWeekid and status in ('B', 'DNP', 'NA'));
--	update tblplayers set starter=null 
--	where starter in ('TE', 'FB') and oid in (
--		select playerid from tblrawstats where weekid=pWeekid and status in ('DNP', 'NA'));
--	update tblplayers set starter = 'FB' where oid in (
--		select playerid from tblrawstats where weekid=pWeekid and positiontext='FB' and status='S' and positionid in (22,25,27));
--	update tblplayers set starter = 'TE' where oid in (
--		select playerid from tblrawstats where weekid=pWeekid and positiontext='TE' and status='S' and positionid in (22,25,27));
--	update tblplayers set starter = 'OC' where oid in (
--		select playerid from tblrawstats where weekid=pWeekid and positiontext='C' and status='S' and positionid in (28,17,20,48,2,3,4));
--	update tblplayers set starter = 'LG' where oid in (
--		select playerid from tblrawstats where weekid=pWeekid and positiontext='LG' and status='S' and positionid in (28,17,20,48,2,3,4));
--	update tblplayers set starter = 'RG' where oid in (
--		select playerid from tblrawstats where weekid=pWeekid and positiontext='RG' and status='S' and positionid in (28,17,20,48,2,3,4));
--	update tblplayers set starter = 'LT' where oid in (
--		select playerid from tblrawstats where weekid=pWeekid and positiontext in ('LOT', 'LT') and status='S' and positionid in (28,17,20,48,2,3,4));
--	update tblplayers set starter = 'RT' where oid in (
--		select playerid from tblrawstats where weekid=pWeekid and positiontext in ('ROT', 'RT') and status='S' and positionid in (28,17,20,48,2,3,4));
--    update tblplayers set starter=null where positionid in (select oid from tblpositions where sideofball='D' or positionid in (23,24));
--  end;
-------------------------------------------------------------------------------------------------------- 

procedure do_all_blocking_stuff( pSeason tblweeks.season%TYPE, pWeek tblWeeks.weeknumber%TYPE )
as
    lCount number := 0;
    lWeekId tblWeeks.oid%TYPE;
begin

    -- look up the week
    select oid into lWeekId
    from tblWeeks
    where weeknumber = pWeek and season=pSeason;

    -- if not blocking performances yet, exit
    select count(oid) into lCount
    from tblblockingperformances 
    where weekid=lWeekId;
    
    if( lCount < 1 ) then
        dbms_output.put_line( 'No blocking performances present' );
        return;
    end if;
    
    -- delete blocking starts for the week
    delete from tblBlockingStarts
    where weekid = lWeekId;
  
    -- clear out the player.starter field for all OL
	update tblplayers set starter=null 
	where starter in ('LT', 'LG', 'OC', 'C', 'RG', 'RT');
    
    -- clear out the player.starter field for inactive TE/FB
	update tblplayers set starter=null 
	where starter in ('TE', 'FB') and oid not in (
        select playerid from tblrawstats where weekid=lWeekId );
	update tblplayers set starter=null 
	where starter in ('TE', 'FB') and oid in (
		select playerid from tblrawstats where weekid=lWeekid and status in ('DNP', 'NA'));
    
    -- copy starter field for OL from rawstats to player.starter
	update tblplayers set starter = 'FB' where oid in (
		select playerid from tblrawstats where weekid=lWeekid and positiontext='FB' and status='S' and positionid in (22,25,27));
	update tblplayers set starter = 'TE' where oid in (
		select playerid from tblrawstats where weekid=lWeekid and positiontext='TE' and status='S' and positionid in (22,25,27));
	update tblplayers set starter = 'OC' where oid in (
		select playerid from tblrawstats where weekid=lWeekid and positiontext='C' and status='S' and positionid in (28,17,20,48,2,3,4));
	update tblplayers set starter = 'LG' where oid in (
		select playerid from tblrawstats where weekid=lWeekid and positiontext='LG' and status='S' and positionid in (28,17,20,48,2,3,4));
	update tblplayers set starter = 'RG' where oid in (
		select playerid from tblrawstats where weekid=lWeekid and positiontext='RG' and status='S' and positionid in (28,17,20,48,2,3,4));
	update tblplayers set starter = 'LT' where oid in (
		select playerid from tblrawstats where weekid=lWeekid and positiontext in ('LOT', 'LT') and status='S' and positionid in (28,17,20,48,2,3,4));
	update tblplayers set starter = 'RT' where oid in (
		select playerid from tblrawstats where weekid=lWeekid and positiontext in ('ROT', 'RT') and status='S' and positionid in (28,17,20,48,2,3,4));
    
    -- create the blocking starts records
    insert into tblBlockingStarts
    ( weekid, playerid, starter )
    ( select lWeekId, oid, starter
      from tblPlayers
      where Starter is not null );    
    
    -- calculate all team blocking performance
    -- calculate all individual blocking performances
    lCount := reprocess_blocking_data( pSeason, pWeek );
end;

end;

/
--------------------------------------------------------
--  DDL for Package Body CONST_FUNCS
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE PACKAGE BODY "NETFL"."CONST_FUNCS" as

  function is_blocking_sp( pPosition tblPositions.position%TYPE ) 
    return number
  is
  begin
    if upper( ltrim( rtrim( pPosition ) ) ) in ('FB', 'TE', 'FB/TE', 'TE/P', 'FB/LB') then
      return 1;
    end if;
    return 0;
  end;

  function is_ol( pPosition tblPositions.position%TYPE ) 
    return number
  is
  begin
    if (pPosition in ('OC', 'OG', 'OT', 'OL', 'OC/OG', 'OG/OT')) then
      return 1;
    end if;
    return 0;
  end;
  
  function is_retired( pRealTeamId tblRealTeams.oid%TYPE )
    return number
  is
  begin
    if pRealTeamId = 32 then
      return 1;
    end if;
    return 0;
  end;

end;

/
--------------------------------------------------------
--  DDL for Package Body DRAFT
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE PACKAGE BODY "NETFL"."DRAFT" as

  function fetch_all_picks( pSeason tblDraftPicks.PickYear%TYPE, pPicks out basic_types.curvar_type ) 
    return number
  as
  begin
  
    open pPicks for 
      SELECT 
        p.oid,
        pl.FirstName || ' ' || pl.LastName || ' ' || LTRIM(RTRIM(po.Position)) || ' ' || LTRIM(RTRIM(null_to_blanks( rt.TeamAbbreviation))) as Player,
        p.PickRound, 
        p.Position, 
        to_char( p.PickDue, 'DD-MON-YY HH24:MI' ) as PICKDUE,
        p.PlayerId,
        t.TeamAbbrev, 
        t2.TeamAbbrev as OriginalTeam,
        p.OriginalTeamId,
        p.OwningTeamId,
        p.CachedDescription,
        avg( pr.rating ) as PickRatingRaw,
        count( pr.oid ) as TotalRatings,
        case 
            when p.draftlistid is not null then 1
            else 0 end as ListPick
      FROM tblDraftPicks p 
        INNER JOIN tblTeams t 
        ON p.OwningTeamId = t.oid
        INNER JOIN tblTeams t2
        ON p.OriginalTeamId = t2.oid
        LEFT OUTER JOIN tblPickRatings pr
        on pr.pickid = p.oid
        LEFT OUTER JOIN tblPlayers pl
          left outer JOIN tblRealTeams rt
          ON pl.RealTeamId = rt.oid
          join tblpositions po
          on po.oid = pl.positionid
        ON p.PlayerId = pl.oid
      WHERE PickYear = pSeason
      GROUP BY p.oid, pl.FirstName || ' ' || pl.LastName || ' ' || LTRIM(RTRIM(po.Position)) || ' ' || LTRIM(RTRIM(null_to_blanks(rt.TeamAbbreviation))), pickround, p.position, pickdue, playerid, t.teamabbrev, t2.TeamAbbrev,
        originalteamid, owningteamid, cacheddescription, case when p.draftlistid is not null then 1 else 0 end
      ORDER BY PickRound, Position;
    
    return 0;
  end;

--------------------------------------------------------------------------------------------------------
  function fetch_picks_by_round( pSeason tblDraftPicks.PickYear%TYPE, pRound tblDraftPicks.PickRound%TYPE, pPicks out basic_types.curvar_type ) 
    return number
  as
  begin
  
    open pPicks for
      SELECT
        p.oid,
        pl.FirstName || ' ' || pl.LastName || ' ' || LTRIM(RTRIM(po.Position)) || ' ' || LTRIM(RTRIM(null_to_blanks(rt.TeamAbbreviation))) as Player,
        p.PickRound,
        p.Position,
        to_char( p.PickDue, 'DD-MON-YY HH24:MI' ) as PICKDUE,
        p.PlayerId,
        t.TeamAbbrev,
        t2.TeamAbbrev as OriginalTeam,
        p.OriginalTeamId,
        p.OwningTeamId,
        p.CachedDescription,
        avg( pr.rating ) as PickRatingRaw,
        count( pr.oid ) as TotalRatings,
        case
            when p.draftlistid is not null then 1
            else 0 end as ListPick
      FROM tblDraftPicks p
        INNER JOIN tblTeams t
        ON p.OwningTeamId = t.oid
        INNER JOIN tblTeams t2
        ON p.OriginalTeamId = t2.oid
        LEFT OUTER JOIN tblPickRatings pr
        on pr.pickid = p.oid
        LEFT OUTER JOIN tblPlayers pl
          left outer JOIN tblRealTeams rt
          ON pl.RealTeamId = rt.oid
          join tblpositions po
          on po.oid = pl.positionid
        ON p.PlayerId = pl.oid
      WHERE
        PickYear = pSeason
        AND PickRound = pRound
      GROUP BY p.oid, pl.FirstName || ' ' || pl.LastName || ' ' || LTRIM(RTRIM(po.Position)) || ' ' || LTRIM(RTRIM(null_to_blanks(rt.TeamAbbreviation))), pickround, p.position, pickdue, playerid, t.teamabbrev, t2.TeamAbbrev,
        originalteamid, owningteamid, cacheddescription, case when p.draftlistid is not null then 1 else 0 end
      ORDER BY PickRound, Position;
    
    return 0;
  end;

--------------------------------------------------------------------------------------------------------
  function get_draft_status 
    return number
  as
    lRetVal number;
  begin
  
    select isdraftopen into lRetVal
    from tblLeagues l 
    where l.oid = const_funcs.c_DefaultLeagueId;
  
    return lRetVal;
  end;

--------------------------------------------------------------------------------------------------------
  function set_draft_Status( pIsOpen number ) 
    return number
  as
  begin

    UPDATE tblLeagues
    SET IsDraftOpen = pIsOpen
    WHERE oid = const_funcs.c_DefaultLeagueId;

    return 0;
  end;

--------------------------------------------------------------------------------------------------------
  function fetch_picks_by_team( pSeason tblDraftPicks.PickYear%TYPE, pTeamId tblTeams.oid%TYPE, pPicks out basic_types.curvar_type ) 
    return number
  as
  begin
  
    open pPicks for
      SELECT 
        p.oid,
        case 
            when p.playerid is not null then
                pl.FirstName || ' ' || pl.LastName || ' ' || LTRIM(RTRIM(po.Position)) || ' ' || LTRIM(RTRIM(null_to_blanks(rt.TeamAbbreviation)))
            else
                null end as Player,
        p.PickRound, 
        p.Position, 
        to_char( p.PickDue, 'DD-MON-YY HH24:MI' ) as PICKDUE,
        p.PlayerId,
        t.TeamAbbrev, 
        t2.TeamAbbrev as OriginalTeam,
        p.OriginalTeamId,
        p.PickRound || '.' || p.Position as PrettyPick,
        p.DraftListId,
        p.CachedDescription,
        avg( pr.rating ) as PickRatingRaw,
        count( pr.oid ) as TotalRatings,
        dl.ListName
      FROM tblDraftPicks p 
        left outer join tblDraftLists dl
        on dl.oid = p.draftlistid
        INNER JOIN tblTeams t 
        ON p.OwningTeamId = t.oid
        INNER JOIN tblTeams t2
        ON p.OriginalTeamId = t2.oid
        LEFT OUTER JOIN tblPickRatings pr
        on pr.pickid = p.oid
        LEFT OUTER JOIN tblPlayers pl
          left outer JOIN tblRealTeams rt
          ON pl.RealTeamId = rt.oid
          join tblpositions po
          on po.oid = pl.positionid
        ON p.PlayerId = pl.oid
      WHERE 
        t.oid = pTeamId 
        AND PickYear = pSeason
      GROUP BY p.oid, case 
            when p.playerid is not null then
                pl.FirstName || ' ' || pl.LastName || ' ' || LTRIM(RTRIM(po.Position)) || ' ' || LTRIM(RTRIM(null_to_blanks(rt.TeamAbbreviation)))
            else
                null end, p.pickround, p.position, p.pickdue, p.playerid, t.teamabbrev, t2.TeamAbbrev,
        p.originalteamid, p.PickRound || '.' || p.Position, p.DraftListId, cacheddescription, dl.ListName
      ORDER BY PickRound, Position;
    
    return 0;
  end;

--------------------------------------------------------------------------------------------------------
  function fetch_draft_pick_info( pPickId tblDraftPicks.oid%TYPE, pPicks out basic_Types.curvar_Type ) 
    return number
  as
  begin
    
    open pPicks for
      SELECT
        p.oid,
        p.PickRound, 
        p.Position, 
        to_char( p.PickDue, 'DD-MON-YY HH24:MI' ) as PICKDUE,
        p.pickyear,
        p.PlayerId,
        p.OriginalTeamId,
        p.owningteamid,
        p.CachedDescription,
--        p.pickstatus,
        t.*
      FROM tblDraftPicks p
        inner join tblTeams t 
        on t.oid=p.OwningTeamId
      WHERE p.oid = pPickId; 
    
    return 0;
  end;

--------------------------------------------------------------------------------------------------------
  function draft_player( 
      pPickId tblDraftPicks.oid%TYPE, 
      pPlayerId tblPlayers.oid%TYPE, 
      pComment varchar2 := null,
      pWhoDunnit varchar2 := constants.cSelectedBySystem ) 
    return number
  as

    lTeamId tblTeams.oid%TYPE;
    lPickRound tblDraftPicks.pickround%TYPE;
    lPickPosition tblDraftPicks.position%TYPE;
    lCachedDescription tblDraftPicks.cacheddescription%TYPE;

  begin
  
    select owningteamid, PickRound, Position into lTeamId, lPickRound, lPickPosition 
    from tblDraftPicks
    where oid = pPickId;
  
    UPDATE tblPlayers
      SET TeamId = lTeamId
    WHERE oid = pPlayerId;
    
    UPDATE tblDraftPicks
      SET PlayerId = pPlayerId
    WHERE oid = pPickId;

    select cacheddescription into lCachedDescription
    from tblDraftPicks
    where oid = pPickId;
    
    -- drafted = 1
    INSERT INTO tblplayerhistory
    ( playerid, historytypeid, actingteamid, narrative )
    VALUES
    ( pPlayerId, 1, lTeamId, 'Drafted at R' || lPickRound || 'P' || lPickPosition || ' as ' || lCachedDescription );

    -- NOTE: this fails on the last pick of the draft ... for the moment,
    -- i just commented out the call, made the pick, then uncommented it.
    -- someday, we should fix this (fails trying to figure out who is next up)
    send_pick_mail( pPickId, pWhoDunnit, pComment );
    
    return 0;
  end;

  procedure draft_webhook( pContent varchar2 )
  as
--      l_url           VARCHAR2(1000) := 'https://discord.com/api/webhooks/1275885914337574943/rSiTqf9-8E7iAL4vottCKlkUs1Mou6DWZHhcj9-WcP3bSUj6uyfia5RFEIAdU-DIgOrP';
--      l_url varchar2(1000) := 'https://discord.com/api/webhooks/1280520639199051839/wUEkayPQ_Z-z6QQOe94-I4Ls-UWucSqrMFpqaLltM-Ng5artV08q2RoQBgcVC1d68GTx';
      l_url varchar2(1000) := 'http://example.com';
      l_request       UTL_HTTP.REQ;
      l_response      UTL_HTTP.RESP;
      l_text          VARCHAR2(32767);
      l_json_payload  VARCHAR2(4000);
  begin

  -- Prepare JSON payload
  l_json_payload := '{"content":"' || pContent || '", "username":"netflserver"}';

  -- Initialize HTTP request
  l_request := UTL_HTTP.BEGIN_REQUEST(l_url, 'POST', 'HTTP/1.1');
  UTL_HTTP.SET_HEADER(l_request, 'User-Agent', 'Mozilla/8.0');
  UTL_HTTP.SET_HEADER(l_request, 'Content-Type', 'application/json');
  UTL_HTTP.SET_HEADER(l_request, 'Content-Length', LENGTH(l_json_payload));

  -- Set request body
  UTL_HTTP.WRITE_TEXT(l_request, l_json_payload);

  -- Send request and get response
  l_response := UTL_HTTP.GET_RESPONSE(l_request);
  UTL_HTTP.READ_TEXT(l_response, l_text);
  UTL_HTTP.END_RESPONSE(l_response);

EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('Error: ' || SQLERRM);
  DBMS_OUTPUT.PUT_LINE('Response: ' || l_text);
END;
  
--------------------------------------------------------------------------------------------------------
  function fetch_next_pick( pSeason tblDraftPicks.PickYear%TYPE, pRound tblDraftPicks.PickRound%TYPE, pPosition tblDraftPicks.Position%TYPE, pPicks out basic_types.curvar_type ) 
    return number
  as
  begin

    open pPicks for
      select * 
      from 
      ( select * 
        from tblDraftPicks
        where 
          (( PickRound = pRound AND Position > pPosition )
          or ( PickRound > pRound AND Position < pPosition ))
          and PickYear=pSeason
        order by PickRound, Position )
      where rownum = 1;

    return 0;
  end;

--------------------------------------------------------------------------------------------------------
  function undo_pick( pRound tblDraftPicks.pickround%TYPE, pPosition tblDraftPicks.position%TYPE, pSeason tblDraftPicks.pickyear%TYPE ) 
    return number
  as
    lPlayerId tblPlayers.oid%TYPE;
    lDraftPickId tblDraftPicks.oid%TYPE;
  begin

    select PlayerId, oid into lPlayerId, lDraftPickId
    from tblDraftPicks
    where 
      PickRound=pRound 
      and Position=pPosition 
      and PickYear=pSeason;

    update tblPlayers
    set TeamId=null
    where oid=lPlayerId;

    update tblDraftPicks
    set PlayerId=NULL
    where oid=lDraftPickId;
    
    -- TODO: add something here to cover the player history records...

    return 0;
  end;

--------------------------------------------------------------------------------------------------------
  function has_pick_been_made( pPickId tblDraftPicks.oid%TYPE ) 
    return number
  as
    lPlayerId tblPlayers.oid%TYPE;
  begin
  
    select playerid into lPlayerId
    from tblDraftPicks
    where oid = pPickId;
    
    if lPlayerId is null then
      return 0;
    else
      return 1;
    end if;

  end;
--------------------------------------------------------------------------------------------------------
  function is_player_available( pPlayerId tblPlayers.oid%TYPE ) 
    return number
  as
    lTeamId tblPlayers.TeamId%TYPE;
  begin
                        
    select teamid into lTeamId
    from tblPlayers
    where oid = pPlayerId;
          
    if lTeamId is null then
      return 1;
    else
      return 0;
    end if;

  end;

--------------------------------------------------------------------------------------------------------
  function get_next_round( pRound tblDraftPicks.pickround%TYPE, pSeason tblDraftPicks.pickyear%TYPE ) 
    return number
  as
    lRetVal number;
  begin
    
    begin
        select PickRound into lRetVal
        from
        ( select PickRound 
          from tblDraftPicks
          where 
            PickYear = pSeason 
            and PickRound > pRound
          order by PickRound )
        where rownum = 1;
    exception
       when no_data_found then
         lRetVal := null;     
    end;    
    return lRetVal;
  end;

--------------------------------------------------------------------------------------------------------
  function get_previous_round( pRound tblDraftPicks.pickround%TYPE, pSeason tblDraftPicks.pickyear%TYPE ) 
    return number
  as
    lRetVal number;
  begin
    
    begin
        select PickRound into lRetVal
        from
        ( select PickRound 
          from tblDraftPicks
          where 
            PickYear = pSeason 
            and PickRound < pRound
          order by PickRound desc )
        where rownum = 1;
    exception
       when no_data_found then
         lRetVal := null;     
    end;    

    return lRetVal;
  end;

--------------------------------------------------------------------------------------------------------
  function move_pick( pPickId tblDraftPicks.oid%TYPE, pNewTeamId tblTeams.oid%TYPE )
    return number
  as
    lRetVal number;
  begin
    update tblDraftPicks
    set OwningTeamId = pNewTeamId
    where oid = pPickId;
    
    return 0;
  end;
--------------------------------------------------------------------------------------------------------
  function populate_draft_season( pSeason tblDraftPicks.PickYear%TYPE )
    return number
  as
    lRetVal number;
    lTemp number;
    lPosition number;
    cursor lTeams is
      select oid, teamabbrev 
      from tblTeams 
      where WaiverOrder is not null; -- yes, i know it's a hack, but we don't have an active field right now
--      where TeamName <> 'retired';
  begin
  
    select count(*) into lTemp
    from tblDraftPicks
    where pickyear = pSeason;
    
    if lTemp <> 0 then
      return -1;
    end if;
  
    for team_rec in lTeams loop
--        case team_rec.teamabbrev
--          when 'BB' then lPosition := 6;
--          when 'DS' then lPosition := 2;
--          when 'DH' then lPosition := 15;
--          when 'LLL' then lPosition := 11;
--          when 'SRS' then lPosition := 12;
--          when 'MHD' then lPosition := 9;
--          when 'WLR' then lPosition := 8;
--          when 'SC' then lPosition := 7;
--          when 'TSI' then lPosition := 14;
--          when 'RR' then lPosition := 16;
--          when 'TB' then lPosition := 5;
--          when 'TH' then lPosition := 10;
--          when 'BH' then lPosition := 3;
--          when 'FC' then lPosition := 1;
--          when 'PC' then lPosition := 4;
--          when 'RNR' then lPosition := 13;
--        end case;

      for r in 1 .. 34 loop      
        insert into tblDraftPicks
        ( pickround, position, originalteamid, owningteamid, pickyear )
        values
        ( r, lPosition, team_rec.oid, team_rec.oid, pSeason );
      end loop;
    end loop;
    
    return 0;
  end;

--------------------------------------------------------------------------------------------------------
  procedure set_draft_positions( pSeason tblDraftPicks.PickYear%TYPE )
  as
    lRetVal number;
    lPosition number;

    cursor lTeams is
        select rownum as position, teamid from (select pr.teamid, 
                                       case when weeklost is null then 12 else weeklost end as wl 
                                       from vwpowerrankings pr 
                                       left outer join (select teamid, min(wl) as weeklost from (select tp.teamid,
                                                                     (case when tp.teamid <> g.winningteamid then weeknumber when tp.teamid = g.winningteamid and w.weeknumber = 16 then 17 else 0 end) as wl
                                                                      from tblgames g inner join tblweeks w on g.weekid=w.oid and isregularseason=0 inner join tblteamperformances tp on tp.gameid=g.oid
                                                                      where g.season = (pSeason - 1) and (tp.teamid <> g.winningteamid or tp.teamid = g.winningteamid and w.weeknumber = 16)) 
                                                                      group by teamid 
                                                                      order by min(wl)) playoffcheck on pr.teamid = playoffcheck.teamid
                                    where season = (pSeason - 1) order by wl, wins, sos);
  begin
 
    for team_rec in lTeams loop
        update tblteams
        set waiverorder = team_rec.position
        where oid = team_rec.teamid;
        
    end loop;
    
    -- supps are annoying.... nothing to see here.
    for draft_round in (select pickround from tbldraftpicks where pickyear = pSeason group by pickround) loop
       for draft_pick in (select rownum, pickid from (select originalteamid, dp.oid as pickid, pickround, waiverorder 
                                                      from tbldraftpicks dp inner join tblteams t on dp.originalteamid=t.oid 
                                                      where pickyear = pSeason and pickround = draft_round.pickround 
                                                      order by pickround, waiverorder)) loop
          update tbldraftpicks
          set position = draft_pick.rownum
          where oid = draft_pick.pickid; 
       end loop;
    end loop;    
  end;
--------------------------------------------------------------------------------------------------------
  function fetch_draft_seasons( pSeasons out basic_types.curvar_type ) 
    return number
  as
  begin
    open pSeasons for
      select distinct pickyear as season
      from tblDraftPicks
      order by pickyear desc;
    return 0;
  end;
--------------------------------------------------------------------------------------------------------
  function add_supp_pick( pSuppRound float, pPosition number, pTeam varchar2, pSeason number )
    return number
  as
    lTeamId tblTeams.oid%TYPE;
    lRound float;
  begin
  
    select oid into lTeamId
    from tblTeams 
    where TeamAbbrev = pTeam;
    
    lRound := pSuppRound;--/100 + 24.0;
    
    insert into tblDraftPicks
    ( pickround, position, pickyear, originalteamid, owningteamid )
    values
    ( lRound, pPosition, pSeason, lTeamId, lTeamId );
    
    return 0;
  
  end;
--------------------------------------------------------------------------------------------------------
  procedure set_times_for_round( pSeason number, pRound number, pStartTime date, pInterval number ) 
  as
  
    lDue date := pStartTime;
  
  begin
  
    for pickrec in ( select oid from tbldraftpicks where pickround = pRound and pickyear = pSeason order by position ) loop
      
      update tbldraftpicks
      set pickdue = lDue
      where oid = pickrec.oid;
      
      lDue := lDue + pInterval/60/24;
      
    end loop;
  end;
--------------------------------------------------------------------------------------------------------
  procedure set_times_for_supps( pSeason number, pStartTime date) 
  as
  
    lDue date := pStartTime;
  
  begin
  
    for pickrec in ( select oid from tbldraftpicks where pickround >= 24.01 and pickround < 25 and pickyear = pSeason order by pickround,position ) loop
      
      update tbldraftpicks
      set pickdue = lDue
      where oid = pickrec.oid;
      
     lDue := lDue + 5/60/24;
      
    end loop;
  end;  
-----------------------------------------------------------------------
  procedure send_pick_mail( pPickId tblDraftPicks.oid%TYPE, pWhoDunnit varchar2, pComment varchar2 )
  as
    lMessageSubject varchar2( 100 );
    lMessageBody varchar2( 1000 );
    lPickText varchar2( 1000 );
    lPlayer varchar2( 1000 );
    lPickingTeam varchar2( 5 );
    lNextTeam varchar2( 5 );
    lOwningTeamId tblTeams.oid%TYPE;
    lPickRound tblDraftPicks.pickround%TYPE;
    lPickPosition tblDraftPicks.position%TYPE;
    lSeason tblDraftPicks.pickyear%TYPE;  
    ltimestamp number;
    lRequest UTL_HTTP.req;
    lResponse UTL_HTTP.resp;
    lMsg varchar2(4096);
  begin

    -- get info about the pick
    SELECT t.teamabbrev, p.player, dp.pickround, dp.position, PickYear
      into lPickingTeam, lPlayer, lPickRound, lPickPosition, lSeason
    FROM tblDraftPicks dp
      inner join tblTeams t 
      on t.oid = dp.OwningTeamId
      inner join vwPrettyPlayers p
      on p.playerid = dp.playerid
    WHERE dp.oid = pPickId; 
        
    -- get info about the next pick up
    begin
        select teamabbrev into lNextTeam
        from 
        ( select teamabbrev
          from tblDraftPicks
            join tblTeams t
            on t.oid = owningteamid
          where 
            (( PickRound = lPickRound AND Position > lPickPosition )
            or ( PickRound > lPickRound AND Position = 1 ))
            and PickYear = lSeason
          order by PickRound, Position )
         where rownum = 1;
    exception
       when no_data_found then
         lNextTeam := null;     
    end;
              
    -- format the email
    lPickText := 'R' 
              || lPickRound 
              || 'P'
              || lPickPosition
              || ' '
              || lPickingTeam;
              
    lMessageSubject := lPickText
                    || ' done';
                    
    if(lNextTeam is not null) then
      lMessageSubject := lMessageSubject || ', ' || lNextTeam || ' is up'; 
    end if;
                    
    if length( pComment ) > 0 then
      lMessageSubject := lMessageSubject || ' (C)';
    end if;
                    
    lMessageBody := lPickText
                 || ' selected:'
                 || constants.cNewLine
                 || constants.cNewLine
                 || lPlayer
                 || constants.cNewLine
                 || constants.cNewLine
                 || 'Pick was made by '
                 || pWhoDunnit
                 || constants.cNewLine
                 || constants.cNewLine
                 || lNextTeam
                 || ' is up!'
                 || constants.cNewLine
                 || constants.cNewLine
                 || 'Comment:'
                 || constants.cNewLine
                 || constants.cNewLine
                 || pComment
                 ;
    
    

    forum.announce_draft_pick(lMessageBody, lPickText || ' selected: ' || lPlayer);     
    
    --lMsg := utl_http.request('http://maelstrom.cc/cgi-bin/netfl_draft.pl?message=test');

--    utl_http.request('http://maelstrom.cc/cgi-bin/netfl_draft.pl?message=test');
--    utl_http.set_wallet('file:/export/oracle/product/owm/wallets/oracle', 'h4ckm3n0t');
--    lRequest := utl_http.begin_request(
--        'http://maelstrom.cc/cgi-bin/netfl_draft.pl?message=' || lMessageBody, 
--        'GET');
--         
--    utl_http.set_header(lRequest, 'Content-type', 'application/json');
--    utl_http.write_text(lRequest, '{"username":"Draft Pick","avatar_url":"","content":' || lMessageBody || '}');
--    lResponse := utl_http.get_response(lRequest);
--    utl_http.end_response(lResponse);
    
    -- flush it
   mail.send( constants.cLeagueAddress, lMessageSubject, lMessageBody, 'draft' );

  end;
-----------------------------------------------------------------------
  function fetch_all_rounds( pSeason tblDraftPicks.PickYear%TYPE, pRounds out basic_types.curvar_type ) 
    return number
  as
  begin
    
    open pRounds for
      select distinct pickround
      from tbldraftpicks
      where pickyear = pSeason
      order by pickround;
  
    return 0;
  end;

-----------------------------------------------------------------------
  function get_current_round( pSeason tblDraftPicks.PickYear%TYPE ) 
    return number
  as
    lRetval number;
  begin
  
    select max( pickround ) into lRetval
    from tbldraftpicks
    where playerid is not null and pickyear = pSeason;
    
    if lRetval is null then 
      lRetval := 1;
    end if;
  
    return lRetval;
  end;
-----------------------------------------------------------------------
  function set_pick_rating( pPickId tblDraftPicks.oid%TYPE, pRating tblPickRatings.rating%TYPE, pUsername varchar2 )
    return number
  as  
    lPickId tblDraftPicks.oid%TYPE;
  begin
    
    -- has the user already rated this pick?
    begin
      select oid into lPickId
      from tblPickRatings
      where pickid = pPickId and username = pUsername;
    exception
      when no_data_found then
        -- they havent ... create their rating
        insert into tblpickratings
        ( pickid, rating, username )
        values 
        ( pPickId, pRating, pUsername );
    end;

    if lPickId is not null then
      -- they have rated this pick, update instead
      update tblpickratings
      set rating = pRating
      where pickid = pPickId and username = pUsername;
    end if;
    
    return 0;
    
  end;
  
-----------------------------------------------------------------------
  function fetch_my_ratings( pSeason tblDraftPicks.PickYear%TYPE, 
                             pRound tblDraftPicks.PickRound%TYPE,
                             pUsername varchar2,
                             pRatings out basic_types.curvar_type )
    return number
  as
    
  begin
    open pRatings for
      select position, rating
      from tblDraftPicks dp
        left outer join tblPickRatings pr
        on pr.pickid = dp.oid and upper(username) = upper(pUsername)
      where pickyear = pSeason 
        and pickround = pRound        
      order by position;
      
    return 0;
  end;    
-----------------------------------------------------------------------
  procedure fetch_pretty_team_picks( pTeamId tbldraftpicks.owningteamid%TYPE,
                                     pRatings out basic_types.curvar_type )
  as
  begin
      open pRatings for
          select 
              d.oid as pickid, 
              pickyear || ' ' || teamabbrev || ' ' || pickround || '.' || nvl( position, '') as PickInfo
          from tbldraftpicks d
              join tblteams t
              on t.oid = d.originalteamid
          where d.owningteamid = pTeamId and playerid is null and pickyear >= schedule.get_draft_season
          order by pickyear, pickround, position;
  end;
  
-----------------------------------------------------------------------
end;

/
--------------------------------------------------------
--  DDL for Package Body DRAFT_LIST
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE PACKAGE BODY "NETFL"."DRAFT_LIST" is
-----------------------------------------------------------------------
  function validate_list_deletion( pListId tblDraftLists.oid%TYPe, pTeamId tblDraftLists.teamid%TYPE )
      return number
  is
      lTeamId tblDraftLists.teamid%type;
  begin
      select TeamId into lTeamId
      from tblDraftLists
      where oid = pListId;
      
      if lTeamId = pTeamId then
          return 1;
      end if;
      return 0;
  end;
-----------------------------------------------------------------------
  procedure delete_draft_list( pListId tblDraftLists.oid%TYPE )
  is
  begin
      delete from tblDraftListItems
      where draftlistid = pListId;
      
      update tbldraftpicks
      set draftlistid = null
      where draftlistid = pListId;
      
      delete from tblDraftLists
      where oid = pListId;
  end;
  
-----------------------------------------------------------------------
  procedure save_list_contents( 
      pTeamId tblTeams.oid%TYPE,
      pListId tblDraftLists.oid%TYPE, 
      pListName tblDraftLists.listname%TYPE, 
      pPlayerIds number_table )
  is
      lListId tblDraftLists.oid%TYPE;
      j number := 0;
  begin

    if pListId is null then
    
        -- if this is a new list, need to create it
        insert into tblDraftLists
        ( listname, teamid )
        values
        ( pListName, pTeamId )
        returning oid into lListId;
    
    else
    
        -- if the list already exists, then need to update the name
        -- and clear the list
        lListId := pListId;
        
        update tblDraftLists
        set listname = pListName
        where oid = pListId;

        delete from tblDraftListItems
        where draftlistid = pListId;
    
    end if;

    -- add the new players
    for i in 1 .. pPlayerIds.last loop
        
        insert into tblDraftListItems
        ( playerid, draftlistid, ordering )
        values
        ( pPlayerIds(i), lListId, j );
        
        j := j + 1;
        
    end loop;

  end;

-----------------------------------------------------------------------
  procedure execute_draft_list( pPickId tblDraftPicks.oid%TYPE )  is

    lDraftListRec tblDraftLists%rowtype;
    lDraftPickInfo tblDraftPicks.owningteamid%TYPE;
    lPlayerId tblPlayers.oid%TYPE;
    lDontCare number;
    lOwningTeamId tblTeams.oid%TYPE;
    lDraftListId tblDraftLists.oid%TYPE;

  begin
        -- get some info about this pick
        select OwningTeamId, DraftListId
          into lOwningTeamId, lDraftListId
        from tblDraftPicks
        where oid = pPickId;

        -- find a list for this pick with the current owning team
        select * into lDraftListRec
        from tblDraftLists
        where oid = lDraftListId;

        -- if we made it this far, we have a valid list; get the highest
        -- ordered player still in the list
        select oid into lPlayerId
        from (
            select p.oid
            from tblPlayers p
                join tblDraftListItems dli
                on dli.playerid = p.oid
            where p.teamid is null
              and dli.draftlistid = lDraftListRec.oid
            order by ordering )
        where rownum = 1;

        -- execute the selection
        lDontCare := draft.draft_player( pPickId, lPlayerId );

  end;
  
-----------------------------------------------------------------------
  procedure fetch_draft_lists( pTeamId tblTeams.oid%TYPE, pLists out sys_refcursor )
  is
  begin
  
      open pLists for
          select dl.oid as listid,
                 dl.listname as listname,
                 sum(  case
                         when p.teamid is not null then 0
                         else 1 end  ) as stillavailable
          from tblDraftLists dl
              join tblDraftListItems dli
                  join tblPlayers p
                  on dli.playerid = p.oid
              on dli.draftlistid = dl.oid
          where dl.teamid = pTeamId
          group by dl.oid, dl.listname
          order by listname;
                
  end;
      
-----------------------------------------------------------------------
  procedure fetch_draft_list_contents( 
      pDraftListId tblDraftLists.oid%TYPE, 
      pListContents out sys_refcursor )
  is
  begin

    open pListContents for
        select  dli.oid,
                p.oid as playerid,
                p.FirstName || ' ' || p.LastName || ' ' || LTRIM(RTRIM(po.Position)) || ' ' || LTRIM(RTRIM(null_to_blanks(rt.TeamAbbreviation))) as Player,
                dli.ordering
        from tblDraftListItems dli
            join tblPlayers p
                left outer join tblRealTeams rt
                on rt.oid = p.realteamid
                join tblPositions po
                on po.oid = p.positionid
            on p.oid = dli.playerid
        where draftlistid = pDraftListId and p.teamid is null
        order by ordering;
  end;
      
-----------------------------------------------------------------------
  function get_list_name( pDraftListId tblDraftLists.oid%TYPE )
      return varchar2
  is
      lListName tblDraftLists.listname%TYPE;
  begin
  
      select listname into lListName
      from tblDraftLists
      where oid = pDraftListId;
      
      return lListName;
  
  end;
-----------------------------------------------------------------------
  procedure set_pick_list_assignment( 
      pDraftListId tblDraftLists.oid%TYPE, 
      pDraftPickId tblDraftPicks.oid%TYPE )
  is
  begin
      
      update tbldraftpicks
      set draftlistid = pDraftListId
      where oid = pDraftPickId;
      
  end;
-----------------------------------------------------------------------
  function validate_list_assignment (
      pListId tblDraftLists.oid%TYPE, 
      pPickId tblDraftPicks.oid%TYPE,
      pTeamId tblDraftLists.teamid%TYPE )
      return number
  is
      lPickTeamId tblDraftPicks.OwningTeamId%TYPE;
      lListTeamId tblDraftLists.TeamId%TYPE;
  begin
      select owningteamid into lPickTeamId
      from tblDraftPicks
      where oid = pPickId;
      
      -- if listid is null, they're trying to clear the list rather than set one
      if pListId is not null then          
          select teamid into lListTeamId
          from tblDraftLists
          where oid = pListId;
      end if;
      
      if pListId is not null then
          if lPickTeamId = pTeamId and lListTeamId = pTeamId then
              return 1;
          end if;
      else
          if lPickTeamId = pTeamId then 
              return 1;
          end if;
      end if;
      return 0;
  end;
-----------------------------------------------------------------------
  procedure try_to_pick
  is
      lPickInfo tblDraftPicks%rowtype;
      lTemp varchar2(1000);
      lPlayerId tblDraftPicks.playerid%TYPE;
      lNumPick number;
      lTempDate date;
  begin

      -- are there any picks today? if not, punt      
      -- this logic is stooopid ... there may not be picks, but the list pick may be the
      -- current one and a perfectly valid pick to go ahead and make
      -- i'm just commenting out this check momentarily and running it today - 7/28/07 RNO
--      select count( oid ) into lNumPick
--      from tblDraftPicks
--      where trunc( sysdate, 'DDD' ) = trunc( pickdue, 'DDD' );   
select 1 into lNumPick from dual;
      
      if lNumPick = 0 then
          insert into tbllogentries
          ( whenoccured, submitter, description )
          values
          ( sysdate, 'draft_list_executor', 'examing pick ' || lPickInfo.oid || ', but no picks today' );
          return;
      end if;

      -- find the pick that is currently up based on the time
      select * into lPickInfo
      from
      (   select *
          from tblDraftPicks
          where ( sysdate ) < pickdue 
              and playerid is null 
              and pickyear = schedule.get_draft_season
          order by pickdue asc
      )
      where rownum = 1;

      -- have we moved past todays picks?
      if trunc( lPickInfo.pickdue, 'DDD' ) > trunc( sysdate, 'DDD' )  then

          -- dont do a list from another day unless all of todays picks
          -- are done
          select count( oid ) into lNumPick
          from tblDraftPicks
          where trunc( sysdate, 'DDD' ) = trunc( pickdue, 'DDD' )
              and playerid is null;
              
          if lNumPick > 0 then
              
              insert into tbllogentries
              ( whenoccured, submitter, description )
              values
              ( sysdate, 'draft_list_executor', 'examing pick ' || lPickInfo.oid || ', but punting cause this is a tomorrow pick and not all of todays picks are done' );
              return;
          
          end if;

      end if;

      insert into tbllogentries
      ( whenoccured, submitter, description )
      values
      ( sysdate, 'draft_list_executor', 'examing pick ' || lPickInfo.oid );

      -- if it has a list, execute it
      if lPickInfo.DraftListId is not null then
          execute_draft_list( lPickInfo.oid );
      end if;
      
      exception
          when others then
              lTemp := SQLERRM;
              insert into tbllogentries
              ( whenoccured, submitter, description )
              values
              ( sysdate, 'draft_list_executor', 'Failed to run try_to_pick with ' || lTemp );
  end;
-----------------------------------------------------------------------
  procedure start_draft_job
  is
      lJobNumber number;
  begin
      dbms_job.submit( 
          lJobNumber, 
          'draft_list.try_to_pick();', 
          sysdate, 
          'sysdate + 2/24/60' );
--          'sysdate + 5/24/60' );
  end;
-----------------------------------------------------------------------
  procedure stop_draft_job
  is
      lJobNumber number;
  begin

      select job into lJobNumber
      from user_jobs
      where what = 'draft_list.try_to_pick();';
      
      dbms_job.remove( lJobNumber );
  end;
-----------------------------------------------------------------------
end;

/
--------------------------------------------------------
--  DDL for Package Body FA
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE PACKAGE BODY "NETFL"."FA" as

type string_table_500 is table of varchar2(500);

--------------------------------------------------------------------------------------------------------
  function get_fa_status 
    return number
  as
    lRetVal number;
  begin
  
    select IsFAOpen into lRetVal
    from tblLeagues l 
    where l.oid=const_funcs.c_DefaultLeagueId;
  
    return lRetVal;
  end;

--------------------------------------------------------------------------------------------------------
  function set_fa_status( pIsOpen number ) 
    return number
  as
  begin

    UPDATE tblLeagues
    SET IsFAOpen = pIsOpen
    WHERE oid=const_funcs.c_DefaultLeagueId;

    return 0;
  end;

--------------------------------------------------------------------------------------------------------
  procedure fetch_team_transactions( pTeamId tblTeams.oid%TYPE, pTransactions out basic_types.curvar_type ) 
  as
  begin
    
    open pTransactions for
      select oid,
             teamid,
             submitted,
             case
               when invalid = 1 then 'Invalid'
               when processed is not null then 'Processed'
               else 'Pending'
               end as status,
             fasummary,
             numtosign
      from tblFAs
      where teamid = pTeamId and submitted > (sysdate - 22)
      order by submitted desc;
  end;
--------------------------------------------------------------------------------------------------------
  function fetch_transaction_items( pTransactionId tblFAs.oid%TYPE, pTransactionType number, pTransactionItems out basic_types.curvar_type ) 
    return number
  as
  begin
  
    open pTransactionItems for
      select 
        fai.oid,
        p.FirstName || ' ' || p.LastName || ' ' || LTRIM(RTRIM(po.Position)) || ' ' || LTRIM(RTRIM(null_to_blanks( rt.TeamAbbreviation))) as Player,
        fai.playerid,
        pTransactionType
      from tblFAItems fai
        join tblPlayers p
          left outer join tblRealTeams rt
          on rt.oid = p.realteamid
          join tblPositions po
          on po.oid = p.positionid
        on p.oid = fai.playerid
      where fai.faid = pTransactionId and typeid = pTransactionType
      order by itemorder;
  
    return 0;
  end;
--------------------------------------------------------------------------------------------------------
  function get_next_ordernum( pTransactionID tblFAs.oid%TYPE, pTransactionType number ) 
    return number
  as
    lRetVal number;
  begin

    select itemorder+1 into lRetVal
    from( 
      select itemorder 
      from tblFAItems
      where faid = pTransactionId
        and typeid = pTransactionTYpe
      order by itemorder desc )
    where rownum = 1;

    return lRetVal;

    exception
      when NO_DATA_FOUND then return 1;
  end;
--------------------------------------------------------------------------------------------------------
  function set_number_to_sign( pTransactionId tblFAs.oid%TYPE, pNum number ) 
    return number
  as
  begin
  
    update tblFas
    set numtosign = pNum
    where oid = pTransactionId;
  
    return 0;
  end;

--------------------------------------------------------------------------------------------------------
  function get_number_to_sign( pTransactionId tblFAs.oid%TYPE ) 
    return number
  as
    lRetVal number;
  begin
  
    select numtosign into lRetVal
    from tblFAs
    where oid = pTransactionId;
  
    return lRetVal;
  end;
--------------------------------------------------------------------------------------------------------
  function oid_string_to_collection( pOids varchar2, pCollection in out number_table )
    return number
  as
  
    p xmlparser.Parser;
    xmldoc xmldom.DOMDocument;
    inputnodes xmldom.DOMNodeList;
    numnodes number(3);
    node xmldom.DomNode;
    
    lOid number;
  
  begin
  
    p := xmlparser.newParser;
    
    xmlparser.parseBuffer( p, pOids );
    xmldoc := xmlparser.getDocument( p );

    inputnodes := xmldom.getElementsByTagName( xmldoc, 'item' );
    numnodes := xmldom.getLength( inputnodes );
    for i in 0 .. numnodes - 1 loop
    
      node := xmldom.item( inputnodes, i );
      lOid := to_number( xmldom.getAttribute( xmldom.makeElement( node ), 'oid' ) );
      pCollection.extend();
      pCollection( pCollection.last() ) := lOid;
dbms_output.put_line( 'added ' || lOid );      
    end loop;
    
    xmldom.freeDocument( xmldoc );
    xmlparser.freeParser( p );
  
    return 0;
  end;
--------------------------------------------------------------------------------------------------------
  function update_fa_items( pTransactionId tblFAs.oid%TYPE, pOids varchar2, pTransactionType number ) 
    return number
  as
  
    lOids number_table;
    lTemp number;
    lStatus number;
    cursor lDBList( pFAId number, pTypeId number ) is
      select oid from tblFaItems where faid = pFAId and typeid = pTypeId;
  
  begin
  
    lOids := number_table();
    lStatus := oid_string_to_collection( pOids, lOids );
dbms_output.put_line( 'collection size is ' || lOids.count() );
    -- first, get the contents in order
    if lStatus = 0 then

      for rec in lDBList( pTransactionId, pTransactionType ) loop
dbms_output.put_line( 'looking for ' || rec.oid || ' in the collection' );
        if sf_number_table_contains( lOids, rec.oid ) <> 1 then
dbms_output.put_line( 'didnt find it!' );
          lStatus := sf_del_tblfaitems( rec.oid );
        end if;

      end loop;

    end if;
  
    -- now, if this is an ordered list, fix the ordering
    if lStatus = 0 and pTransactionType in ( c_SignPlayer, c_CutPlayer ) and lOids.count() > 1 then
    
      -- loop over the collection, setting the order of the corresponding
      -- records in the database
      for i in lOids.first .. lOids.last loop
        update tblFaItems
        set itemorder = i
        where oid = lOids(i);
      end loop;
    
    end if;
    
    update tblfas set submitted = sysdate where oid = pTransactionId;
    
    return lStatus;
  end;

--------------------------------------------------------------------------------------------------------
  function set_number_to_cut( pTransactionId tblFAs.oid%TYPE, pNum number ) 
    return number
  as
  begin
  
    update tblFas
    set numtocut = pNum
    where oid = pTransactionId;
  
    return 0;
  end;

--------------------------------------------------------------------------------------------------------
  function get_number_to_cut( pTransactionId tblFAs.oid%TYPE ) 
    return number
  as
    lRetVal number;
  begin
  
    select numtocut into lRetVal
    from tblFAs
    where oid = pTransactionId;
  
    return lRetVal;
  end;

--------------------------------------------------------------------------------------------------------
  function execute_cuts( pTransactionId tblFAs.oid%TYPE, pNumToCut number, pReason number )
    return number
  as
    cursor lCuts( pTransactionId tblFAs.oid%TYPE, pNumToCut number ) is
      select *
      from (
        select oid, playerid
        from tblFAItems
        where 
          faid = pTransactionId 
          and typeid = c_CutPlayer
          and executionresult is null
        order by itemorder )
      where rownum <= pNumToCut;
    
    lNumberActuallyCut number := 0;
      
  begin
  
    for rec in lCuts( pTransactionId, pNumToCut ) loop
    
      update tblplayers
      set teamid = null
      where oid = rec.playerid;
      
      update tblfaitems
      set executionresult = pReason
      where oid = rec.oid;
      
      lNumberActuallyCut := lNumberActuallyCut + 1;
    
    end loop;
  
    return lNumberActuallyCut;
  end;
--------------------------------------------------------------------------------------------------------
  function process_irs( pTransactionId tblFAs.oid%TYPE )
    return number
  as
    cursor lIRs( pTransactionId tblFAs.oid%TYPE ) is
      select playerid, oid
      from tblfaitems
      where faid = pTransactionId and typeid = c_IRPlayer
      order by itemorder;
  begin
  
    -- loop over the players and ir them
    for rec in lIRs( pTransactionId ) loop
    
      update tblplayers
      set isoninjuredreserve = 1
      where oid = rec.playerid;
      
      update tblfaitems
      set executionresult = c_ResultIRed
      where oid = rec.oid;
      
    end loop;
    
    return 0;
  end;
--------------------------------------------------------------------------------------------------------
  function process_activations( pTransactionId tblFAs.oid%TYPE )
    return number
  as
  
    cursor lPUPs( pTransactionId tblFAs.oid%TYPE ) is
      select fai.playerid, fai.oid, fa.teamid
      from tblfaitems fai
        join tblfas fa
        on fa.oid = fai.faid
      where fai.faid = pTransactionId and fai.typeid = c_PUPPlayer
      order by itemorder;
      
    lAvailSlots number := 0;
    lNumCut number := 0;
      
  begin
    
    for rec in lPUPS( pTransactionId ) loop
    
      -- do they have roster room?
      lAvailSlots := roster_limits.get_avail_multipurpose_slots( rec.teamid );
      if lAvailSlots >= 1 then
        
        -- they already have a roster slot available, execute it
        update tblplayers
        set weekoffpup = null
        where oid = rec.playerid;
          
        update tblfaitems
        set executionresult = c_ResultActivated
        where oid = rec.oid;
          
      else
        
        -- do they have a cut available?
        lNumCut := execute_cuts( pTransactionId, 1, c_ResultCutForActivation );
        if lNumCut < 1 then
          
          -- didn't have a cut available
          update tblFAItems
          set executionresult = c_ResultNotActivatedNoRoom
          where oid = rec.oid;
            
        else

          -- room has been made, activate          
          update tblplayers
          set weekoffpup = null
          where oid = rec.playerid;
          
          update tblfaitems
          set executionresult = c_ResultActivated
          where oid = rec.oid;            

        end if;

      end if;

    end loop;
    
    return 0;
  end;
--------------------------------------------------------------------------------------------------------
  function process_pups( pTransactionId tblFAs.oid%TYPE )
    return number
  as
  
    cursor lPUPs( pTransactionId tblFAs.oid%TYPE ) is
      select fai.playerid, fai.oid, fa.teamid
      from tblfaitems fai
        join tblfas fa
        on fa.oid = fai.faid
      where fai.faid = pTransactionId and fai.typeid = c_PUPPlayer
      order by itemorder;
      
    lPUPOpen number := 0;
    lWeekOffPup number := 0;
      
  begin
    -- determine # of pup slots open
    select count(p.oid) into lPUPOpen
    from tblPlayers p
      join tblTeams t
        join tblFAs fa
        on fa.teamid = t.oid
      on t.oid = p.teamid
    where weekoffpup is not null 
      and fa.oid = pTransactionId;
    
    -- determine the week they can come off pup
    lWeekOffPup := schedule.get_current_week() + roster_limits.c_PUPMinimum;
    if lWeekOffPup > 18 then
      lWeekOffPup := 18;
    end if;
    
    -- pup that many players
    for rec in lPUPS( pTransactionId ) loop
    
      -- do they have pup room?
      if lPUPOpen < roster_limits.c_PUPLimit then
        
        update tblplayers
        set weekoffpup = lWeekOffPup
        where oid = rec.playerid;
          
        update tblfaitems
        set executionresult = c_ResultPUPed
        where oid = rec.oid;

        lPUPOpen := lPUPOpen - 1;
      
      else
        
        -- no pup slots available
        update tblfaitems
        set executionresult = c_ResultPUPLimitReached
        where oid = rec.oid;
        
      end if;

    end loop;
    
    return 0;
  end;
--------------------------------------------------------------------------------------------------------
  function process_signings( pTransactionId tblFAs.oid%TYPE, pNumSignings number )
    return number
  as
  
    cursor lSignings( pTransactionId tblFAs.oid%TYPE, pNumToSign number ) is
      select *
      from (
        select fai.oid, fai.playerid, fa.teamid
        from tblFAItems fai
          join tblFAs fa
          on fa.oid = fai.faid
        where 
          fai.faid = pTransactionId 
          and fai.typeid = c_SignPlayer
          and fai.executionresult is null
        order by itemorder )
      where rownum <= pNumToSign;

    lTemp number := null;
    lNumCut number := 0;
    lAvailSlots number := 0;

  begin
  
    for rec in lSignings( pTransactionId, pNumSignings ) loop

      lTemp := null;

      -- is the player still available?
      select teamid into lTemp
      from tblPlayers
      where oid = rec.playerid;

      if lTemp is not null then
        
        -- player has been claimed already
        update tblfaitems
        set executionresult = c_ResultNotSignedNotAvailable
        where oid = rec.oid;
        
      else
      
        -- is there a roster spot available?
        lAvailSlots := roster_limits.get_avail_multipurpose_slots( rec.teamid );
        if lAvailSlots >= 1 then
          
          -- they already have a roster slot available, execute it
          update tblplayers
          set teamid = rec.teamid
          where oid = rec.playerid;
            
          update tblfaitems
          set executionresult = c_ResultSigned
          where oid = rec.oid;
            
        else
        
          -- no slot available, try to make one available
          lNumCut := execute_cuts( pTransactionId, 1, c_ResultCutForSigning );
          if lNumCut < 1 then
            
            -- didn't have a cut available
            update tblFAItems
            set executionresult = c_ResultNotSignedNoRoom
            where oid = rec.oid;
              
          else
  
            -- room has been made, sign          
            update tblplayers
            set teamid = rec.teamid
            where oid = rec.playerid;
            
            update tblfaitems
            set executionresult = c_ResultSigned
            where oid = rec.oid;            
  
          end if;
        
        end if;      
        
      end if;

    end loop;
  
    return 0;
  end;
--------------------------------------------------------------------------------------------------------
  function process_transactions( pCutOff date )
    return number
  as
    cursor lTransactions( pCutOff date ) is
      select f.oid, f.numtosign, f.numtocut
      from tblFAs f
        join tblteams t
        on t.oid = f.teamid
      where f.processed is null and f.submitted <= pCutOff
      order by t.waiverorder;
      
    lStatus number := 0;
    lDontCare number := 0;
  begin
  
    -- loop over all the transactions that need to be processed
    for rec in lTransactions( pCutOff ) loop
      -- process pups
      lStatus := process_pups( rec.oid );
      
      -- process irs
      if lStatus = 0 then
        lStatus := process_irs( rec.oid );
      end if;

      -- process "at least" cuts
      if lStatus = 0 then
        lDontCare := execute_cuts( rec.oid, rec.numtocut, c_ResultCut );
      end if;

      -- process activations
      if lStatus = 0 then
        lStatus := process_activations( rec.oid );
      end if;

      -- process signings
      if lStatus = 0 then
        lStatus := process_signings( rec.oid, rec.numtosign );
      end if;
      
    end loop;
  
    return lStatus;
  end;
--------------------------------------------------------------------------------------------------------
  function fetch_potential_activations( pTransactionId tblFAs.oid%TYPE, pTeamId tblTeams.oid%TYPE, pActivations out basic_types.curvar_type ) 
    return number
  as
  begin
    open pActivations for
      select 
        p.oid as playerid, 
        fai.oid as faitemid, 
        p.FirstName || ' ' || p.LastName || ' ' || LTRIM(RTRIM(po.Position)) || ' ' || LTRIM(RTRIM(rt.TeamAbbreviation)) as Player
      from tblPlayers p
         left outer join tblFAItems fai
         on fai.playerid = p.oid and fai.typeid = c_ActivatePlayer and fai.faid = pTransactionId 
         left outer JOIN tblRealTeams rt
         ON p.RealTeamId = rt.oid
         join tblPositions po
         on po.oid = p.positionid
      where 
        isoninjuredreserve = 1
        and p.teamid = pTeamId
        ;
      
    return 0;
  end;
--------------------------------------------------------------------------------------------------------
  function constant_signplayer return number
    as begin return c_SignPlayer; end;
  function constant_cutplayer  return number
    as begin return c_CutPlayer; end;
  function constant_irplayer   return number
    as begin return c_IRPlayer; end;
  function constant_activateplayer  return number
    as begin return c_ActivatePlayer; end;
  function constant_pupplayer  return number
    as begin return c_PupPlayer; end;
--------------------------------------------------------------------------------------------------------
procedure send_fa_mail( pTransactions string_table_500, pIRPUPJustifications string_table_500 )
as
  lMessageBuffer varchar2(32000);
begin
--  mail.send( constants.league_address, 'FA Transactions', lMessageBuffer );
null;
end;

--------------------------------------------------------------------------------------------------------
procedure process_fa( pAsOfDate date := sysdate ) as

  lTransactions string_table_500;
  lIRPUPJustifications string_table_500;
  lPlayersCut number;
  lPlayersSigned number;

begin

lTransactions := string_table_500();
lIRPUPJustifications := string_table_500();

-- determine max roster size right now

-- open cursor for the teams in selection order

-- loop on transactions (can be more than one per team per session!)
lPlayersCut := 0;
lPlayersSigned := 0;

    -- process IR transactions for this team
        -- fetch and loop on all IR transactions for this team
            -- if supporting material present, execute
            -- else reject

    -- process PUP transactions for this team
        -- fetch and loop on all PUP transactions for this team
            -- if supporting material present and right time of year and PUP room, execute
            -- else reject

    -- NOTE: need to validate cut...QB, ST, OL for example...
    -- process signings for this team
        -- while signings left and num signed < max signable loop
            -- if player available 
                -- if cut available, execute
                -- else reject
            -- else reject

    -- process mandatory cuts for this team
        -- while num cut < min to cut loop
            -- execute cut

-- send result email
send_fa_mail( lTransactions, lIRPUPJustifications );

end;

--------------------------------------------------------------------------------------------------------
function get_fa_summary( pTransactionId tblFAs.oid%type )
    return varchar2
as
    lRetVal varchar2(500);
    temp sys_refcursor;
begin
open temp for
select fi.*,
    case executionresult
        when fa.c_ResultUnknown then 'Unknown'
        when fa.c_ResultNotExecuted then 'Not executed'
        when fa.c_ResultActivated then 'Player activated'
        when fa.c_ResultPUPed then 'Player placed on PUP'
        when fa.c_ResultPUPLimitReached then 'Player not placed on PUP: PUP limit reached'
        when fa.c_ResultPUPNoRoom then 'Player not placed on PUP: PUP limit reached'
        when fa.c_ResultIRed then 'Player placed on IR'
        when fa.c_ResultSigned then 'Player signed'
        when fa.c_ResultCutForActivation then 'Player cut for PUP activation'
        when fa.c_ResultCutForSigning then 'Player cut for signing'
        when fa.c_ResultNotActivatedNoRoom then 'Player not activated from PUP: no room on roster'
        when fa.c_ResultCut then 'Player cut'
        when fa.c_ResultNotSignedNotAvailable then 'Player not signed: not available'
        when fa.c_ResultNotSignedNoRoom then 'Player not signed: no room on roster'
        end as result,
    p.player
from tblFAItems fi
    join vwprettyplayers p
    on p.playerid = fi.playerid
where fi.faid = 307
order by typeid, fi.itemorder;

    return lRetVal;
end;
-----------------------------------------------------------------------------------------------------------------  
  function get_num_pending_moves( pTeamid in tblTeams.oid%TYPE ) 
      return number
  as
      lRetVal number;
  begin
    select count(*) into lRetVal
    from tblFAs
    where teamid = pTeamid and processed is null;

    return lRetVal;
  end;
-----------------------------------------------------------------------------------------------------------------  

end;

/
--------------------------------------------------------
--  DDL for Package Body LINEUP
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE PACKAGE BODY "NETFL"."LINEUP" as

--------------------------------------------------------------------------------------------------------
  function fetch_current_lineup( pTeamId tblTeams.oid%TYPE, pLineup out basic_types.curvar_type )
    return number
  as  
    lGameId number;
  begin
  
    select g.oid into lGameId
    from tblGames g
      join tblWeeks w
      on w.oid = g.weekid
    where g.season = schedule.get_current_season 
      and w.week = schedule.get_current_week;
    
    return fetch_lineup_byteam_and_game( pTeamId, lGameId, pLineup );
    
  end;
--------------------------------------------------------------------------------------------------------
  function fetch_lineup_byteam_and_game(pTeamId in tblTeams.oid%TYPE, pGameId in tblGames.oid%TYPE, pPlayers out basic_types.curvar_type) 
    return number
  as
    lTemp number;
    lStatus number := 0;
  begin
  
    -- are there already lineup records for this week for this team?
    select count(*) into lTemp
    from tblLineups 
    where GameId=pGameId and TeamId=pTeamId;

    if lTemp = 0 then
      -- no lineup records; we will need to create them
      insert into tblLineups ( TeamId, PlayerId, Position, Status, GameId )
          ( select pTeamId, p.oid, null, 'I', pGameId 
            from tblPlayers p 
            where p.TeamId=pTeamId );
    else
      -- lineup records are present, make sure they are the right ones
      lStatus := delete_bad_lineup_recs( pGameId, pTeamId );
      if lStatus = 0 then
        lStatus := add_missing_lineup_recs( pGameId, pTeamId );
      end if;
    end if;
  
    open pPlayers for
      select
        p.oid as PlayerID, 
        l.oid as LineupID, 
        pg.Position, 
        p.FirstName, 
        p.LastName, 
        p.IsOnInjuredReserve,
        p.WeekOffPUP, 
        p.InjuryStatus,
        p.Injury,
        p.PracticeStatus,
        l.Status, 
        r.TeamAbbreviation, 
        r.ByeWeek,
        pa.AveragePoints,
        p.Starter,
        l.isHB,
        lineup.can_change_lineup_for_player(p.oid, g.WeekId) as CanChange,
        lineup.get_nfl_opponent( g.weekid, r.oid ) as opponent
      from tblPlayers p 
        inner join tblLineups l 
          join tblGames g
          on g.oid = pGameId
        on l.PlayerId=p.oid
        inner join tblPositions pg 
        on pg.oid=p.Positionid
        inner join tblRealTeams r 
        on r.oid=p.RealTeamId
        left outer join tblPlayerAverages pa 
        on pa.PlayerId=p.oid and pa.Season=g.Season
      where 
        p.TeamId=pTeamId 
        and l.GameId=pGameId
        and l.TeamId=pTeamId
      order by pg.SortOrder, r.TeamAbbreviation;
      
  return 0;
  
  end;
  
--------------------------------------------------------------------------------------------------------
  function fetch_lineups_byweek(pWeekId in tblWeeks.oid%TYPE, pSeason in number, pPlayers out basic_types.curvar_type) 
    return number
  as
  begin
  
    open pPlayers for
      select 
        p.oid, 
        l.oid, 
        pg.Position, 
        p.FirstName, 
        p.LastName, 
        p.IsOnInjuredReserve,
        p.InjuryStatus,
        p.WeekOffPUP,  
        l.Status, 
        r.TeamAbbreviation, 
        r.ByeWeek, 
        t.TeamAbbrev, 
        pg.SideOfBall
      from tblPlayers p 
           inner join tblLineups l 
           on l.PlayerId=p.oid
           inner join tblPositions pg 
           on pg.oid=p.Positionid
           inner join tblRealTeams r 
           on r.oid=p.RealTeamId
           inner join tblTeams t 
           on t.oid=l.TeamId
      where l.GameId in (   
        select g.oid
        from tblGames g 
          inner join tblweeks w 
          on w.oid=g.weekid 
        where w.Week=pWeekId and g.Season=pSeason )
      order by t.TeamAbbrev, pg.SortOrder;
    
    return 0;
  end;
  
--------------------------------------------------------------------------------------------------------
  function set_starter_status(pPlayerID in tblPlayers.oid%TYPE, pStatus in varchar2) 
    return number
  as
  begin
  
    update tblPlayers
    set starter = pStatus
    where oid = pPlayerId;
  
    return 0;
  end;
  
--------------------------------------------------------------------------------------------------------
  function get_lineup_status 
    return number
  as
    lRetVal number;
  begin
  
    select IsLineupOpen into lRetVal
    from tblLeagues l 
    where l.oid=const_funcs.c_DefaultLeagueId;
  
    return lRetVal;
  end;

--------------------------------------------------------------------------------------------------------
  function set_lineup_status( pIsOpen number ) 
    return number
  as
  begin
  
    update tblLeagues
    set IsLineupOpen = pIsOpen
    where oid = const_funcs.c_DefaultLeagueId;
  
    return 0;
  end;
  
--------------------------------------------------------------------------------------------------------
  function set_lineup_player_status(pLineupId in tblLineups.oid%TYPE, pStatus in varchar2) 
    return number
  as
  begin
    
    update tblLineups
    set status = pStatus
    where oid = pLineupId;
    
    return 0;
  end;
  
--------------------------------------------------------------------------------------------------------
  function set_lineup_ishb(pLineupId in tblLineups.oid%TYPE, pisHB in number) 
    return number
  as
  begin
    
    update tblLineups
    set ishb = pisHB
    where oid = pLineupId;
    
    return 0;
  end;
  
--------------------------------------------------------------------------------------------------------
  function delete_bad_lineup_recs( pGameId tblGames.oid%TYPE, pTeamId tblTeams.oid%TYPE ) 
    return number
  as
  begin
  
    delete from tblLineups
    where 
      teamid = pTeamId 
      and gameid = pGameId 
      and playerid not in 
        ( select oid from tblplayers where teamid = pTeamId and isoninjuredreserve=0 );
  
    return 0;
  end;
  
--------------------------------------------------------------------------------------------------------

  function add_missing_lineup_recs( pGameId tblGames.oid%TYPE, pTeamId tblTeams.oid%TYPE ) 
    return number
  as
  begin
  
    insert into tblLineups
    ( PlayerId, Status, GameId, TeamId )
    ( select p.oid, 'I', pGameId, pTeamId 
      from tblPlayers p
      where 
        teamid = pTeamId
        and p.oid not in 
          ( select l.playerid 
            from tblLineups l
            where 
              l.gameid = pGameId 
              and l.teamid = pTeamId ) );
              
    return 0;
  end;
  
--------------------------------------------------------------------------------------------------------
  function get_lineup_statistics( pTeamId tblLineups.TeamId%TYPE, pGameId tblLineups.GameId%TYPE) 
    return varchar2
  as
    lRetVal varchar2(2048);
    lTest number;
    lTest2 number;
  begin
  
    select NumStarters into lTest
    from vwLineupStats
    where GameId = pGameId and TeamId = pTeamId;    
    lRetVal := '<br>Num. Starters: ' || lTest || '<br><br>';
    
    select NumBackups into lTest
    from vwLineupStats
    where GameId = pGameId and TeamId = pTeamId;   
    if( lTest >19 ) then
        lRetVal := lRetVal || '<p style="color:red">Num. Backups: ' || lTest || ' (maximum of 19)</p><br>';
    else
        lRetVal := lRetVal || 'Num. Backups: ' || lTest || ' (maximum of 19)<br><br>';
    end if;

    select NumInactive into lTest
    from vwLineupStats
    where GameId = pGameId and TeamId = pTeamId;    
    lRetVal := lRetVal || 'Num. Inactive: ' || lTest || '<br><br>';
                  
    for positions in (select T.TeamAbbrev, F.Num, P.Position, F.SpecialType, F.PositionId                     
                      from tblFormationPositions F
                      inner join tblTeams T on (F.FormationId = T.OffensiveFormationId or F.FormationId = T.DefensiveFormationId)
                      left outer join tblPositions P on F.PositionId = P.oid
                      where T.oid = pTeamId)
    loop
      select COUNT(case when P.Positionid = positions.PositionId then 1 else null end) into lTest
      from tblPlayers P inner join tblLineups L on P.oid = L.PlayerId
      where L.GameId = pGameId and L.Status = 'S' and L.TeamId = pTeamId;
      
      if(positions.SpecialType is not null) then
          if(positions.SpecialType = 'HB') then
              select COUNT(case when Po.Position like '%TE%' or Po.Position like '%FB%' then 1 else null end) into lTest2
              from tblPlayers P 
                inner join tblLineups L 
                on P.oid = L.PlayerId
                join tblpositions po
                on po.oid = p.positionid
              where L.GameId = pGameId and L.Status = 'S' and L.TeamId = pTeamId and L.IsHB = 1;
          elsif(positions.SpecialType = 'LB') then
              select COUNT(case when Po.Position in ('LB', 'OLB', 'MLB', 'ILB') then 1 else null end) into lTest2
              from tblPlayers P 
                inner join tblLineups L 
                on P.oid = L.PlayerId
                join tblpositions po
                on po.oid = p.positionid
              where L.GameId = pGameId and L.Status = 'S' and L.TeamId = pTeamId;
          elsif(positions.SpecialType = 'MT') then
              select COUNT(case when Po.Position in ('NT', 'DT', 'DL') then 1 else null end) into lTest2
              from tblPlayers P 
                inner join tblLineups L 
                on P.oid = L.PlayerId
                join tblpositions po
                on po.oid = p.positionid
              where L.GameId = pGameId and L.Status = 'S' and L.TeamId = pTeamId;
          elsif(positions.SpecialType = 'DB') then
              select COUNT(case when Po.Position in ('DB', 'S', 'CB') then 1 else null end) into lTest2
              from tblPlayers P 
                inner join tblLineups L 
                on P.oid = L.PlayerId
                join tblpositions po
                on po.oid = p.positionid
              where L.GameId = pGameId and L.Status = 'S' and L.TeamId = pTeamId;
          end if;
            
          lTest := lTest - 1;    
          if(positions.Num != lTest2) then
              lRetVal := lRetVal || '<p style="color:red">Not starting the required number (' || positions.Num || ') of ' || positions.SpecialType || '</p><br>';
          else
              lRetVal := lRetVal || 'Starting the required number (' || positions.Num || ') of ' || positions.SpecialType || '<br><br>';
          end if;
      elsif (positions.Num != lTest) then
          lRetVal := lRetVal || '<p style="color:red">Not starting the required number (' || positions.Num || ') of ' || positions.Position || '</p><br>';
      else
          lRetVal := lRetVal || 'Starting the required number (' || positions.Num || ') of ' || positions.Position || '<br><br>';
      end if;
    end loop;

    select count(l.oid) into lTest
    from tbllineups l
        join tblplayers p
            join tblpositions po
            on po.oid = p.positionid
        on p.oid=l.playerid
    where po.sideofball='O' and po.position not in ('K','QB') and l.gameid=pGameId and l.teamid=pTeamId and l.status='S';
    if( lTest < 10 ) then
        lRetVal := lRetVal || '<p style="color:red">Not starting enough offensive players</p><br>';  
    elsif( lTest > 10 ) then
        lRetVal := lRetVal || '<p style="color:red">Starting too many offensive players</p><br>';  
    else
        lRetVal := lRetVal || 'Starting correct number of offensive players<br><br>';  
    end if;

    select count(l.oid) into lTest
    from tbllineups l
        join tblplayers p
            join tblpositions po
            on po.oid = p.positionid
        on p.oid=l.playerid
    where po.sideofball='D' and po.position not in ('P') and l.gameid=pGameId and l.teamid=pTeamId and l.status='S';
    if( lTest < 11 ) then
        lRetVal := lRetVal || '<p style="color:red">Not starting enough defensive players</p><br>';  
    elsif( lTest > 11 ) then
        lRetVal := lRetVal || '<p style="color:red">Starting too many defensive players</p><br>';  
    else
        lRetVal := lRetVal || 'Starting correct number of defensive players<br><br>';  
    end if;
    
    select NumP into lTest
    from vwLineupStats
    where GameId = pGameId and TeamId = pTeamId;  
    if(lTest != 1) then
        lRetVal := lRetVal || '<p style="color:red">Starting ' || lTest || ' punters instead of 1.</p><br>';
    else
        lRetVal := lRetVal || 'Starting 1 punter.<br><br>';  
    end if;
        
    select NumK into lTest
    from vwLineupStats
    where GameId = pGameId and TeamId = pTeamId;  
    if(lTest != 1) then
        lRetVal := lRetVal || '<p style="color:red">Starting ' || lTest || ' kickers instead of 1.</p><br>';
    else
        lRetVal := lRetVal || 'Starting 1 kicker.<br><br>';  
    end if;

    return lRetVal;
  end;

--------------------------------------------------------------------------------------------------------
  function fetch_lineup_bytmgame(pTeamId in tblTeams.oid%TYPE, pGameId in tblGames.oid%TYPE, pPlayers out basic_types.curvar_type) 
    return number
  as
    lStatus number := 0;
  begin
      open pPlayers for
      select *
      from tbllineups
      where TeamID = pTeamId and GameId = pGameId;
      return lStatus;
  end;
--------------------------------------------------------------------------------------------------------
  function can_change_lineup_for_player( pPlayerid in tblPlayers.oid%TYPE, pWeekId in tblNFLGames.WeekId%TYPE)
  return number
  as
    lKickoffTime date;
    lCanChange number := 0;
    
  begin
      begin
          select KickoffTime into lKickoffTime
          from tblNFLGames n 
          inner join tblPlayers p on p.RealTeamId in (n.HomeTeamId, n.VisitingTeamId)
          where p.oid=pPlayerId and n.WeekId=pWeekId;
      exception
          when no_data_found then
              lCanChange := 0;
      end;
      
      if(lKickoffTime > (sysdate)) then -- + (1/24) before daylight savings time...
          lCanChange := 1;
      end if;
      
      return lCanChange;
  end; 
-------------------------------------------------------------------------------------------------------- 
  function get_nfl_opponent( pWeekId tblWeeks.oid%TYPE, pTeamId tblRealTeams.oid%TYPE ) 
      return varchar2
  as
      lReturnVal varchar2(10);
      lGameId tblNFLGames.oid%TYPE;
  begin
  
      select oid into lGameId
      from tblNFLGames
      where ( visitingteamid = pTeamId or hometeamid = pTeamId ) 
          and weekid = pWeekId;
  
      select case
             when isvisiting = 0 then ' @ ' || teamabbrev 
             else ' vs. ' || teamabbrev end 
             into lReturnVal
      from vwNormalizedNFLGames
      where weekid = pWeekId and gameid = lGameId and teamid != pTeamId;
  
      return lReturnVal;
  end;
-------------------------------------------------------------------------------------------------------- 
-------------------------------------------------------------------------------------------------------- 
end;

/
--------------------------------------------------------
--  DDL for Package Body LOG
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE PACKAGE BODY "NETFL"."LOG" as

--------------------------------------------------------------------------------------------------------
  function fetch_logs(pLogs out basic_types.curvar_type) 
    return number
  as
  begin
  
    open pLogs for
      select *
      from tblLogEntries
      order by WhenOccured DESC;
  
    return 0;
  end;
  
--------------------------------------------------------------------------------------------------------
  function fetch_logs_bysubmitter(pSubmitter in tblLogEntries.submitter%TYPE, pLogs out basic_types.curvar_type) 
    return number
  as
  begin
  
    open pLogs for
      select *
      from tblLogEntries
      where submitter = pSubmitter
      order by WhenOccured desc;
  
    return 0;
  end;

--------------------------------------------------------------------------------------------------------
  function fetch_logs_bydescription(pDesc in tblLogEntries.description%TYPE, pLogs out basic_types.curvar_type) 
    return number
  as
  begin

    open pLogs for
      select *
      from tblLogEntries
      where description = pDesc
      order by WhenOccured desc;

    return 0;
  end;

--------------------------------------------------------------------------------------------------------
  function fetch_logs_bydaterange(pStartDate in tblLogEntries.whenoccured%TYPE, pEndDate in tblLogEntries.whenoccured%TYPE, pLogs out basic_types.curvar_type) 
    return number
  as
  begin

    open pLogs for
      select *
      from tblLogEntries
      where 
        whenoccured between pStartDate and pEndDate
      order by WhenOccured desc;

    return 0;
  end;

--------------------------------------------------------------------------------------------------------
end;

/
--------------------------------------------------------
--  DDL for Package Body MAIL
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE PACKAGE BODY "NETFL"."MAIL" is

    procedure send(
        pRecipients varchar2,
        pSubject varchar2,
        pBody varchar2,
        pSender varchar2 ) 
    is
    
      lMailConnection utl_smtp.connection; 
      lSender varchar2(200);
      lSenderAddress varchar2(200);
      lCount number;
      lAddress varchar2(200) := pRecipients;
    
    begin
        if (pSender = 'draft') then
           lSender := constants.cReturnDraftName;
           lSenderAddress := constants.cReturnDraftAddress;
        elsif (pSender = 'trade') then
           lSender := constants.cReturnTradesName;
           lSenderAddress := constants.cReturnTradesAddress;
        elsif (pSender = 'lineup') then     
           lSender := constants.cReturnLineupName;
           lSenderAddress := constants.cReturnLineupAddress;
        else
           lSender := 'NetFL';
           lSenderAddress := 'abc@maelstrom.cc';
        end if;
                       
        lMailConnection := utl_smtp.open_connection( constants.cMailHost, constants.cMailPort );
        utl_smtp.helo( lMailConnection, constants.cMyDomain );
        utl_smtp.mail( lMailConnection, lSenderAddress ); 

        lCount := instr(lAddress, ',');
    
        loop   
            exit when (lCount = 0);
            utl_smtp.rcpt( lMailConnection, substr(lAddress, 0, lCount - 1) ); 
            lAddress := substr(lAddress, lCount + 1);                                
            lCount := instr(lAddress, ',');
        end loop;
    
        utl_smtp.rcpt( lMailConnection, lAddress );  
            
        utl_smtp.open_data( lMailConnection );
        utl_smtp.write_data( lMailConnection, 'From: ' || lSender || ' <' || lSenderAddress || '>' || constants.cNewLine );
        utl_smtp.write_data( lMailConnection, 'To: ' || pRecipients || constants.cNewLine );
        utl_smtp.write_data( lMailConnection, 'Subject: ' || pSubject || constants.cNewLine );
        utl_smtp.write_data( lMailConnection, pBody );
        utl_smtp.close_data( lMailConnection );
        utl_smtp.quit( lMailConnection );
    end;

end;

/
--------------------------------------------------------
--  DDL for Package Body NEWS
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE PACKAGE BODY "NETFL"."NEWS" as

  function fetch_news(pNews out basic_types.curvar_type) 
    return number
  as
  begin
  
    open pNews for
      select *
      from tblNews
      order by WhenSubmitted desc;
  
    return 0;
  end;

  function fetch_latest_news(pNews out basic_types.curvar_type) 
    return number
  as
  begin
  
    open pNews for
      select *
      from tblNews
      where WhenSubmitted >= sysdate - interval '99' day
      order by WhenSubmitted desc;
  
    return 0;
  end;

end;

/
--------------------------------------------------------
--  DDL for Package Body ONEOFFS
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE PACKAGE BODY "NETFL"."ONEOFFS" 

-- ATTENTION!
-- Don't run these without a good reason ... as the name implies,
-- they were to be run once, but are colllected here just in case
-- and to reflect on the beautiful pl/sql we write for this site...

as

procedure pop_player_history_w_trades as

begin

  -- loop through all the trade items for succesfully executed trades
  for tradeitem in ( 
    select t.oid as tradeid, tradedate, receivingteam, sendingteam, rt.teamabbrev as receivingteamabv, st.teamabbrev as sendingteamabv, playerid
    from tbltrades t
      join tbltradeitems ti
        join tblteams rt
        on rt.oid = ti.receivingteam
        join tblteams st
        on st.oid = ti.sendingteam
      on ti.tradeid = t.oid
    where announced = 1 and playerid is not null
    )
  loop

    -- acquired (trade) = 4
    -- yes, i know it's stupid to put the trade url in here ... when our 
    -- hourly rate for netfl programming rises above 0.00/hour, i'll fix it
    insert into tblplayerhistory
    ( recorddate, playerid, historytypeid, actingteamid, narrative )
    values
    ( tradeitem.tradedate, tradeitem.playerid, 4, tradeitem.receivingteam, '<a href="/cgi-bin/trade.pl?TradeID=' || tradeitem.tradeid || '">Traded</a> from ' || tradeitem.sendingteamabv || ' to ' || tradeitem.receivingteamabv );
  
  end loop;
end;

procedure pop_player_history_w_draft as

begin

  -- loop through all draft picks ever made
  for pick in (
    select playerid, owningteamid, pickdue, cacheddescription, pickround, position
    from tbldraftpicks
    where playerid is not null
    )    
  loop
  
    --dbms_output.put_line( 'playerid: ' || pick.playerid );
  
    -- drafted = 1
    INSERT INTO tblplayerhistory
    ( recorddate, playerid, historytypeid, actingteamid, narrative )
    VALUES
    ( pick.pickdue, pick.playerid, 1, pick.owningteamid, 'Drafted at R' || pick.pickround || 'P' || pick.position || ' as ' || pick.cacheddescription );
  
  end loop;

end;

procedure pop_player_history_w_protects as

begin

  -- loop through all draft picks ever made
  for protect in (
    select playerid, season, teamid
    from tblprotectedplayers
    )    
  loop
  
    -- protected = 5
    INSERT INTO tblplayerhistory
    ( playerid, historytypeid, actingteamid, recorddate )
    VALUES
    ( protect.playerid, 5, protect.teamid, to_date( '7/18/' || protect.season, 'MM/DD/YYYY' ) );
  
  end loop;

end;

end;

/
--------------------------------------------------------
--  DDL for Package Body OWNER
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE PACKAGE BODY "NETFL"."OWNER" as

--------------------------------------------------------------------------------------------------------
  function fetch_owners(pOwners out basic_types.curvar_type) 
    return number
  as 
  begin
  
    open pOwners for
        SELECT 
          o.*,
          t.TeamName,
          t.TeamAbbrev
        FROM tblOwners o 
          INNER JOIN tblTeams t
          ON o.TeamId = t.oid
        WHERE o.OwnerName <> 'Admin User'
        ORDER BY o.OwnerName,t.TeamName;
  
    return 0;
  end;
  
--------------------------------------------------------------------------------------------------------
  function fetch_owner_byid(pOwnerId in tblOwners.oid%TYPE, pOwners out basic_types.curvar_type) 
    return number
  as 
  begin

    open pOwners for
      SELECT 
        o.*,
        s.Username,
        s.Password
      FROM tblOwners o 
        INNER JOIN tblSecurity s
        ON o.oid = s.OwnerId
      WHERE o.oid = pOwnerId;

    return 0;
  end;
  
--------------------------------------------------------------------------------------------------------
  function fetch_owner_byuserid(pUsername in tblSecurity.username%TYPE, pOwners out basic_types.curvar_type) 
    return number
  as 
  begin

    open pOwners for
      SELECT 
        O.OwnerName, 
        O.PrimaryEmail, 
        O.AlternateEmail, 
        O.StreetAddress, 
        O.City, 
        O.State, 
        O.Country, 
        O.HomePhone, 
        O.WorkPhone, 
        O.Page,
        S.Username,
        O.TeamId,
        S.IsOC,
        O.oid,
        O.Notes
      FROM tblOwners O 
        inner join tblSecurity S 
        on O.oid=S.OwnerId
        WHERE S.Username=pUsername;
  
    return 0;
  end;
  
--------------------------------------------------------------------------------------------------------
  function fetch_owners_byteam(pTeamId in tblTeams.oid%TYPE, pOwners out basic_types.curvar_type) 
    return number
  as 
  begin
  
    open pOwners for
      select 
        o.*,
        Username
      from tblOwners o
        join tblSecurity S
        on o.oid = s.ownerid
      where teamid = pTeamId
      order by isprimary desc, username asc;
  
    return 0;
  end;
  
--------------------------------------------------------------------------------------------------------
  function fetch_team_byuserid(pUsername in tblSecurity.username%TYPE, pTeam out basic_types.curvar_type) 
    return number
  as 
  begin
    
    open pTeam for
      select o.teamid, t.teamabbrev
      from tblSecurity s
        join tblOwners o
          join tblTeams t
          on t.oid = o.teamid
        on s.ownerid = o.oid
      where s.username = pUsername;
  
    return 0;
  end;
  
--------------------------------------------------------------------------------------------------------
end;

/
--------------------------------------------------------
--  DDL for Package Body PICKEM
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE PACKAGE BODY "NETFL"."PICKEM" as
-------------------------------------------------------------------------------------------------------- 
procedure generate_netfl_pickem
as
  lPickemType tblpickemtypes.oid%type;
begin  
  select oid into lPickemType
  from tblpickemtypes
  where tblpickemtypes.name = 'NetFL';
  
  for game in (select oid, weekid
               from tblgames
               where season = schedule.get_current_season()
               order by oid) loop
    insert into tblpickemgames (pickemtypeid, gameid, weekid)
    values (lPickemType, game.oid, game.weekid);
  end loop;
end;
-------------------------------------------------------------------------------------------------------- 
procedure generate_nfl_pickem
as
  lPickemType tblpickemtypes.oid%type;
begin  
  select oid into lPickemType
  from tblpickemtypes
  where tblpickemtypes.name = 'NFL';
  
  for game in (select ng.oid, ng.weekid
               from tblnflgames ng
               inner join tblweeks w on w.oid=ng.weekid
               where season = schedule.get_current_season()
               order by oid) loop
    insert into tblpickemgames (pickemtypeid, gameid, weekid)
    values (lPickemType, game.oid, game.weekid);
  end loop;
end;
--------------------------------------------------------------------------------------------------------
procedure fetch_netfl_pickem_by_week(pWeekID in tblPickemGames.WeekId%TYPE, pGames out basic_types.curvar_type) 
as
  lPickemType tblpickemtypes.oid%type;
begin
  select oid into lPickemType
  from tblpickemtypes
  where tblpickemtypes.name = 'NetFL';
  
  open pGames for
	select pg.oid as PickemGameId,
	       spread,
	       g.hometeamid,
	       g.visitorteamid,
	       t1.teamname as home,
	       t2.teamname as visitor,
	       g.winningteamid,
	       g.homescore,
	       g.awayscore as visitorscore
	from tblpickemgames pg
	  inner join tblgames g on g.oid = pg.gameid
	  inner join tblteams t1 on t1.oid = g.hometeamid
	  inner join tblteams t2 on t2.oid = g.visitorteamid
	where pg.pickemtypeid = lPickemType and pg.weekid = pWeekID;
end;
  
-------------------------------------------------------------------------------------------------------- 
procedure fetch_nfl_pickem_by_week(pWeekID in tblPickemGames.WeekId%TYPE, pGames out basic_types.curvar_type) 
as
  lPickemType tblpickemtypes.oid%type;
begin
  select oid into lPickemType
  from tblpickemtypes
  where tblpickemtypes.name = 'NFL';
  
  open pGames for
	select pg.oid as PickemGameId,
	       spread,
	       g.hometeamid,
	       g.visitingteamid as visitorteamid,
	       t1.teamname as home,
	       t2.teamname as visitor,
	       g.winningteamid,
	       g.homescore,
	       g.visitorscore	       
	from tblpickemgames pg
	  inner join tblnflgames g on g.oid = pg.gameid
	  inner join tblrealteams t1 on t1.oid = g.hometeamid
	  inner join tblrealteams t2 on t2.oid = g.visitingteamid
	where pg.pickemtypeid = lPickemType and pg.weekid = pWeekID;
end;

-------------------------------------------------------------------------------------------------------- 
procedure fetch_pickem_by_week(pType in tblPickemTypes.Name%type, pWeekID in tblPickemGames.WeekId%TYPE, pGames out basic_types.curvar_type) 
as
begin
  if(pType = 'NetFL') then
    fetch_netfl_pickem_by_week(pWeekID, pGames);
  elsif(pType = 'NFL') then
    fetch_nfl_pickem_by_week(pWeekID, pGames);
  end if;
end;
  
-------------------------------------------------------------------------------------------------------- 
procedure fetch_netfl_entries_for_team(pTeamId in tblPickemEntries.TeamID%type, pWeekID in tblPickemGames.WeekId%TYPE, pGames out basic_types.curvar_type) 
as
  lPickemType tblpickemtypes.oid%type;
begin
  select oid into lPickemType
  from tblpickemtypes
  where tblpickemtypes.name = 'NetFL';
  
  open pGames for
	select pg.oid as PickemGameId,
	       spread,
	       g.hometeamid,
	       g.visitorteamid,
	       t1.teamname as home,
	       t2.teamname as visitor,
	       t1.teamabbrev as homeabbr,
	       t2.teamabbrev as visitorabbr,	       
	       g.winningteamid,
	       g.homescore,
	       g.awayscore as visitorscore,
	       pe.selection,
	       pe.tiebreaker
	from tblpickemgames pg
	  inner join tblgames g on g.oid = pg.gameid
	  inner join tblteams t1 on t1.oid = g.hometeamid
	  inner join tblteams t2 on t2.oid = g.visitorteamid
	  left outer join tblpickementries pe on pe.pickemgameid = pg.oid and pe.teamid = pTeamId
	where pg.pickemtypeid = lPickemType and pg.weekid = pWeekID;
end;
  
-------------------------------------------------------------------------------------------------------- 
procedure fetch_nfl_entries_for_team(pTeamId in tblPickemEntries.TeamID%type, pWeekID in tblPickemGames.WeekId%TYPE, pGames out basic_types.curvar_type) 
as
  lPickemType tblpickemtypes.oid%type;
begin
  select oid into lPickemType
  from tblpickemtypes
  where tblpickemtypes.name = 'NFL';
  
  open pGames for
	select pg.oid as PickemGameId,
	       spread,
	       g.hometeamid,
	       g.visitingteamid as visitorteamid,
	       t1.teamname as home,
	       t2.teamname as visitor,
	       t1.teamabbreviation as homeabbr,
	       t2.teamabbreviation as visitorabbr,
	       g.winningteamid,
	       g.homescore,
	       g.visitorscore,
	       pe.selection,
	       pe.tiebreaker	       
	from tblpickemgames pg
	  inner join tblnflgames g on g.oid = pg.gameid
	  inner join tblrealteams t1 on t1.oid = g.hometeamid
	  inner join tblrealteams t2 on t2.oid = g.visitingteamid  
	  left outer join tblpickementries pe on pe.pickemgameid = pg.oid and pe.teamid = pTeamId
	where pg.pickemtypeid = lPickemType and pg.weekid = pWeekID
    order by g.kickofftime;
end;
  
--------------------------------------------------------------------------------------------------------      
procedure fetch_entries_for_team(pType in tblPickemTypes.Name%type, pTeamId in tblPickemEntries.TeamID%type, pWeekID in tblPickemGames.WeekId%TYPE, pGames out basic_types.curvar_type)
as
begin
  if(pType = 'NetFL') then
    fetch_netfl_entries_for_team(pTeamId, pWeekID, pGames);
  elsif(pType = 'NFL') then
    fetch_nfl_entries_for_team(pTeamId, pWeekID, pGames);
  end if;
end;    

-------------------------------------------------------------------------------------------------------- 
procedure fetch_weekly_netfl_winners(pSeason in tblgames.Season%Type, pResults out basic_types.curvar_type)
as  
  lPickemType tblpickemtypes.oid%type;
begin
  select oid into lPickemType
  from tblpickemtypes
  where tblPickemTypes.Name = 'NetFL'; 
  
  open pResults for
 	select weekid, week, team, correct, total, tiebreaker, tbdelta, round (correct / total, 3) as pct
    from (select w.oid as weekid,
                 w.weeknumber as week,
                 t.teamabbrev as team,
                 sum(case when (selection = winningteamid) then 1 else 0 end) as correct,
                 count(selection) as total,
                 pe.tiebreaker,
                 abs(pe.tiebreaker - pg.tiebreaker) as tbdelta,
                 rank() over(partition by w.weeknumber
                             order by sum(case when (selection = winningteamid) then 1 else 0 end) desc,
                                      abs(pe.tiebreaker - pg.tiebreaker)) as winner
          from tblpickementries pe
          inner join tblpickemgames pg on pg.oid = pe.pickemgameid
		  inner join tblgames g on pg.gameid = g.oid and g.winningteamid is not null
		  inner join tblteams t on t.oid = pe.teamid
		  inner join tblweeks w on w.oid = g.weekid
		  where g.season = pSeason and pg.pickemtypeid = lPickemType
		  group by w.oid, w.weeknumber, pe.teamid, t.teamabbrev, pe.tiebreaker, pg.tiebreaker
		  order by w.weeknumber, correct desc, abs(pe.tiebreaker - pg.tiebreaker))
	where winner = 1;
end;

-------------------------------------------------------------------------------------------------------- 
procedure fetch_weekly_nfl_winners(pSeason in tblgames.Season%Type, pResults out basic_types.curvar_type)
as  
  lPickemType tblpickemtypes.oid%type;
begin
  select oid into lPickemType
  from tblpickemtypes
  where tblPickemTypes.Name = 'NFL'; 
  
  open pResults for
 	select weekid, week, team, correct, total, tiebreaker, tbdelta, round (correct / total, 3) as pct
    from (select w.oid as weekid,
                 w.weeknumber as week,
                 t.teamabbrev as team,
                 sum(case when (selection = winningteamid) then 1 else 0 end) as correct,
                 count(selection) as total,
                 pe.tiebreaker,
                 abs(pe.tiebreaker - pg.tiebreaker) as tbdelta,
                 rank() over(partition by w.weeknumber
                             order by sum(case when (selection = winningteamid) then 1 else 0 end) desc,
                                      abs(pe.tiebreaker - pg.tiebreaker)) as winner
          from tblpickementries pe
          inner join tblpickemgames pg on pg.oid = pe.pickemgameid
		  inner join tblnflgames g on pg.gameid = g.oid and g.winningteamid is not null
		  inner join tblteams t on t.oid = pe.teamid
		  inner join tblweeks w on w.oid = g.weekid
		  where w.season = pSeason and pg.pickemtypeid = lPickemType
		  group by w.oid, w.weeknumber, pe.teamid, t.teamabbrev, pe.tiebreaker, pg.tiebreaker
		  order by w.weeknumber, correct desc, abs(pe.tiebreaker - pg.tiebreaker))
	where winner = 1;
end;

-------------------------------------------------------------------------------------------------------- 
procedure fetch_weekly_winners(pType tblPickemTypes.Name%type, pSeason in tblgames.Season%Type, pResults out basic_types.curvar_type)
as  
begin
  
  if(pType = 'NetFL') then
    fetch_weekly_netfl_winners(pSeason, pResults);
  elsif(pType = 'NFL') then
    fetch_weekly_nfl_winners(pSeason, pResults);
  end if;
end; 

-------------------------------------------------------------------------------------------------------- 
procedure fetch_netfl_summary(pSeason in tblgames.Season%Type, pResults out basic_types.curvar_type)
as  
  lPickemType tblpickemtypes.oid%type;
begin
  select oid into lPickemType
  from tblpickemtypes
  where tblPickemTypes.Name = 'NetFL';
  
  open pResults for
 	select count(week) as played,
 	       sum(case when winner = 1 then 1 else 0 end) as won,
 	       team,
 	       sum(correct) as correct,
 	       sum(total) as total,
 	       round(sum(correct) / sum(total), 3) as pct
    from (select w.weeknumber as week,
                 t.teamabbrev as team,
                 sum(case when (selection = winningteamid) then 1 else 0 end) as correct,
                 count(selection) as total,
                 pe.tiebreaker,
                 abs(pe.tiebreaker - pg.tiebreaker) as tbdelta,
                 rank() over(partition by w.weeknumber
                             order by sum(case when (selection = winningteamid) then 1 else 0 end) desc,
                                      abs(pe.tiebreaker - pg.tiebreaker)) as winner
          from tblpickementries pe
          inner join tblpickemgames pg on pg.oid = pe.pickemgameid
		  inner join tblgames g on pg.gameid = g.oid and g.winningteamid is not null
		  inner join tblteams t on t.oid = pe.teamid
		  inner join tblweeks w on w.oid = g.weekid
		  where g.season = pSeason and pg.pickemtypeid = lPickemType
		  group by w.weeknumber, pe.teamid, t.teamabbrev, pe.tiebreaker, pg.tiebreaker
		  order by w.weeknumber, correct desc, abs(pe.tiebreaker - pg.tiebreaker))
    group by team
    order by pct desc; 
end;
-------------------------------------------------------------------------------------------------------- 
procedure fetch_nfl_summary(pSeason in tblgames.Season%Type, pResults out basic_types.curvar_type)
as  
  lPickemType tblpickemtypes.oid%type;
begin
  select oid into lPickemType
  from tblpickemtypes
  where tblPickemTypes.Name = 'NFL';
  
  open pResults for
 	select count(week) as played,
 	       sum(case when winner = 1 then 1 else 0 end) as won,
 	       team,
 	       sum(correct) as correct,
 	       sum(total) as total,
 	       round(sum(correct) / sum(total), 3) as pct
    from (select w.weeknumber as week,
                 t.teamabbrev as team,
                 sum(case when (selection = winningteamid) then 1 else 0 end) as correct,
                 count(selection) as total,
                 pe.tiebreaker,
                 abs(pe.tiebreaker - pg.tiebreaker) as tbdelta,
                 rank() over(partition by w.weeknumber
                             order by sum(case when (selection = winningteamid) then 1 else 0 end) desc,
                                      abs(pe.tiebreaker - pg.tiebreaker)) as winner
          from tblpickementries pe
          inner join tblpickemgames pg on pg.oid = pe.pickemgameid
		  inner join tblnflgames g on pg.gameid = g.oid and g.winningteamid is not null
		  inner join tblteams t on t.oid = pe.teamid
		  inner join tblweeks w on w.oid = g.weekid
		  where w.season = pSeason and pg.pickemtypeid = lPickemType
		  group by w.weeknumber, pe.teamid, t.teamabbrev, pe.tiebreaker, pg.tiebreaker
		  order by w.weeknumber, correct desc, abs(pe.tiebreaker - pg.tiebreaker))
    group by team
    order by pct desc; 
end;

-------------------------------------------------------------------------------------------------------- 
procedure fetch_summary(pType tblPickemTypes.Name%type, pSeason in tblgames.Season%Type, pResults out basic_types.curvar_type)
as  
begin
  
  if(pType = 'NetFL') then
    fetch_netfl_summary(pSeason, pResults);
  elsif(pType = 'NFL') then
    fetch_nfl_summary(pSeason, pResults);
  end if;
end; 

-------------------------------------------------------------------------------------------------------- 
function cannot_update_pickem(pWeekID in tblNFLGames.WeekId%TYPE)
return number
as
  lRetVal number;
begin
  select count(oid) into lRetVal
  from tblnflgames  
  where weekid=pWeekID and kickofftime < sysdate;
  
  return lRetVal;
end;                                                                                          

--------------------------------------------------------------------------------------------------------        
procedure set_pickem_for_team(pTeamId in tblPickemEntries.TeamID%type, pGameID in tblPickemGames.oid%TYPE, pSelection in tblPickemEntries.selection%TYPE, pTiebreaker in tblPickemEntries.tiebreaker%TYPE)
as
  lTemp tblPickemEntries.oid%type;
begin
  select oid into lTemp
  from tblPickemEntries
  where TeamId = pTeamId and PickemGameId = pGameID;
      
  update tblPickemEntries
  set Selection = pSelection, Tiebreaker = pTiebreaker
  where oid = lTemp;
      
exception
  when no_data_found then
    insert into tblPickemEntries
    ( TeamId, PickemGameId, Selection, Tiebreaker)
    values( pTeamId, pGameID, pSelection, pTiebreaker);
end;    
--------------------------------------------------------------------------------------------------------        
procedure set_nfl_score(pSeason in tblWeeks.Season%type, pWeek in tblWeeks.WeekNumber%type, pVisitorScore in tblNFLGames.VisitorScore%type, pVisitingTeam in tblRealTeams.TeamName%type, pHomeScore in tblNFLGames.HomeScore%type, pHomeTeam in tblRealTeams.TeamName%type)
as
  lHTID tblRealTeams.oid%type;  
  lVTID tblRealTeams.oid%type;
  lWinnerID tblRealTeams.oid%type;
  lWeekID tblWeeks.oid%type;
begin
  select oid into lHTID
  from tblRealTeams
  where TeamName = pHomeTeam;
  
  select oid into lVTID
  from tblRealTeams
  where TeamName = pVisitingTeam;
  
  if(pVisitorScore > pHomeScore) then
    lWinnerID := lVTID;
  else
    lWinnerID := lHTID;
  end if;
  
  select oid into lWeekID
  from tblWeeks
  where Season = pSeason and WeekNumber = pWeek;
      
  update tblNFLGames
  set WinningTeamId = lWinnerID, HomeScore = pHomeScore, VisitorScore = pVisitorScore
  where WeekID = lWeekID and HomeTeamId = lHTID and VisitingTeamId = lVTID;
end;    
-------------------------------------------------------------------------------------------------------- 
procedure set_pickem_tiebreaker( pWeekId tblWeeks.oid%TYPE )
as
    lTieBreaker number;
    lTieBreakerGame tblNFLGames.oid%TYPE;
begin

    select oid into lTieBreakerGame
    from tblNFLGames
    where weekid = pWeekId
    order by kickofftime desc
    fetch first 1 row only;

    select homescore + visitorscore into lTieBreaker
    from tblNFLGames
    where oid = lTieBreakerGame;
    
    update tblpickemgames
    set tiebreaker = lTieBreaker
    where weekid = pWeekId;
    
end;    

end;

/
--------------------------------------------------------
--  DDL for Package Body PLAYER
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE PACKAGE BODY "NETFL"."PLAYER" as

--------------------------------------------------------------------------------------------------------
  function fetch_player_byid(pPlayerId in tblPlayers.oid%TYPE, pPlayer out sys_refcursor) 
    return number
  as
  begin
    
    open pPlayer for
      SELECT 
        p.*,
        p.FirstName || ' ' || p.LastName || ' ' || LTRIM(RTRIM(po.Position)) || ' ' || LTRIM(RTRIM(rt.TeamAbbreviation)) as Player,
        po.position as position,
        p.positionid,
        case when p.PositionId in (2, 3, 4, 28, 22, 27, 25, 40) then 1 else 0 end as ShowBlocking,
        p.CBSId,
        p.GSIS
      FROM tblPlayers  p 
        left outer JOIN tblRealTeams rt
        ON p.RealTeamId = rt.oid
        join tblPositions po
        on po.oid = p.positionid
      WHERE p.oid = pPlayerId;
  
    return 0;
  end;
  
--------------------------------------------------------------------------------------------------------
  function get_pretty_player_by_id( pPlayerId in tblPlayers.oid%TYPE ) 
    return varchar
  as
    lReturnVal varchar(150);
  begin
      SELECT 
        p.FirstName || ' ' || p.LastName || ' ' || LTRIM(RTRIM(po.Position)) || ' ' || LTRIM(RTRIM(rt.TeamAbbreviation)) as Player
          into lReturnVal
      FROM tblPlayers  p 
        left outer JOIN tblRealTeams rt
        ON p.RealTeamId = rt.oid
        join tblPositions po
        on po.oid = p.positionid
      WHERE p.oid = pPlayerId;
      
      return lReturnVal;
  end;

--------------------------------------------------------------------------------------------------------
  function fetch_players_byteam(pTeamID in tblTeams.oid%TYPE, pPlayers out sys_refcursor) 
    return number
  as
  begin
    
    open pPlayers for
      select 
        t.TeamAbbrev, 
        p.FirstName, 
        p.LastName, 
        g.Position, 
        r.TeamAbbreviation, 
        r.oid as NFLTeamId,
        r.ByeWeek, 
        p.IsOnInjuredReserve, 
        p.oid, 
        p.WeekOffPUP,
        pa.Season,
        pa.Games,
        pa.AveragePoints,
        pa.stddev,
        case
          when playerscore is null and blockingpoints is null then null
          else nvl(playerscore,0) + nvl(blockingpoints,0) end as LastScore,
        p.Starter,
        p.InjuryStatus,
        p.Injury,
        p.PracticeStatus,
        LTRIM(RTRIM(p.FirstName)) || ' ' || LTRIM(RTRIM(p.LastName)) || ' ' || LTRIM(RTRIM(g.Position)) || ' ' || LTRIM(RTRIM(r.TeamAbbreviation)) as Player,
        case 
          when pp.oid is not null then 1
          else 0 end as Protected 
      from tblPlayers p
        join tblTeams t
        on t.oid=p.TeamId
        left outer join tblRealTeams r
        on r.oid=p.RealTeamId
        join tblPositions g
        on g.oid=p.Positionid
        left outer join tblPlayerAverages pa
        on pa.PlayerId=p.oid and pa.season=schedule.get_stat_season()
        left outer join tblProtectedPlayers pp
        on pp.playerid = p.oid and pp.season = schedule.get_draft_season() and pp.TeamId = pTeamId
        left outer join tblperformances pe
        on pe.playerid=p.oid and pe.weekid=schedule.get_last_weekid()
    where p.TeamId=pTeamId 
      order by g.SortOrder, p.LastName, p.FirstName;
      
  return 0;
  end;
  
--------------------------------------------------------------------------------------------------------
  function fetch_players(pPlayers out sys_refcursor) 
    return number
  as
  begin
    open pPlayers for
      select 
        t.TeamAbbrev, 
        p.FirstName, 
        p.LastName, 
        g.Position, 
        r.oid as NFLTeamId,
        r.TeamAbbreviation, 
        r.ByeWeek, 
        p.IsOnInjuredReserve, 
        p.oid, 
        p.WeekOffPUP,
        pa.Season,
        pa.Games,
        p.InjuryStatus,
        pa.AveragePoints,
        pa.Stddev
      from tblPlayers p
        left outer join tblTeams t
        on t.oid=p.TeamId
        left outer join tblRealTeams r
        on r.oid=p.RealTeamId
        join tblPositions g
        on g.oid=p.Positionid
        left outer join tblPlayerAverages pa
        on pa.PlayerId=p.oid and pa.season=schedule.get_stat_season()
      order by g.SortOrder,p.LastName,p.FirstName;

  return 0;

  end;
  
--------------------------------------------------------------------------------------------------------
  function fetch_players_no_ol(pPlayers out sys_refcursor) 
    return number
  as
  begin
    open pPlayers for
      select 
        t.TeamAbbrev, 
        p.FirstName, 
        p.LastName, 
        g.Position, 
        r.TeamAbbreviation, 
        r.ByeWeek, 
        p.IsOnInjuredReserve, 
        p.oid, 
        p.InjuryStatus,
        p.WeekOffPUP,
        pa.Season,
        pa.Games,
        pa.AveragePoints
      from tblPlayers p
        left outer join tblTeams t
        on t.oid=p.TeamId
        left outer join tblRealTeams r
        on r.oid=p.RealTeamId
        join tblPositions g
        on g.oid=p.Positionid
        left outer join tblPlayerAverages pa
        on pa.PlayerId=p.oid and pa.season=schedule.get_stat_season()
      where g.position not like '%OG%' and g.position not like '%OT%' and
            g.position not like '%OC%' and g.position not like '%OL %'
      order by g.SortOrder,p.LastName,p.FirstName;

  return 0;

  end;
  
--------------------------------------------------------------------------------------------------------
  function fetch_players_by_position(pPosition in varchar2, pPlayers out sys_refcursor) 
    return number
  as
    
    lSQL varchar2(1500);
  
  begin
  
    lSQL := 'SELECT 
               p.*, 
               p.FirstName || '' '' || p.LastName || '' '' || LTRIM(RTRIM(g.Position)) || '' '' || LTRIM(RTRIM(TeamAbbrev))|| '' '' || LTRIM(RTRIM(TeamAbbreviation)) as Player
              FROM tblPlayers p 
                left outer join tblTeams t
                on t.oid = p.teamid
                left outer join tblrealteams rt
                on rt.oid = p.realteamid
                join tblPositions g 
                on p.positionid = g.oid
             WHERE ';
  
    if pPosition = 'All OL' then
      lSQL := lSQL || 'g.position like ''%OC%'' or g.position like ''%OG%'' or g.position like ''%OT%'' or g.position = ''OL''';
    elsif pPosition = 'All DB' then
      lSQL := lSQL || 'g.position like ''%CB%'' or g.position like ''%S'' or g.position like ''%DB%''';
    elsif pPosition = 'All LB' then
      lSQL := lSQL || 'g.position like ''%LB%''';
    elsif pPosition = 'LB' or pPosition = 'DB' or pPosition = 'DL' or pPosition = 'OL' then
      lSQL := lSQL || 'g.position like ''' || pPosition || '''';
    elsif pPosition = 'S' then
      lSQL := lSQL || 'g.position like ''%S''';
    else
      lSQL := lSQL || 'g.position like ''%' || pPosition || '%''';
    end if;
    
    lSQL := lSQL || 'AND g.oid=p.Positionid ORDER BY g.SortOrder, p.LastName';

    open pPlayers for lSQL;
    
    return 0;
  end;
 --------------------------------------------------------------------------------------------------------
  function fetch_avail_players_bylastname( pLastName tblPlayers.LastName%TYPE, pPlayers out sys_refcursor) 
    return number
  as
    
      lPattern nvarchar2(100);
    
  begin
  
    lPattern := '^' || pLastName;
  
    open pPlayers for
		SELECT 
               p.*, 
               rt.byeweek,
               pa.averagepoints,
               p.FirstName || ' ' || p.LastName || ' ' || LTRIM(RTRIM(g.Position)) || ' ' || LTRIM(RTRIM(TeamAbbreviation)) as Player
             FROM tblPlayers p 
               left outer join tblrealteams rt
               on rt.oid = p.realteamid
               join tblPositions g 
               on p.positionid = g.oid
               left outer join tblPlayerAverages pa
               on pa.PlayerId=p.oid and pa.season=schedule.get_stat_season()
             WHERE
               regexp_like( LastName, lPattern, 'i' )
               and p.teamid is null
		union
		SELECT 
               p.*, 
               rt.byeweek,
               pa.averagepoints,
               p.FirstName || LTRIM(RTRIM(g.Position)) || ' ' || LTRIM(RTRIM(TeamAbbreviation)) as Player
             FROM tblPlayers p 
               left outer join tblrealteams rt
               on rt.oid = p.realteamid
               join tblPositions g 
               on p.positionid = g.oid
               left outer join tblPlayerAverages pa
               on pa.PlayerId=p.oid and pa.season=schedule.get_stat_season()
             WHERE
               regexp_like( FirstName, lPattern, 'i' )
               and p.teamid is null 
               and position in ('OST', 'DST');

    return 0;
  end;
 --------------------------------------------------------------------------------------------------------
  function fetch_avail_players_byposid(pPositionId tblPositions.oid%TYPE, pPlayers out sys_refcursor) 
    return number
  as
    
  begin
  
    open pPlayers for
             SELECT 
               p.*, 
               p.FirstName || ' ' || p.LastName || ' ' || LTRIM(RTRIM(g.Position)) || ' ' || LTRIM(RTRIM(TeamAbbreviation)) as Player
             FROM tblPlayers p 
               left outer join tblrealteams rt
               on rt.oid = p.realteamid
               join tblPositions g 
               on p.positionid = g.oid
             WHERE
               g.oid = pPositionId 
               and p.teamid is null
             ORDER BY g.SortOrder, p.LastName;

    return 0;
  end;
  
--------------------------------------------------------------------------------------------------------
  function fetch_available_players_bypos(pPosition in varchar2, pPlayers out sys_refcursor) 
    return number
  as
    
    lSQL varchar2(1500);
  
  begin
  
    lSQL := 'SELECT 
               p.*, 
               replace( p.FirstName || '' '' || p.LastName || '' '' || LTRIM(RTRIM(g.Position)) 
                   || '' '' || LTRIM(RTRIM(TeamAbbreviation)), '''''''' ) 
                   as Player
              FROM tblPlayers p 
                left outer join tblrealteams rt
                on rt.oid = p.realteamid
                join tblPositions g 
                on p.positionid = g.oid
             WHERE teamid is null and (';
  
    if pPosition = 'All OL' then
      lSQL := lSQL || 'g.position like ''%OC%'' or g.position like ''%OG%'' or g.position like ''%OT%'' or g.position = ''OL''';
    elsif pPosition = 'All DB' then
      lSQL := lSQL || 'g.position in ( ''CB'', ''DB'' ) or g.position like ''%S''';
    elsif pPosition = 'All LB' then
      lSQL := lSQL || 'g.position like ''%LB%''';
    elsif pPosition = 'All DL' then
      lSQL := lSQL || 'g.position like ''%DL%'' or position like ''%DE%'' or position like ''%DT%'' or position like ''%NT%''';
    elsif pPosition = 'All Edge' then
      lSQL := lSQL || 'g.position like ''%EDGE%''';
    elsif pPosition = 'All SP' then
      lSQL := lSQL || 'g.position like ''%RB%'' or position like ''%FB%'' or position like ''%WR%'' or position like ''%TE%''';
    elsif pPosition = 'All ST' then
      lSQL := lSQL || 'g.position like ''%K%'' or position like ''%P%''';
    elsif pPosition = 'LB' or pPosition = 'DB' or pPosition = 'DL' or pPosition = 'OL' then
      lSQL := lSQL || 'g.position like ''' || pPosition || '''';
    elsif pPosition = 'S' then
      lSQL := lSQL || 'g.position like ''%S''';
    elsif pPosition = 'FA / Retired' then
      lSQL := lSQL || 'g.position not in (''OST'', ''DST'') and realteamid = 32';
    else
      lSQL := lSQL || 'g.position like ''%' || pPosition || '%''';
    end if;
    
    if pPosition <> 'FA / Retired' then
      lSQL := lSQL || ' and realteamid <> 32';
    end if;
    
    lSQL := lSQL || ') ORDER BY p.LastName';
    
    --dbms_output.put_line( lSQL );

    open pPlayers for lSQL;
    
    return 0;
  end;
  
--------------------------------------------------------------------------------------------------------
  function fetch_nonstartingol_byteam(pTeamId in tblTeams.oid%TYPE, pPlayers out sys_refcursor) 
    return number
  as
  begin

    open pPlayers for
      select 
        p.oid, 
        LTRIM(RTRIM(p.FirstName)) || ' ' || LTRIM(RTRIM(p.LastName)) || ' ' || LTRIM(RTRIM(po.Position)) || ' ' || LTRIM(RTRIM(r.TeamAbbreviation)) as Player
      from tblPlayers p 
        left outer join tblRealTeams r 
        on r.oid=p.RealTeamId
        join tblpositions po
        on po.oid = p.positionid
      where Starter is null
        and const_funcs.is_ol( po.position ) = 1
      and p.TeamId=pTeamId;
      
    return 0;
  end;
  
--------------------------------------------------------------------------------------------------------
  function search_players(pSearch in varchar2, pPlayers out sys_refcursor) 
    return number
  as
  begin
  
    open pPlayers for
      select 
        t.TeamAbbrev, 
        p.FirstName, 
        p.LastName, 
        po.Position, 
        r.oid as NFLTeamId,
        r.TeamAbbreviation, 
        r.ByeWeek, 
        p.IsOnInjuredReserve, 
        p.oid, 
        p.InjuryStatus,
        p.WeekOffPUP,
        pa.Season,
        pa.Games,
        pa.AveragePoints,
        pa.stddev
      from   tblPlayers p 
        join tblpositions po
        on po.oid = p.positionid
        left outer JOIN tblRealTeams r 
        ON p.RealTeamId = r.oid
        left outer JOIN tblTeams t 
        ON t.oid = p.TeamId
        left outer join tblPlayerAverages pa
        on pa.PlayerId=p.oid and pa.season=schedule.get_stat_season()
      where   
        upper( p.LastName ) like upper( pSearch )
        or upper( p.FirstName ) like upper( pSearch )
        or (upper( p.FirstName || ' ' || p.LastName ) ) like upper( pSearch )
        or po.Position like upper( pSearch )
        or upper( t.TeamName ) like upper( pSearch )
        or upper( t.TeamAbbrev ) like upper( pSearch )
        or upper( r.TeamAbbreviation ) like upper( pSearch );
    
    return 0;
  end;
  
--------------------------------------------------------------------------------------------------------
  function fetch_ol_starters(pPlayers out sys_refcursor) 
    return number
  as
  begin
  
    open pPlayers for
      select 
        p.TeamId, 
        p.oid, 
        p.Starter, 
        pp.Position, 
        p.FirstName, 
        p.LastName, 
        p.InjuryStatus,
        p.RealTeamId, 
        r.TeamName, 
        r.TeamAbbreviation
      from tblPlayers p 
        inner join tblRealTeams r 
        on r.oid=p.RealTeamId 
        join tblPositions pp 
        on p.positionid = pp.oid
        left outer  join tblPositions g 
        on p.Starter = g.position
      where 
        p.IsOnInjuredReserve=0
        and const_funcs.is_ol( pp.position ) = 1
        and p.RealTeamId is not null
        and p.Starter is not null
        and const_funcs.is_retired( realteamid ) = 0
      order by r.TeamAbbreviation, g.SortOrder;  
    
    return 0;
  end;
  
--------------------------------------------------------------------------------------------------------
  function fetch_tefb_starters(pPlayers out sys_refcursor) 
    return number
  as
  begin
  
    open pPlayers for
      select  
        p.TeamId, 
        p.oid, 
        p.Starter, 
        pp.Position, 
        p.FirstName, 
        p.LastName, 
        p.InjuryStatus,
        p.RealTeamId, 
        r.TeamName, 
        r.TeamAbbreviation
      from tblPlayers p 
        inner join tblRealTeams r 
        on r.oid =p.RealTeamId
        join tblPositions pp 
        on p.positionid = pp.oid
        left outer  join tblPositions g 
        on p.Starter = g.position
      where 
        WeekOffPUP is null
        and IsOnInjuredReserve=0
        and const_funcs.is_blocking_sp( pp.position ) = 1
        and Starter is not null
        and p.RealTeamId is not null
        and const_funcs.is_retired( realteamid ) = 0
      order by r.TeamAbbreviation, g.sortorder;
  
    return 0;
  end;
  
--------------------------------------------------------------------------------------------------------
  function fetch_eligible_ol(pPlayers out sys_refcursor) 
    return number
  as
  begin

    open pPlayers for
      select  
        p.TeamId, 
        p.oid, 
        p.Starter, 
        po.Position, 
        p.FirstName, 
        p.LastName, 
        p.RealTeamId, 
        p.InjuryStatus,
        r.TeamName, 
        r.TeamAbbreviation
      from tblPlayers p 
        inner join tblRealTeams r 
        on r.oid=p.RealTeamId
        join tblpositions po
        on po.oid = p.positionid
      where 
        IsOnInjuredReserve=0
        and const_funcs.is_ol( po.position ) = 1
        and p.RealTeamId is not null
        and const_funcs.is_retired( realteamid ) = 0
      order by r.TeamAbbreviation, p.LastName;

    return 0;
  end;
  
--------------------------------------------------------------------------------------------------------
  function fetch_eligible_tefb(pPlayers out sys_refcursor) 
    return number
  as
  begin

    open pPlayers for
      select  
        p.TeamId, 
        p.oid, 
        p.Starter, 
        po.Position, 
        p.FirstName, 
        p.LastName, 
        p.RealTeamId, 
        p.InjuryStatus,
        r.TeamName, 
        r.TeamAbbreviation
      from tblPlayers p 
        inner join tblRealTeams r 
        on r.oid=p.RealTeamId
        join tblpositions po
        on po.oid = p.positionid
      where 
        WeekOffPUP is null
        and IsOnInjuredReserve=0
        and const_funcs.is_blocking_sp( po.position ) = 1
        and p.RealTeamId is not null
        and const_funcs.is_retired( realteamid ) = 0
      order by r.TeamAbbreviation, po.Position, p.LastName;

    return 0;
  end;
  
--------------------------------------------------------------------------------------------------------
  function sign_player(pPlayerId in tblPlayers.oid%TYPE, pTeamId in tblTeams.oid%TYPE) 
    return number
  as
    lCurrentTeamId tblTeams.oid%TYPE := null;
  begin
  
    -- make sure this is actually a free agent
    select teamid into lCurrentTeamId
    from tblPlayers
    where oid = pPlayerId;
    
    if lCurrentTeamId is null then

      -- do it
      update tblPlayers
      set teamid = pTeamId
      where oid = pPlayerId;
  
      -- remember it    
--      insert into tblTransactions
--      ( TeamId, TypeId, PlayerId )
--      values( pTeamId, 1, pPlayerId );
      
    end if;
  
    return 0;
  end;
  
--------------------------------------------------------------------------------------------------------
  procedure fetch_players_byrealteam(pRealTeamID in tblRealTeams.oid%TYPE, pPlayers out sys_refcursor) 
  as
  begin
    
    open pPlayers for
      select 
        t.oid as NETFLTEAMID,
        t.TeamAbbrev, 
        g.Position as "Position", 
        p.IsOnInjuredReserve, 
        p.oid as Oid, 
        p.InjuryStatus,
        pa.AveragePoints as "AveragePoints",
        pa.stddev,
        case
          when playerscore is null and blockingpoints is null then null
          else nvl(playerscore,0) + nvl(blockingpoints,0) end as LastScore,
        LTRIM(RTRIM(p.FirstName)) || ' ' || LTRIM(RTRIM(p.LastName)) as Player,
        p.GSIS,
        p.Starter
      from tblPlayers p
        left outer join tblTeams t
        on t.oid=p.TeamId
        join tblRealTeams r
        on r.oid=p.RealTeamId
        join tblPositions g
        on g.oid=p.Positionid
        left outer join tblPlayerAverages pa
        on pa.PlayerId=p.oid and pa.season=schedule.get_stat_season()
        left outer join tblperformances pe
        on pe.playerid=p.oid and pe.weekid=schedule.get_last_weekid()
      where p.RealTeamId=pRealTeamId
      order by g.SortOrder, p.LastName, p.FirstName;
  end;
--------------------------------------------------------------------------------------------------------
  function waive_player( pPlayerId in tblPlayers.oid%TYPE )
    return number
  as
  begin
    update tblPlayers
    set teamid = null
    where oid = pPlayerId;
    return 0;
  end;
--------------------------------------------------------------------------------------------------------
  function transfer_player( pPlayerId tblPlayers.oid%TYPE, pTeamId tblTeams.oid%TYPE )
    return number
  as
  begin
    update tblPlayers
    set teamid = pTeamId
    where oid = pPlayerId;
    return 0;
  end;
--------------------------------------------------------------------------------------------------------
  function add_player( pTeam varchar2, pFirstName varchar2, pLastName varchar2, pPosition varchar2 )
    return number
  as
    lPositionId tblPositions.oid%TYPE;
    lRealTeamId tblRealTeams.oid%TYPE;
  begin
    select oid into lRealTeamId
    from tblRealTeams
    where TeamAbbreviation = pTeam;
    
    select oid into lPositionId
    from tblPositions
    where Position = pPosition;
    
    insert into tblPlayers
    ( realteamid, positionid, firstname, lastname )
    values
    ( lRealTeamId, lPositionId, pFirstName, pLastName );
    
    return 0;
  end;  
--------------------------------------------------------------------------------------------------------
  function add_player2( pRealTeamId tblRealTeams.oid%TYPE, pTeamId tblTeams.oid%TYPE, pFirstName varchar2, pLastName varchar2, 
      pPositionId tblPositions.oid%TYPE, pGSISID tblPlayers.gsis%TYPE )
    return number
  as
  begin
    
    insert into tblPlayers
    ( teamid, realteamid, positionid, firstname, lastname, gsis )
    values
    ( pTeamId, pRealTeamId, pPositionId, pFirstName, pLastName, pGSISID );
    
    return 0;
  end;  
--------------------------------------------------------------------------------------------------------
  function get_avail_multipurpose_slots( pTeamId  tblTeams.oid%TYPE)
    return number
  as
  begin
    return 0;
  end;
--------------------------------------------------------------------------------------------------------
  function fetch_available_players( pPlayers out sys_refcursor ) 
    return number
  as
  begin
      open pPlayers for
        select
            p.oid as OID,
            LTRIM(RTRIM(p.FirstName)) || ' ' || LTRIM(RTRIM(p.LastName)) || ' ' || LTRIM(RTRIM(g.Position)) || ' ' || LTRIM(RTRIM(r.TeamAbbreviation)) as PLAYER
        from tblPlayers p
            join tblRealTeams r
            on r.oid = p.realteamid
            join tblPositions g
            on g.oid = p.positionid
        where p.teamid is null
        order by g.sortorder, p.lastname, p.firstname;
        
        return 0;
  end;
--------------------------------------------------------------------------------------------------------
  procedure fetch_avail_players_byposarea(pPositionArea in varchar2, pPlayers out sys_refcursor) 
  as    
    lSQL varchar2(1500);
  begin
  
    lSQL := 'SELECT 
               p.*, 
               replace( p.FirstName || '' '' || p.LastName || '' '' || LTRIM(RTRIM(g.Position)) 
                   || '' '' || LTRIM(RTRIM(TeamAbbreviation)), '''''''' ) 
                   as Player
              FROM tblPlayers p 
                left outer join tblrealteams rt
                on rt.oid = p.realteamid
                join tblPositions g 
                on p.positionid = g.oid
             WHERE teamid is null and rt.oid <> 32 and (';
  
    if pPositionArea = 'All OL' then
      lSQL := lSQL || 'g.position like ''%OC%'' or g.position like ''%OG%'' or g.position like ''%OT%'' or g.position = ''OL''';
    elsif pPositionArea = 'All DB' then
      lSQL := lSQL || 'g.position in ( ''CB'', ''DB'' ) or g.position like ''%S''';
    elsif pPositionArea = 'All LB' then
      lSQL := lSQL || 'g.position like ''%LB%''';
    elsif pPositionArea = 'QB' then
      lSQL := lSQL || 'g.position like ''%QB%''';
    elsif pPositionArea = 'All DL' then
      lSQL := lSQL || 'g.position like ''%DL%'' or position like ''%DE%'' or position like ''%DT%'' or position like ''%NT%''';
    elsif pPositionArea = 'All Edge' then
      lSQL := lSQL || 'g.position like ''%EDGE%''';
    elsif pPositionArea = 'All SP' then
      lSQL := lSQL || 'g.position like ''%RB%'' or position like ''%FB%'' or position like ''%WR%'' or position like ''%TE%''';
    elsif pPositionArea = 'All ST' then
      lSQL := lSQL || 'g.position like ''%K%'' or position like ''%P%'' or position like ''%OST%'' or position like ''%DST%''';
    end if;
    
    lSQL := lSQL || ') ORDER BY p.LastName';
    
    open pPlayers for lSQL;
  end;
--------------------------------------------------------------------------------------------------------
  procedure fetch_retired_players( pPlayers out sys_refcursor )
  as
  begin
      open pPlayers for
        SELECT 
            p.*, 
            replace( p.FirstName || ' ' || p.LastName || ' ' || LTRIM(RTRIM(g.Position)) 
                || ' ' || LTRIM(RTRIM(TeamAbbreviation)), '''' ) 
                as Player
           FROM tblPlayers p 
             left outer join tblrealteams rt
             on rt.oid = p.realteamid
             join tblPositions g 
             on p.positionid = g.oid
          WHERE teamid is null and rt.oid = constants.cRetiredId
          order by lastname, firstname;
  end;
--------------------------------------------------------------------------------------------------------
  function get_player_by_gamebook(pRealTeamId in tblPlayers.RealTeamId%TYPE, pLastName in tblPlayers.LastName%TYPE, pFirstName in varchar2) 
  return number
  as
    playerid tblPlayers.oid%TYPE;
  begin
    select oid into playerid
    from (select oid from tblplayers
          where RealTeamId=pRealTeamId and LastName=pLastName and FirstName like (pFirstName || '%')
          order by oid)
    where rownum=1;
    
    return playerid;

    exception
        when no_data_found then
        return -1;    
  end;
---------------------------------------------------------------------------------------------------------
  function get_st_bypos_teamname(pPositionId in tblPlayers.PositionId%TYPE, pTeamName in tblRealTeams.TeamName%TYPE)
  return number
  as
    playerid tblPlayers.oid%TYPE;
  begin
    select p.oid into playerid
    from tblplayers p inner join tblRealTeams r on r.oid = p.RealTeamId
    where p.positionid=pPositionId and r.TeamName=pTeamName and ROWNUM=1;
    -- weaselly, I know, but this should only be used where one can uniquely identify a player (ie: only OST and DST)
    return playerid;
  end;
---------------------------------------------------------------------------------------------------------------
procedure clear_injuries
as
begin
  update tblPlayers
  set InjuryStatus = null, Injury = null, PracticeStatus = null;
end;
---------------------------------------------------------------------------------------------------------------
procedure set_injury_status(pTeamAbbreviation in tblRealTeams.TeamAbbreviation%TYPE, 
                            pName in varchar2,  
                            pInjuryStatus in tblPlayers.InjuryStatus%TYPE,
                            pPracticeStatus in tblPlayers.PracticeStatus%TYPE,
                            pInjury in tblPlayers.Injury%TYPE)
as
  lPlayerId tblPlayers.oid%TYPE;
begin
  select P.oid into lPlayerId
  from tblPlayers P
  inner join tblRealTeams RT on RT.oid = P.RealTeamID
  where (RT.TeamAbbreviation = pTeamAbbreviation) and (pName = (P.FirstName || ' ' || P.LastName));
  
  update tblPlayers
  set InjuryStatus = pInjuryStatus, PracticeStatus = pPracticeStatus, Injury = pInjury
  where oid = lPlayerId;
end;
---------------------------------------------------------------------------------------------------------------
function get_weekly_score(pPlayerId in tblPerformances.PlayerId%TYPE, pWeek in tblWeeks.Week%TYPE)
  return number
  as
    score number;
  begin
    select case when s.playerscore is not null then s.playerscore + case when s.blockingpoints is not null then s.blockingpoints else 0 end else null end into score
    from tblperformances s inner join tblWeeks w on s.Weekid = w.oid
    where s.PlayerId=pPlayerId and w.Week=pWeek and w.Season=schedule.get_stat_season() and rownum=1;

    return score;
  end;
---------------------------------------------------------------------------------------------------------------
  procedure fetch_playerinfo_byteam(pTeamID in mvw_playerinfo.oid%TYPE, pPlayers out sys_refcursor) 
  as
  begin
    
    open pPlayers for
      select *
      from mvw_playerinfo
      where TeamId=pTeamId;
  end;
---------------------------------------------------------------------------------------------------------------  
  procedure fetch_history( pPlayerId in tblPlayers.oid%TYPE, pHistory out sys_refcursor )
  as
  begin

    open pHistory for
      select recorddate, initcap( historytype ) as historytype, narrative, teamabbrev
      from tblplayerhistory ph
        join tblteams t
        on t.oid = ph.actingteamid
        join tblplayerhistorytypes pht
        on pht.oid = ph.historytypeid
      where ph.playerid = pPlayerId
      order by recorddate desc;

  end;
--------------------------------------------------------------------------------------------------------------- 
function get_roster_json(pTeamId in tblTeams.oid%TYPE, firstRecord in number)
  return clob
  as                  
    -- This is convoluted, but doing the sensible query was inner joining my outer joins...
    cursor lPlayers is
    select PlayerOrder,
           PlayerOid,
           Player,
           Position,
           TeamAbbreviation,
           FirstName,
           LastName,
           TeamAbbrev,
           ByeWeek,
           IsOnInjuredReserve,
           WeekOffPUP,
           Starter,
           InjuryStatus,
           PositionClass,
           pa.Season,
           pa.Games,
           pa.AveragePoints,
           case
              when pp.oid is not null then 1
              else 0 end as Protected
           from (select rownum as PlayerOrder,
               oid as PlayerOid,
               Player,
               Position,
               TeamAbbreviation,
               FirstName,
               LastName,
               TeamAbbrev,
               ByeWeek,
               IsOnInjuredReserve,
               WeekOffPUP,
               Starter,
               InjuryStatus,
               PositionClass from(select t.TeamAbbrev,
                            p.FirstName,
                            p.LastName,
                            p.positionid,
                            g.Position,
                            r.TeamAbbreviation,
                            r.ByeWeek,
                            p.IsOnInjuredReserve,
                            p.oid,
                            p.WeekOffPUP,
                            p.Starter,
                            p.InjuryStatus,
                            LTRIM(RTRIM(p.FirstName)) || ' ' || LTRIM(RTRIM(p.LastName)) || ' ' || LTRIM(RTRIM(g.Position)) || ' ' || LTRIM(RTRIM(r.TeamAbbreviation)) as Player,
                            pt.positionclass as PositionClass
                        from tblPlayers p
                          join tblTeams t
                          on t.oid=p.TeamId
                          left outer join tblRealTeams r
                          on r.oid=p.RealTeamId
                          join tblPositions g
                          on g.oid=p.Positionid
                          left outer join tblPositionTypes pt on pt.position = g.position
                        where p.TeamId=6
                        order by g.SortOrder, p.LastName, p.FirstName ) )
        left outer join tblPlayerAverages pa
        on pa.PlayerId=PlayerOid and pa.season=schedule.get_stat_season()
                left outer join tblProtectedPlayers pp
        on pp.playerid = PlayerOid and pp.season = schedule.get_draft_season() and pp.TeamId = 6
        where PlayerOrder >= firstRecord
        order by playerorder;
            
    lJSON clob := '';  
    lCount number := 0;
    lPlaceDelimeter number := 0;
    lScore number := 0;
  begin
    for player in lPlayers loop             
         if(lPlaceDelimeter = 1) then 
             lJSON := lJSON || ',';  
         else
             lPlaceDelimeter := 1;      
         end if;
         
        lJSON := lJSON || '{ "player-order":"' || cast(player.PlayerOrder as varchar2) || '", ' ||
                          '"player-id":"' || cast(player.PlayerOid as varchar2) || '", ' ||
                          '"player":"' || player.Player || '", ' ||
                          '"position":"' || player.Position || '", ' ||
                          '"nfl-team":"' || player.TeamAbbreviation || '", ' ||
                          '"first-name":"' || player.FirstName || '", ' ||
                          '"last-name":"' || player.LastName || '", ' ||
                          '"team":"' || player.TeamAbbrev || '", ' ||
                          '"bye-week":"' || cast(player.ByeWeek as varchar2) || '", ' ||
                          '"is-on-IR":"' || cast(player.IsOnInjuredReserve as varchar2) || '", ' ||
                          '"week-off-PUP":"' || cast(player.WeekOffPUP as varchar2) || '", ' ||
                          '"starter":"' || player.Starter || '", ' ||
                          '"injury-status":"' || player.InjuryStatus || '", ' ||
                          '"position-class":"' || player.PositionClass || '", ' ||
                          '"season":"' || cast(player.Season as varchar2) || '", ' ||
                          '"games-played":"' || cast(player.Games as varchar2) || '", ' ||
                          '"average-points":"' || cast(player.AveragePoints as varchar2) || '", ';  
                          
         for weeklyScores in (select PlayerScore, BlockingPoints, Week
                             from tblPerformances p inner join tblWeeks w on p.weekid = w.oid
                             where season = schedule.get_stat_season() and Playerid = player.PlayerOid) loop
                             
             lScore := case when weeklyScores.PlayerScore is null then 0 else weeklyScores.PlayerScore end +
                       case when weeklyScores.BlockingPoints is null then 0 else weeklyScores.BlockingPoints end;
             lJSON := lJSON || '"week-' || weeklyScores.Week || '":"' || cast(lScore as varchar2) || '", "';
         end loop;
           
      select count(l.oid) into lScore
    from tbllineups l
    inner join tblgames g on l.gameid = g.oid
    inner join tblweeks w on g.weekid=w.oid
    where weeknumber = 17 and w.season = schedule.get_stat_season() and playerid = player.PlayerOid;
    
    lJSON := lJSON || '"pro-bowler":"' || cast(lScore as varchar2) || '", ';
    
      select count(oid) into lScore
    from tblIndividualRecords
    where PlayerId = player.PlayerOid and RecordTypeId in (55, 56, 57, 58, 33, 35, 36, 37, 38);
      lJSON := lJSON || '"holds-record":"' || cast(lScore as varchar2) || '" }';
    
    lCount := lCount + 1;              
  end loop;
        
    lJSON := '{ "totalCount":"' || lCount || '", "players": ' || lJSON || '}';
                             
    return lJSON;
  end;
---------------------------------------------------------------------------------------------------------------
procedure get_roster_byteam(pTeamId in tblTeams.oid%TYPE, firstRecord in number, pPlayers out sys_refcursor)
as
    lTeamAbbrev tblTeams.TeamAbbrev%type;
begin     
    select TeamAbbrev into lTeamAbbrev
    from tblTeams where oid = pTeamId;
    
    open pPlayers for
        select PlayerOrder,
                       PlayerOid,
                       Player,
                       Position,
                       TeamAbbreviation,
                       FirstName,
                       LastName,
                       TeamAbbrev,
                       ByeWeek,
                       IsOnInjuredReserve,
                       WeekOffPUP,
                       Starter,
                       InjuryStatus,
                       PositionClass,
                       Season,
                       Games,
                       AveragePoints,
                       Protected,
                       "week-01",
                       "week-02",
                       "week-03",
                       "week-04",
                       "week-05",
                       "week-06",
                       "week-07",
                       "week-08",
                       "week-09",
                       "week-10",
                       "week-11",
                       "week-12",
                       "week-WC",
                       "week-DC",
                       "week-CC",
                       "week-SB",
                       "week-PB",
                       ProBowler,
                       HoldsRecord
                       from mvw_rosterinfo 
                       where teamabbrev=lTeamAbbrev order by playerorder; 
      --where PlayerOrder >= firstrecord and PlayerOrder < (firstRecord + 200);
end;
---------------------------------------------------------------------------------------------------------------
function get_probowl_info(pPlayerId in tblPerformances.PlayerId%TYPE) return number
  as
    pbinfo number;
  begin 
    select count(l.oid) into pbinfo
    from tbllineups l
    inner join tblgames g on l.gameid = g.oid
    inner join tblweeks w on g.weekid=w.oid
    where weeknumber = 17 and w.season = schedule.get_stat_season() and playerid = pPlayerId
    group by PlayerId;
    
    return pbinfo;
  end;
---------------------------------------------------------------------------------------------------------------
function get_record_info(pPlayerId in tblPerformances.PlayerId%TYPE)  
  return number
  as
    recinfo number;
  begin
    select count(oid) into recinfo
    from tblIndividualRecords
    where PlayerId = pPlayerId and RecordTypeId in (55, 56, 57, 58, 33, 35, 36, 37, 38)
    group by PlayerId;

    return recinfo;
  end;
--------------------------------------------------------------------------------------------------------------- 
function search_for_playerid( pFirst tblPlayers.firstname%TYPE,
						   pLast tblPlayers.lastname%TYPE, 
						   pTeamAbbrev tblRealTeams.TeamAbbreviation%TYPE )
	return number
as

	pPlayerId tblPlayers.oid%TYPE;

begin

	begin
		select 
			p.oid into pPlayerId
		from 
			tblPlayers p
			join tblRealTeams r
			on r.oid = p.RealTeamId
		where 
			upper( firstname ) = upper( pFirst )
			and upper( lastname ) = upper( pLast )
			and upper( teamabbreviation ) = upper( pTeamAbbrev );
		
	exception	
		when no_data_found then
			pPlayerId := -100;
		when too_many_rows then
			pPlayerId := -200;
	end;
		
	return pPlayerId;	
end;
--------------------------------------------------------------------------------------------------------------- 
procedure jersey_update( pOid tblplayers.oid%TYPE, pJersey tblplayers.jerseynumber%TYPE, 
	pNFLURL tblplayers.nflurl%TYPE )
as
begin

	if pOid is null or pOid < 2 then 
		return;
	end if;

	update tblplayers
	set JerseyNumber = pJersey, NFLURL = pNFLURL
	where oid = pOid;

end;
--------------------------------------------------------------------------------------------------------------- 
function get_st_playerid( pOD char, pTeamId tblPlayers.realteamid%TYPE ) return number
as
    lPlayerId tblPlayers.oid%TYPE;
    lPositionId tblPlayers.positionid%TYPE;
begin

    if pOD = 'o' then 
        lPositionId := 6;
    elsif pOD = 'd' then 
        lPositionId := 16;
    end if;

    select oid into lPlayerId
    from tblPlayers
    where realteamid = pTeamId and positionid = lPositionId;
    
    return lPlayerId;
end;

--------------------------------------------------------------------------------------------------------------- 
  procedure merge_players( pFromPlayerOid tblPlayers.oid%TYPE, pToPlayerOid tblPlayers.oid%TYPE )
  as
  begin
  
    savepoint merging_players;
  
    update tblplayerhistory set playerid=pToPlayerOid where playerid = pFromPlayerOid;
    update tblplayeraverages set playerid=pToPlayerOid where playerid = pFromPlayerOid;
    update tblperformances set playerid=pToPlayerOid where playerid = pFromPlayerOid;
    update tblrawstats set playerid=pToPlayerOid where playerid = pFromPlayerOid;
    update tblplayerscrapes set playerid=pToPlayerOid where playerid = pFromPlayerOid;
    update tbldepthcharts set playerid=pToPlayerOid where playerid = pFromPlayerOid;
    update tblblockingstarts set playerid=pToPlayerOid where playerid = pFromPlayerOid;
    delete from tblplayers where oid = pFromPlayerOid;
    commit;
    
    exception 
        when others then 
            rollback to merging_players;

  end;

--------------------------------------------------------------------------------------------------------------- 
end;

/
--------------------------------------------------------
--  DDL for Package Body POSITION
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE PACKAGE BODY "NETFL"."POSITION" as

--------------------------------------------------------------------------------------------------------
  function fetch_positions( pPositions out basic_types.curvar_type) 
    return number
  as
  begin
    open pPositions for
      select *
      from tblPositions
      order by sortorder;
    return 0;
  end;
--------------------------------------------------------------------------------------------------------
  function fetch_positions_functional( pPositions out basic_types.curvar_type)
    return number
  as
  begin
    open pPositions for
      select *
      from tblPositions
      where position not in ( 'LT', 'LG', 'RG', 'RT', 'OST', 'DST' )
      order by sortorder;
    return 0;
  end;
--------------------------------------------------------------------------------------------------------
  function fetch_offensive_formations( pFormations out basic_types.curvar_type) 
    return number
  as
  begin
    open pFormations for
      select OID, FORMATIONNAME
      from tblFormations
      where IsOffense = 1
      order by oid;
    return 0;
  end;
--------------------------------------------------------------------------------------------------------
  function fetch_defensive_formations( pFormations out basic_types.curvar_type) 
    return number
  as
  begin
    open pFormations for
      select OID, FORMATIONNAME
      from tblFormations
      where IsOffense = 0
      order by oid;
    return 0;
  end;
--------------------------------------------------------------------------------------------------------
  function set_team_formations( pOffensiveFormationId tblFormations.oid%TYPE, pDefensiveFormationId tblFormations.oid%TYPE, pTeamId tblTeams.oid%TYPE ) 
    return number
  as
  begin
    update tblTeams
    set offensiveformationid = pOffensiveFormationId, defensiveformationid = pDefensiveFormationID
    where oid = pTeamId;
    return 0;
  end;
--------------------------------------------------------------------------------------------------------
  function get_team_formations( pOffensiveFormationId out tblFormations.oid%TYPE, pDefensiveFormationId out tblFormations.oid%TYPE, pTeamId tblTeams.oid%TYPE ) 
    return number
  as
  begin
    select offensiveformationid, defensiveformationid into pOffensiveFormationId, pDefensiveFormationID
    from tblTeams
    where oid = pTeamId;
    return 0;
  end;

--------------------------------------------------------------------------------------------------------
  procedure set_alt_offense( pFormationId tblFormations.oid%TYPE, pTeamId tblTeams.oid%TYPE )
  as
      lCurrentFormation tblFormations.oid%TYPE;
  begin
  
      select altoffformationid into lCurrentFormation
      from tblteams
      where oid = pTeamId;
      
      if lCurrentFormation is null then
          update tblteams
          set altoffformationid = pFormationId
          where oid = pTeamId;
      end if;
  end;
--------------------------------------------------------------------------------------------------------
  procedure set_alt_defense( pFormationId tblFormations.oid%TYPE, pTeamId tblTeams.oid%TYPE )
  as
      lCurrentFormation tblFormations.oid%TYPE;
  begin
      select altdefformationid into lCurrentFormation
      from tblteams
      where oid = pTeamId;
      
      if lCurrentFormation is null then
          update tblteams
          set altdefformationid = pFormationId
          where oid = pTeamId;
      end if;
  end;
--------------------------------------------------------------------------------------------------------

end;

/
--------------------------------------------------------
--  DDL for Package Body PROTECTED
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE PACKAGE BODY "NETFL"."PROTECTED" as

  function set_protected_list( pProtectedList varchar2 ) 
    return number
  as
    p xmlparser.Parser;
    xmldoc xmldom.DOMDocument;
    inputnodes xmldom.DOMNodeList;
    numnodes number(3);
    node xmldom.DomNode;
    lTeamId tblTeams.oid%TYPE;
    lSeason number;
    lPlayerId tblPlayers.oid%TYPE;
    lStatus number;
    lOffensiveFormationId tblFormations.oid%TYPE;
    lDefensiveFormationId tblFormations.oid%TYPe;
    lOffensiveNickname tblteams.OffensiveNickname%TYPE;
    lDefensiveNickname tblTeams.DefensiveNickname%TYPE;
    lTemp number;
  begin
  
  
  -- parse in new list
    p := xmlparser.newParser;
    
    xmlparser.parseBuffer( p, pProtectedList );
    xmldoc := xmlparser.getDocument( p );

    inputnodes := xmldom.getElementsByTagName( xmldoc, 'ProtectedList' );
    if xmldom.getLength( inputnodes ) <> 1 then 
      return -1;
    end if;
    node := xmldom.item( inputnodes, 0 );

    -- get the team id
    lTeamId := to_number( xmldom.getAttribute( xmldom.makeElement( node ), 'TeamId' ) );

    -- get the season
    lSeason := to_number( xmldom.getAttribute( xmldom.makeElement( node ), 'Season' ) );

    -- clear out old protected list
    delete from tblProtectedPlayers
    where season = lSeason and TeamId = lTeamId;
    delete from tblProtectionInfo
    where season = lSeason and TeamId = lTeamId;

    lOffensiveFormationId := to_number( xmldom.getAttribute( xmldom.makeElement( node ), 'OffensiveFormationId' ) );
    lDefensiveFormationId := to_number( xmldom.getAttribute( xmldom.makeElement( node ), 'DefensiveFormationId' ) );
    lOffensiveNickname := to_char( xmldom.getAttribute( xmldom.makeElement( node ), 'OffensiveNickname' ) );
    lDefensiveNickname := to_char( xmldom.getAttribute( xmldom.makeElement( node ), 'DefensiveNickname' ) );

    lStatus := sf_add_tblprotectioninfo( lTeamId, lOffensiveFormationId, lDefensiveFormationId, lOffensiveNickname, lDefensiveNickname, lSeason, lTemp );

    inputnodes := xmldom.getElementsByTagName( xmldoc, 'ProtectedPlayer' );
    numnodes := xmldom.getLength( inputnodes );
    for i in 0 .. numnodes - 1 loop
    
      node := xmldom.item( inputnodes, i );
      lPlayerId := to_number( xmldom.getAttribute( xmldom.makeElement( node ), 'PlayerId' ) );
      lStatus := add_protected_player( lPlayerId, lTeamId, lSeason );
      exit when lStatus <> 0;
      
    end loop;
    
    xmldom.freeDocument( xmldoc );
    xmlparser.freeParser( p );
      
  return 0;
  
  end;
  
  function add_protected_player( pPlayerId tblPlayers.oid%TYPE, pTeamId tblTeams.oid%TYPE, pSeason tblProtectedPlayers.season%TYPE )
    return number
  as
  begin
  
    insert into tblProtectedPlayers
    ( playerid, teamid, season )
    values
    ( pPlayerId, pTeamId, pSeason );
  
    return 0;
  end;
  
  function fetch_protection_info( pTeamId tblTeams.oid%TYPE, pProtectionInfo out basic_types.curvar_type )
    return number
  as
    lTemp number;
  begin
    
    -- is there a record for this team yet? if not, make one
    begin
      select oid into lTemp
      from tblProtectionInfo
      where season = schedule.get_draft_season
        and teamid = pTeamId;
    exception
      when no_data_found then
        insert into tblProtectionInfo
        ( teamid, season, offensiveformationid, defensiveformationid, offensivenickname, defensivenickname )
        ( select pTeamId, schedule.get_draft_Season, offensiveformationid, defensiveformationid, offensivenickname, defensivenickname
          from tblTeams
          where oid = pTeamId );
    end;
    
    open pProtectionInfo for
      select *
      from tblProtectionInfo
      where teamid = pTeamId
        and season = schedule.get_draft_season;
  
    return 0;
  end;

  function execute_protected_lists( pSeason number ) 
    return number
  as
    lTemp number := 0;
  begin
  
    -- update the formation information
    for lProtRec in ( select * from tblProtectionInfo where season = pSeason ) loop
      update tblteams
      set 
        offensiveformationid = lProtRec.offensiveformationid, 
        defensiveformationid = lProtRec.defensiveformationid,
        offensivenickname = lProtRec.offensivenickname,
        defensivenickname = lProtRec.defensivenickname
      where oid = lProtRec.teamid;
      lTemp := lTemp + 1;      
    end loop;
    
    dbms_output.put_line( 'Changed formation info for ' || lTemp || ' teams' );
  
    -- update the players
    
    select count( *) into lTemp
    from tblPlayers
    where teamid is not null and const_funcs.is_retired( teamid ) = 0;
    
    dbms_output.put_line( 'There are currently ' || lTemp || ' players on teams' );
    
    update tblplayers
    set teamid = null 
    where oid not in ( select pp.playerid from tblprotectedplayers pp where pp.season = pSeason );
  
    select count( *) into lTemp
    from tblPlayers
    where teamid is not null and const_funcs.is_retired( teamid ) = 0;

    dbms_output.put_line( 'Now there are ' || lTemp || ' players on teams' );

    for players in (select * from tblprotectedplayers where season=pSeason)
	loop
	    insert into tblplayerhistory (playerid,recorddate,historytypeid,actingteamid)
		values (players.playerid,SYSDATE,5,players.teamid);
	end loop;
    return 0;
  
  end;

---------------------------------------------------------------------
  procedure process_lists ( pSeason tblProtectedPlayers.season%TYPE )
  is
  begin
      
      for players in (select oid from tblPlayers
                      where TeamId is not null and 
                      oid not in (select PlayerId 
                                  from tblProtectedPlayers 
                                  where Season=pSeason))
      loop
          update tblPlayers
          set TeamId = null
          where oid = players.oid;
      end loop;
  end;
  
---------------------------------------------------------------------
end;

/
--------------------------------------------------------
--  DDL for Package Body ROSTER_LIMITS
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE PACKAGE BODY "NETFL"."ROSTER_LIMITS" as
--------------------------------------------------------------------------------------------------------
  function get_avail_multipurpose_slots( pTeamId tblTeams.oid%TYPE ) 
    return number
  as
    lRetVal number := 0;
  begin
    
    select c_MaxMultiPurposeSlots - ( count(oid) - c_ReservedSlots ) into lRetVal
    from tblPlayers
    where teamid = pTeamId;
    
    return lRetVal;
    
  end;
--------------------------------------------------------------------------------------------------------
  function is_roster_valid( pTeamId tblTeams.oid%TYPE, pIsRegSeason boolean := true )
    return number
  as
  
    lRetVal number := 1;
    lFailReason varchar(200);
      
  begin
  
    if pIsRegSeason then
    
      if get_total_active_players( pTeamId ) - c_ReservedSlots > c_MaxMultiPurposeSlots then

        lRetVal := 0;
        lFailReason := 'Too many players';

      elsif get_distinct_qb_teams( pTeamId ) > 2 then

        lRetVal := 0;
        lFailReason := 'Too many different team QBs';

      elsif get_max_st( pTeamId ) > 2 then 
      
        lRetVal := 0;
        lFailReason := 'Too many of one type of special team';

      elsif get_num_on_pup( pTeamId ) > 2 then
        
        lRetVal := 0;
        lFailReason := 'Too many players on PUP';

      end if;
      
    else
    
      -- get # players protected
      -- get # draft picks
      -- get total active players
    
      lRetVal := 0;
    
    end if;
    
    dbms_output.put_line( lFailReason );
  
    return lRetVal;
  end;
--------------------------------------------------------------------------------------------------------
  function get_total_active_players( pTeamId tblTeams.oid%TYPE )
    return number
  as
    lRetVal number := 0;
  begin
    
    select count( oid ) into lRetVal
    from tblplayers
    where 
      teamid = pTeamId
      and IsOnInjuredReserve = 0
      and WeekOffPup is null;
      
    return lRetVal;

  end;
--------------------------------------------------------------------------------------------------------
  function get_distinct_qb_teams( pTeamId tblTeams.oid%TYPE )
    return number
  as
    lRetVal number := 0;
  begin
    select count( distinct realteamid ) into lRetVal
    from tblPlayers p
      join tblPositions po
        join tblPositionGroups pg
        on pg.oid = po.positiongroup
      on po.oid = p.positionid
    where 
      isoninjuredreserve = 0 
      and weekoffpup is null 
      and p.teamid = pTeamId
      and realteamid != 32
      and pg.positiongroup = 'Quarterback';
    return lRetVal;
  end;
--------------------------------------------------------------------------------------------------------
  function get_max_st( pTeamId tblTeams.oid%TYPE )
    return number
  as
    lRetVal number := 0;
  begin

    select max( poscount ) into lRetVal
    from (
      select p.positionid as posid, count( p.oid ) as poscount
      from tblPlayers p
        join tblPositions po
          join tblPositionGroups pg
          on pg.oid = po.positiongroup
        on po.oid = p.positionid
      where 
        p.teamid = pTeamId
        and pg.positiongroup = 'Special Teams'
      group by p.positionid );

    return lRetVal;
  end;
--------------------------------------------------------------------------------------------------------
  function get_num_on_pup( pTeamId tblTeams.oid%TYPE )
    return number
  as
    lRetVal number := 0;
  begin
  
    select count( oid ) into lRetVal
    from tblPlayers
    where 
      teamid = pTeamId
      and WeekOffPup is not null
      and isoninjuredreserve = 0;

    return lRetVal;

  end;
--------------------------------------------------------------------------------------------------------
end;

/
--------------------------------------------------------
--  DDL for Package Body SCHEDULE
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE PACKAGE BODY "NETFL"."SCHEDULE" as

--------------------------------------------------------------------------------------------------------
  function fetch_game(pSeason in tblWeeks.season%TYPE, pTeamID in tblTeams.oid%TYPE, pWeek in vwGames.week%TYPE, pGames out basic_types.curvar_type) 
    return number
  as
  begin

    open pGames for
      select * 
      from vwGames
      where Week=pWeek 
      and Season=pSeason
      and ( HomeTeamId=pTeamID or VisitorTeamId=pTeamId );

    return 0;
  end;
  
--------------------------------------------------------------------------------------------------------
  function fetch_games_byseason(pSeason in tblWeeks.season%TYPE, pGames out basic_types.curvar_type) 
    return number
  as
  begin

    open pGames for
      select *
      from vwGames
      where Season=pSeason;

    return 0;
  end;
  
--------------------------------------------------------------------------------------------------------
  function fetch_games_byweek(pWeek in vwGames.weeknumber%TYPE, pSeason in tblWeeks.season%TYPE, pGames out basic_types.curvar_type) 
    return number
  as
  begin

    open pGames for
      select *
      from vwGames
      where Season=pSeason and Weeknumber=pWeek;

    return 0;
  end;
  
--------------------------------------------------------------------------------------------------------
  function fetch_games_byteam(pTeamID in tblTeams.oid%TYPE, pSeason in tblWeeks.season%TYPE, pGames out basic_types.curvar_type) 
    return number
  as
  begin

    open pGames for
      select *
      from vwGames
      where Season = pSeason and
            (HomeTeamId = pTeamId or VisitorTeamId = pTeamId);


    return 0;
  end;
  
--------------------------------------------------------------------------------------------------------
  function fetch_game_byid(pGameID in tblGames.oid%TYPE, pGames out basic_types.curvar_type) 
    return number
  as
  begin

    open pGames for
      select *
      from vwGames  
      where GameId=pGameId;

    return 0;
  end;
  
--------------------------------------------------------------------------------------------------------
  function fetch_current_week(pWeek out basic_types.curvar_type) 
    return number
  as
  begin
  
    open pWeek for 
      select * 
      from 
        ( select oid as WeekId,
                 week as Week,
                 WeekNumber,
                 season as Season,
                 isregularseason as IsRegularSeason
        from tblWeeks
        where startdate < SYSDATE
        order by startdate desc )
      where ROWNUM = 1;
  
    return 0;
  end;
--------------------------------------------------------------------------------------------------------
  function get_current_week 
    return number
  as
    lRetVal number;
  begin

    select week into lRetVal
    from 
      ( select weeknumber as Week
      from tblWeeks
      where startdate < SYSDATE
      order by startdate desc )
    where ROWNUM = 1;
      
    return lRetVal;
  end;
  
--------------------------------------------------------------------------------------------------------
  function get_last_weekid
    return tblWeeks.oid%TYPE
  as
    lRetVal tblWeeks.oid%TYPE;
  begin

    select oid into lRetVal
    from 
      ( select oid
      from tblWeeks
      where startdate < (SYSDATE-7)
      order by startdate desc )
    where ROWNUM = 1;
      
    return lRetVal;
  end;
--------------------------------------------------------------------------------------------------------
  function get_current_weekid 
    return number
  as
    lRetVal number;
  begin

    select WeekId into lRetVal
    from 
      ( select oid as WeekId
      from tblWeeks
      where startdate < (SYSDATE - 1)
      order by startdate desc )
    where ROWNUM = 1;
      
    return lRetVal;
  end;
  
--------------------------------------------------------------------------------------------------------
 function fetch_week_byseason_week(pSeason in tblWeeks.season%TYPE, pWeekIn in tblWeeks.weeknumber%TYPE) 
    return number
  as
    lRetVal number;
  begin
   
    select oid into lRetVal
    from tblWeeks
    where Season = pSeason and Weeknumber = pWeekIn;
  
    return lRetVal;
  end;
-------------------------------------------------------------------------------------------------------- 
  procedure fetch_weeks_byseason(pSeason in tblWeeks.season%type, pWeeks out basic_types.curvar_type)   
  as
  begin              
    open pWeeks for
      select oid as weekid,
             weeknumber
      from tblweeks
      where Season = pSeason
      order by weeknumber;  
  end;
    
--------------------------------------------------------------------------------------------------------
  function fetch_current_standings(pStandings out basic_types.curvar_type) 
    return number
  as
  begin
  
    open pStandings for 
      select * 
      from vwGameResults
      where Season = get_stat_season;
  
    return 0;
  end;
  
--------------------------------------------------------------------------------------------------------
  function fetch_standings( pSeason number, pStandings out basic_types.curvar_type ) 
    return number
  as
  begin
  
    open pStandings for 
      select * 
      from vwGameResults
      where Season = pSeason;
  
    return 0;
  end;

--------------------------------------------------------------------------------------------------------
  function fetch_power_rankings( pSeason number, pPowerRankings out basic_types.curvar_type ) 
    return number
  as
  begin
  
    open pPowerRankings for 
      select *
      from vwPowerRankings
      where Season = pSeason;
    return 0;
  end;
  
--------------------------------------------------------------------------------------------------------
  function fetch_current_power_rankings(pPowerRankings out basic_types.curvar_type) 
    return number
  as
  begin
  
    open pPowerRankings for 
      select *
      from vwPowerRankings
      where Season = get_stat_season;
    return 0;
  end;
  
--------------------------------------------------------------------------------------------------------
  function fetch_seasons(pSeasons out basic_types.curvar_type) 
    return number
  as
  begin
    
    open pSeasons for
      select distinct pickyear as season
      from tblDraftPicks
      where pickyear > 1996
      order by pickyear desc;
  
    return 0;
  end;
  
--------------------------------------------------------------------------------------------------------
  function get_current_season 
    return number
  as
  begin
    return 2024;
  end;
  
--------------------------------------------------------------------------------------------------------
  function get_draft_season 
    return number
  as
  begin
    return 2024;
  end;
  
--------------------------------------------------------------------------------------------------------
  function get_stat_season 
    return number
  as
  begin
    return 2024;
  end;
  
--------------------------------------------------------------------------------------------------------

  function get_sos( pTeamId tblTeams.oid%TYPE, pSeason number )
    return varchar
  as
    lRetVal varchar(5);
  begin
    with opponents as ( select teamid
      from
      ( select hometeamid as teamid
        from tblgames g join tblweeks w on w.oid = g.weekid
        where visitorteamid = pTeamId and w.season= pSeason and isregularseason = 1 )
      union all
      ( select visitorteamid as teamid
        from tblgames g join tblweeks w on w.oid = g.weekid
        where hometeamid = pTeamId and w.season= pSeason and isregularseason= 1 ) )
    select round( sum(wins) / ( sum( losses ) + sum( wins ) ),2 ) * 100 || '%' into lRetVal
    from opponents o
      join vwgameresults vgr
      on vgr.teamid = o.teamid
    where season = pSeason;

    return lRetVal;
  end;
--------------------------------------------------------------------------------------------------------

  function get_sos_points( pTeamId tblTeams.oid%TYPE, pSeason number )
    return number
  as
    lRetVal number;
  begin
    with opponents as ( select teamid
      from
      ( select hometeamid as teamid
        from tblgames g join tblweeks w on w.oid = g.weekid
        where visitorteamid = pTeamId and w.season= pSeason and isregularseason = 1 )
      union all
      ( select visitorteamid as teamid
        from tblgames g join tblweeks w on w.oid = g.weekid
        where hometeamid = pTeamId and w.season= pSeason and isregularseason= 1 ) )
    select round( avg( averagetotal ), 0 ) into lRetVal
    from opponents o
      join vwpowerrankings vpr
      on vpr.teamid = o.teamid
    where season = pSeason;

    return lRetVal;
  end;
--------------------------------------------------------------------------------------------------------
  function is_inseason( pSeason tblWeeks.season%TYPE ) 
    return number
  as
    lMinDate date;
    lMaxDate date;
  begin
    
    -- dont understand why i had to make these two sep queries, but i did
    select 
      min( startdate ) into lMinDate
    from tblWeeks
    where season = pSeason;

    select 
      max( startdate ) + INTERVAL '14' DAY into lMaxDate
    from tblWeeks
    where season = pSeason;
          
    if sysdate < lMinDate or sysdate > lMaxDate then
      return 0;
    else
      return 1;
    end if;
    
  end;
--------------------------------------------------------------------------------------------------------
  function get_opponent( pGameId tblGames.oid%TYPE, pTeamId tblTeams.oid%TYPE ) 
    return varchar
  as
    lOpponent varchar(5);
  begin
  
    select teamabbrev into lOpponent
    from tblTeams t
      join tblTeamPerformances tp
      on tp.teamid = t.oid
    where gameid = pGameId and tp.teamid != pTeamId;
    
    return lOpponent;
  end;
-------------------------------------------------------------------------------------------------------- 
  function get_teamid_from_last_finish(pDivisionId tblDivisions.oid%TYPE, pFinishPosition number)
    return tblTeams.oid%TYPE
  as
    lTeamId tblTeams.oid%TYPE;
  begin
    select TeamId into lTeamId
    from (select TeamId, rownum r
    from (select tblTeams.oid as TeamId,
            COUNT(tblTeamPerformances.PointsScored) as Games,
            SUM(CASE WHEN tblTeamPerformances.PointsScored > tblTeamPerformances.PointsAllowed and tblWeeks.IsRegularSeason = 1 THEN 1 ELSE 0 END) AS Wins,
            SUM(CASE WHEN tblTeamPerformances.PointsScored = tblTeamPerformances.PointsAllowed and tblWeeks.IsRegularSeason = 1 THEN 1 ELSE 0 END) AS Ties,
            SUM(tblTeamPerformances.OffensivePoints + tblTeamPerformances.DefensivePoints) AS RawTotal
          from  tblTeamPerformances
            INNER JOIN tblTeams ON tblTeamPerformances.TeamId = tblTeams.oid
            INNER JOIN tblGames ON tblTeamPerformances.GameId = tblGames.oid
            INNER JOIN tblWeeks ON tblGames.WeekId = tblWeeks.oid
          where tblTeams.DivisionId=pDivisionId and tblWeeks.season=get_current_season() - 1
          GROUP BY tblGames.Season, tblTeams.TeamAbbrev, tblTeamPerformances.TeamId, tblTeams.oid, tblTeams.DivisionId
          ORDER BY Wins desc, Ties desc, RawTotal desc)
    )
    where r = pFinishPosition;   
    
    return lTeamId;
  end;  
-------------------------------------------------------------------------------------------------------- 
procedure division_a_vs_b( pWeekId tblWeeks.oid%TYPE, pHost number, pVisitor number)
as
  lTeamA tblTeams.oid%TYPE;
  lTeamB tblTeams.oid%TYPE; 
begin          

  for division in (select oid from tblDivisions) loop
    lTeamA := get_teamid_from_last_finish(division.oid, pHost);
    lTeamB := get_teamid_from_last_finish(division.oid, pVisitor);
    insert into tblgames (season,weekid,hometeamid,visitorteamid) values (get_current_season(), pWeekId, lTeamA, lTeamB);

  end loop; 
end;
-------------------------------------------------------------------------------------------------------- 
procedure conference_a_vs_b( pWeekId tblWeeks.oid%TYPE, pA number, pB number)
as
  lTeamA tblTeams.oid%TYPE;
  lTeamB tblTeams.oid%TYPE;
  lCounter number := 1; 
begin          

  for i in 1..2 loop
    lTeamA := get_teamid_from_last_finish(lCounter, pA);
    lCounter := lCounter + 1;

    lTeamB := get_teamid_from_last_finish(lCounter, pB);
    lCounter := lCounter + 1;
   
    if (((mod(get_current_season(), 2) = 1) and ((pA = pB) or (pA = pB - 2))) or
        ((mod(get_current_season(), 2) = 0) and ((pA = pB - 1) or (pA = pB - 3)))) then     
      insert into tblgames (season,weekid,hometeamid,visitorteamid) values (get_current_season(), pWeekId, lTeamA, lTeamB);
    else
      insert into tblgames (season,weekid,hometeamid,visitorteamid) values (get_current_season(), pWeekId, lTeamB, lTeamA);
    end if;                 
  end loop;
end;
--------------------------------------------------------------------------------------------------------
procedure interconference
as
  lTeamA tblTeams.oid%TYPE;
  lTeamB tblTeams.oid%TYPE; 
  lWeekId tblWeeks.oid%TYPE;
  lHA number;
  lHB number; 
  lVA number;
  lVB number;
begin          

  for h in 1..2 loop
    if (h = 1) then
        select oid into lWeekId
        from tblWeeks
        where Season=get_current_season() and weekNumber=6;
        
        if(mod(get_current_season(), 2) = 0) then
          lHA := 3;
          lVA := 1;
          lHB := 4;
          lVB := 2;
        else
          lHA := 1;
          lVA := 3;
          lHB := 2;
          lVB := 4;
        end if;
    else
        select oid into lWeekId
        from tblWeeks
        where Season=get_current_season() and weekNumber=7;
        
        if(mod(get_current_season(), 2) = 0) then
          lHA := 1;
          lVA := 4;
          lHB := 2;
          lVB := 3;
        else
          lHA := 4;
          lVA := 1;
          lHB := 3;
          lVB := 2;
        end if;              
     end if;

    for j in 1..4 loop
    	lTeamA := get_teamid_from_last_finish(lHA, j);
    	lTeamB := get_teamid_from_last_finish(lVA, j);        
        insert into tblgames (season,weekid,hometeamid,visitorteamid) values (get_current_season(), lWeekId, lTeamA, lTeamB);

    	lTeamA := get_teamid_from_last_finish(lHB, j);
    	lTeamB := get_teamid_from_last_finish(lVB, j);        
        insert into tblgames (season,weekid,hometeamid,visitorteamid) values (get_current_season(), lWeekId, lTeamA, lTeamB);
    end loop;   
  end loop;
end;
-------------------------------------------------------------------------------------------------------- 
procedure generate_netfl_schedule
as
  lWeekId tblWeeks.oid%TYPE;
begin                 

  -- DEPRECATED - DO NOT USE!

   -- generate the three division games
/*   select oid into lWeekId
   from tblWeeks
   where Season=get_current_season() and weekNumber=1;
   division_a_vs_b(lWeekId, 4, 1);
   division_a_vs_b(lWeekId, 3, 2);
   
   select oid into lWeekId
   from tblWeeks
   where Season=get_current_season() and weekNumber=2;
   division_a_vs_b(lWeekId, 2, 4);
   division_a_vs_b(lWeekId, 1, 3);

   select oid into lWeekId
   from tblWeeks
   where Season=get_current_season() and weekNumber=3;
   division_a_vs_b(lWeekId, 2, 1);
   division_a_vs_b(lWeekId, 4, 3);  
   
   -- generate other intra-conference games
   select oid into lWeekId
   from tblWeeks
   where Season=get_current_season() and weekNumber=4; 
   conference_a_vs_b(lWeekId, 1, 1);     
   conference_a_vs_b(lWeekId, 2, 2);  
   conference_a_vs_b(lWeekId, 3, 3);  
   conference_a_vs_b(lWeekId, 4, 4);  
   
   select oid into lWeekId
   from tblWeeks
   where Season=get_current_season() and weekNumber=5; 
   conference_a_vs_b(lWeekId, 1, 2);     
   conference_a_vs_b(lWeekId, 3, 4);  
   conference_a_vs_b(lWeekId, 2, 1);  
   conference_a_vs_b(lWeekId, 4, 3);  
   
   -- interconference
   interconference();
   
   -- other intra-conference games
   select oid into lWeekId
   from tblWeeks
   where Season=get_current_season() and weekNumber=8; 
   conference_a_vs_b(lWeekId, 3, 1);     
   conference_a_vs_b(lWeekId, 4, 2);  
   conference_a_vs_b(lWeekId, 1, 3);  
   conference_a_vs_b(lWeekId, 2, 4);   
   
   select oid into lWeekId
   from tblWeeks
   where Season=get_current_season() and weekNumber=9; 
   conference_a_vs_b(lWeekId, 1, 4);     
   conference_a_vs_b(lWeekId, 2, 3);  
   conference_a_vs_b(lWeekId, 3, 2);  
   conference_a_vs_b(lWeekId, 4, 1);   

   -- generate the three division games
   select oid into lWeekId
   from tblWeeks
   where Season=get_current_season() and weekNumber=10;
   division_a_vs_b(lWeekId, 1, 4);
   division_a_vs_b(lWeekId, 2, 3);
   
   select oid into lWeekId
   from tblWeeks
   where Season=get_current_season() and weekNumber=11;
   division_a_vs_b(lWeekId, 4, 2);
   division_a_vs_b(lWeekId, 3, 1);

   select oid into lWeekId
   from tblWeeks
   where Season=get_current_season() and weekNumber=12;
   division_a_vs_b(lWeekId, 1, 2);
   division_a_vs_b(lWeekId, 3, 4);  
   */
   return;     
end;
-------------------------------------------------------------------------------------------------------- 
  procedure fetch_standard_weeks( pWeeks out basic_types.curvar_type )
  as
  begin              
    open pWeeks for
      select oid as weekid,
             weeknumber
      from tblweeks
      where Season = 2008
      order by weeknumber;  
  end;
  
-------------------------------------------------------------------------------------------------------- 
  procedure fetch_record_versus( pTeamId tblTeams.oid%TYPE, pRegularSeason number, pRecord out basic_types.curvar_type )
  as
  begin
    
    open pRecord for 
        select
            teamabbrev,
            sum(wins) as wins, 
            sum(losses) as losses, 
            round(avg( score ),0) as score, 
            round(avg( opp_score ),0) as opp_score
        from(
            select g.oid,
                visitorteamid as opponent,
                decode( winningteamid, pTeamId, 1, 0 ) as wins,
                case when winningteamid != pTeamId then 1 else 0 end as losses,
                homescore as score,
                awayscore as opp_score
            from tblgames g
                join tblweeks w
                on w.oid = g.weekid
            where hometeamid = pTeamId and winningteamid is not null and isregularseason = pRegularSeason
        union
            select g.oid,
                hometeamid as opponent,
                decode( winningteamid, pTeamId, 1, 0 ) as wins,
                case when winningteamid != pTeamId then 1 else 0 end as losses,
                awayscore as score,
                homescore as opp_score
            from tblgames g
                join tblweeks w
                on w.oid = g.weekid
            where visitorteamid = pTeamId and winningteamid is not null and isregularseason = pRegularSeason
        ) join tblteams t on t.oid = opponent
        group by teamabbrev
        order by teamabbrev;
    
  end;
-------------------------------------------------------------------------------------------------------- 

  procedure create_nfl_game( 
      pWeek TBLWEEKS.WEEKNUMBER%TYPE, 
      pSeason TBLWEEKS.SEASON%TYPE, 
      pHomeTeamId tblNFLGames.HomeTeamId%TYPE,
  		pVisitingTeamId tblNFLGames.VisitingTeamId%TYPE, 
      pKickoffTime varchar2 )
  as
  
    lWeekid tblWeeks.oid%TYPE;
  
  begin
  
  select oid into lWeekid from tblweeks where season=pSeason and weeknumber=pWeek;
	
	insert into tblnflgames
    ( weekid, hometeamid, visitingteamid, kickofftime )
    values ( lWeekId, pHomeTeamId, pVisitingTeamId, to_date( pKickoffTime, 'MM/DD/YYYY HH12:MI AM' ) );
	  
  end;

-------------------------------------------------------------------------------------------------------- 
  function fetch_team_record( pTeamId tblTeams.oid%TYPE, pSeason number, pRecord out basic_types.curvar_type )
    return number
  as
    pReturn number := 0;
  begin              
    open pRecord for
      select wins, losses
      from vwGameResults
      where season = pSeason and teamid = pTeamId; 
      
    return pReturn;
  end;
-------------------------------------------------------------------------------------------------------- 
  procedure create_netfl_schedule( pSeason tblWeeks.Season%TYPE, pStartWeek tblWeeks.oid%TYPE )
  as
    -- a is markfield, b is lombardi
    a1 number := 15;
    a2 number := 8;
    a3 number := 13;
    a4 number := 3;
    a5 number := 16;
    a6 number := 6;
    a7 number := 14;
    a8 number := 7;
    b1 number := 2;
    b2 number := 4;
    b3 number := 10;
    b4 number := 17;
    b5 number := 11;
    b6 number := 12;
    b7 number := 9;
    b8 number := 5;
    
    currentWeek number := pStartWeek;
    
  begin
  
    -- week 1
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, a1, a2 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, a4, a3 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, a5, a6 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, a7, a8 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, b1, b2 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, b4, b3 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, b5, b6 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, b7, b8 );
    
    -- week 2
    currentWeek := currentWeek + 1;
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, a1, a8 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, a2, a7 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, a6, a3 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, a5, a4 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, b1, b8 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, b2, b7 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, b6, b3 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, b5, b4 );
  
    -- week 3
    currentWeek := currentWeek + 1;
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, a1, a4 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, a2, a3 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, a7, a5 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, a6, a8 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, b1, b4 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, b2, b3 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, b5, b7 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, b6, b8 );
  
    -- week 4
    currentWeek := currentWeek + 1;
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, a5, a1 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, a2, a6 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, a3, a7 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, a8, a4 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, b5, b1 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, b2, b6 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, b3, b7 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, b8, b4 );

    -- week 5
    currentWeek := currentWeek + 1;
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, b1, a1 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, b2, a2 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, b3, a3 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, b4, a4 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, a5, b5 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, a6, b6 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, b7, a7 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, b8, a8 );
    
    -- week 6
    currentWeek := currentWeek + 1;
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, a1, a6 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, a2, a5 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, a3, a8 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, a4, a7 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, b1, b6 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, b2, b5 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, b3, b8 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, b4, b7 );
    
    -- week 7
    currentWeek := currentWeek + 1;
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, a2, a1 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, a4, a3 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, a6, a5 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, a8, a7 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, b2, b1 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, b4, b3 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, b6, b5 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, b8, b7 );
    
    -- week 8
    currentWeek := currentWeek + 1;
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, b3, a1 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, a3, b1 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, a4, b2 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, b4, a2 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, a5, b7 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, b5, a7 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, a8, b6 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, b8, a6 );

    -- week 9
    currentWeek := currentWeek + 1;
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, b4, a1 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, a4, b1 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, a2, b3 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, a3, b2 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, b8, a5 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, a8, b5 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, b7, a6 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, a7, b6 );

    -- week 10
    currentWeek := currentWeek + 1;
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, a1, b5 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, b1, a5 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, b6, a2 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, b2, a6 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, b7, a3 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, a7, b3 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, a4, b8 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, a8, b4 );

    -- week 11
    currentWeek := currentWeek + 1;
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, a1, b2 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, a2, b1 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, a3, b4 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, b3, a4 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, b6, a5 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, a6, b5 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, a7, b8 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, b7, a8 );

    -- week 12
    currentWeek := currentWeek + 1;
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, a7, a1 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, a8, a2 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, a5, a3 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, a6, a4 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, b7, b1 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, b8, b2 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, b5, b3 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, b6, b4 );

    -- week 13
    currentWeek := currentWeek + 1;
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, a3, a1 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, a4, a2 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, a6, a7 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, a8, a5 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, b3, b1 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, b4, b2 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, b6, b7 );
    insert into tblgames ( season, weekid, visitorteamid, hometeamid )
    values ( pSeason, currentWeek, b8, b5 );

  end;

end;

/
--------------------------------------------------------
--  DDL for Package Body SCORING
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE PACKAGE BODY "NETFL"."SCORING" is
-------------------------------------------------------------------------------------------------------
  procedure fetch_stattypes( pStatTypes out sys_refcursor )
  as
  begin
    open pStatTypes for
      select *
      from tblStatTypes;
  end;
-------------------------------------------------------------------------------------------------------
  procedure process_scores( pWeekId tblRawStats.WeekId%TYPE )
  as
    lTemp number;
    
    cursor lScores is
      select sum(Score + PuntPts + FieldGoal) +
             scoring.calc_offensive_bonus(pWeekId, playerid) +
             scoring.calc_defensive_bonus(pWeekId, playerid) +
             scoring.calc_st_bonus(pWeekId, playerid) +
             scoring.calc_ost_score(pWeekId, playerid) +
             scoring.calc_dst_score(pWeekId, playerid, realteamid) as Score,
             RealTeamId,
             RawStatId,
             PlayerId
       from (select p.oid as PlayerId,
                    r.RealTeamId,
                    r.oid as RawStatId,
                    case when s.scoremodifier is not null then round(re.value * s.scoremodifier) else 0 end as Score,
                    case when (s.oid = 27 and re.value > 40) then (round(re.value - 40) + trunc((re.value - 40) / 5)) else 0 end as PuntPts,
                    case when (s.oid = 31) then (case when (re.value >= 60) then 12
                                   when (re.value >= 55) then 9
                                   when (re.value >= 50) then 6
                                   when (re.value >= 46) then 4
                                   else 3 end) else 0 end as FieldGoal
             from tblRawStats r
                  inner join tblrawstatentries re on r.oid = re.rawstatid
                  inner join tblstattypes s on s.oid = re.statid
                  inner join tblplayers p on r.playerid = p.oid
            where (s.scoremodifier is not null or s.oid in (27, 31, 35, 41, 47, 53)) 
                  and r.weekid = pWeekId
                  and Processed is null
            order by p.oid)
       group by PlayerId, RealTeamId, RawStatId;
       
  begin 
      -- First, give everyone who was active but didn't score a 0 for their performance
      for noScorePerf in (select PlayerId, RawStatId
                          from (select r.playerid, r.oid as RawStatId, count(rs.oid) as Cnt
                                from tblrawstats r
                                left outer join tblrawstatentries rs on r.oid=rs.rawstatid
                                where r.weekid=pWeekId and r.Processed is null
                                group by r.PlayerId, r.oid)
                          where Cnt = 0) loop
          begin
              select oid into lTemp
              from tblPerformances
              where PlayerId = noScorePerf.PlayerId and weekid = pWeekId;
      
              update tblPerformances
              set PlayerScore = 0, RawStatId=noScorePerf.RawStatId
              where oid = lTemp;
      
          exception
              when no_data_found then
                  insert into tblPerformances
                  ( PlayerId, WeekId, PlayerScore, RawStatId)
                  values( noScorePerf.PlayerId, pWeekId, 0, noScorePerf.RawStatId);
          end; 
          
          update tblRawStats
          set Processed = 1
          where oid = noScorePerf.RawStatId;
          
      end loop;         
             
      -- add scores to those performances that warrant it               
      for performance in lScores loop
          begin
              select oid into lTemp
              from tblPerformances
              where PlayerId = performance.PlayerId and weekid = pWeekId;
      
              update tblPerformances
              set PlayerScore = performance.Score,
                  RawStatId = performance.RawStatId
              where oid = lTemp;
      
          exception
              when no_data_found then
                  insert into tblPerformances
                  ( PlayerId, WeekId, PlayerScore, RawStatId)
                  values( performance.PlayerId, pWeekId, performance.Score, performance.RawStatId );
              when others then
                  dbms_output.put_line(lTemp);  
          end;

          update tblRawStats
          set Processed = 1
          where oid = performance.RawStatId; 
          commit;
          
      end loop;
      
  end;
-------------------------------------------------------------------------------------------------------
function calc_offensive_bonus( pWeekId tblRawStats.WeekId%TYPE, pPlayerId tblRawStats.PlayerId%TYPE)
  return number
  as
    lBonus number := 0;
    lFumblesLost number;
    lBonusCheck number;
  begin
  
      -- Did we lose any fumbles?
      begin
          select re.value into lFumblesLost
          from tblRawStats r inner join tblRawStatEntries re on r.oid = re.RawStatId
          where r.WeekId=pWeekId and r.PlayerId=pPlayerId and re.StatId=74;

      exception
          when NO_DATA_FOUND then
              lFumblesLost := 0;
      end;      

      if(lFumblesLost = 0) then 
          -- Get bonus for number of carries
          begin
              select re.value into lBonusCheck
              from tblRawStats r inner join tblRawStatEntries re on r.oid = re.RawStatId
              where r.WeekId=pWeekId and r.PlayerId=pPlayerId and re.StatId=1;
         
          exception
              when NO_DATA_FOUND then
                  lBonusCheck := 0;
          end;
          lBonus := lBonus + trunc(lBonusCheck / 10);     
      
          -- Get bonus for receptions
          begin
              select re.value into lBonusCheck
              from tblRawStats r inner join tblRawStatEntries re on r.oid = re.RawStatId
              where r.WeekId=pWeekId and r.PlayerId=pPlayerId and re.StatId=15;
         
          exception
              when NO_DATA_FOUND then
                  lBonusCheck := 0;
          end;
          lBonus := lBonus + trunc(lBonusCheck / 3);
          
          -- QB fumble bonus
          begin
              select re.value into lBonusCheck
              from tblRawStats r inner join tblRawStatEntries re on r.oid = re.RawStatId
              where r.WeekId=pWeekId and r.PlayerId=pPlayerId and re.StatId=6;
         
          exception
              when NO_DATA_FOUND then
                  lBonusCheck := 0;
          end;
          if(lBonusCheck > 5) then
              lBonus := lBonus + 3; 
          end if;              
     end if;

     -- Get yardage
     begin
         select sum(re.value) into lBonusCheck
         from tblRawStats r inner join tblRawStatEntries re on r.oid = re.RawStatId
         where r.WeekId=pWeekId and r.PlayerId=pPlayerId and re.StatId in (2, 16)
         group by r.PlayerId;
         
     exception
         when NO_DATA_FOUND then
             lBonusCheck := 0;
     end; 
      
     -- Give the yardage bonus
     if(lBonusCheck >= 200) then
         lBonus := lBonus + 2;
     elsif (lBonusCheck >= 100) then
         lBonus := lBonus + 1;
     end if;
     
     -- Bonus for 0 INT game by QB
     begin
         select re.value into lBonusCheck
         from tblRawStats r inner join tblRawStatEntries re on r.oid = re.RawStatId
         where r.WeekId=pWeekId and r.PlayerId=pPlayerId and re.StatId=13;
     exception
         when NO_DATA_FOUND then
             lBonusCheck := 0;
     end;
      
     if(lBonusCheck = 0) then
         begin
             select re.value into lBonusCheck
             from tblRawStats r inner join tblRawStatEntries re on r.oid = re.RawStatId
             where r.WeekId=pWeekId and r.PlayerId=pPlayerId and re.StatId=6;
         exception
             when NO_DATA_FOUND then
                 lBonusCheck := 0;
         end;      
         lBonus := lBonus + trunc(lBonusCheck / 10);
     end if;
                    
     -- Get passing yardage
     begin
         select re.value into lBonusCheck
         from tblRawStats r inner join tblRawStatEntries re on r.oid = re.RawStatId
         where r.WeekId=pWeekId and r.PlayerId=pPlayerId and re.StatId=8;
         
     exception
         when NO_DATA_FOUND then
             lBonusCheck := 0;
     end; 
      
     -- Give the passing yardage bonus
     if(lBonusCheck >= 400) then
         lBonus := lBonus + 2;
     elsif (lBonusCheck >= 300) then
         lBonus := lBonus + 1;
     end if;

     return lBonus;
  end;      
-------------------------------------------------------------------------------------------------------
function calc_defensive_bonus( pWeekId  tblRawStats.WeekId%TYPE, pPlayerId  tblRawStats.PlayerId%TYPE)
  return number
  as
    lBonus number := 0;
    lTackles number;
    lAssists number;
    lBonusCheck number;
  begin

     -- Get tackle bonus
     begin
         select re.value into lTackles
         from tblRawStats r inner join tblRawStatEntries re on r.oid = re.RawStatId
         where r.WeekId=pWeekId and r.PlayerId=pPlayerId and re.StatId=62;
     exception
         when NO_DATA_FOUND then
             lTackles := 0;
     end; 

     begin
         select re.value into lAssists
         from tblRawStats r inner join tblRawStatEntries re on r.oid = re.RawStatId
         where r.WeekId=pWeekId and r.PlayerId=pPlayerId and re.StatId=63;        
     exception
         when NO_DATA_FOUND then
             lAssists := 0;
     end; 
           
     -- Give the tackle bonus
     lBonusCheck := lTackles + trunc(lAssists / 2);
     
     if(lBonusCheck >= 13) then
         lBonus := lBonus + 2;
     elsif (lBonusCheck >= 10) then
         lBonus := lBonus + 1;
     end if;

     -- Sack bonus
     begin
         select re.value into lBonusCheck
         from tblRawStats r inner join tblRawStatEntries re on r.oid = re.RawStatId
         where r.WeekId=pWeekId and r.PlayerId=pPlayerId and re.StatId=64;        
     exception
         when NO_DATA_FOUND then
             lBonusCheck := 0;
     end; 
           
     if(lBonusCheck >= 4) then
         lBonus := lBonus + 2;
     elsif (lBonusCheck >= 3) then
         lBonus := lBonus + 1;
     end if;
   
     -- Stuff bonus
     begin
         select re.value into lBonusCheck
         from tblRawStats r inner join tblRawStatEntries re on r.oid = re.RawStatId
         where r.WeekId=pWeekId and r.PlayerId=pPlayerId and re.StatId=68;        
     exception
         when NO_DATA_FOUND then
             lBonusCheck := 0;
     end; 
           
     if(lBonusCheck >= 4) then
         lBonus := lBonus + 2;
     elsif (lBonusCheck >= 3) then
         lBonus := lBonus + 1;
     end if;

     -- Quarterback hit bonus
     begin
         select re.value into lBonusCheck
         from tblRawStats r inner join tblRawStatEntries re on r.oid = re.RawStatId
         where r.WeekId=pWeekId and r.PlayerId=pPlayerId and re.StatId=76;        
     exception
         when NO_DATA_FOUND then
             lBonusCheck := 0;
     end; 
           
     if(lBonusCheck >= 4) then
         lBonus := lBonus + 2;
     elsif (lBonusCheck >= 3) then
         lBonus := lBonus + 1;
     end if;
          
     -- Forced fumble bonus
     begin
         select re.value into lBonusCheck
         from tblRawStats r inner join tblRawStatEntries re on r.oid = re.RawStatId
         where r.WeekId=pWeekId and r.PlayerId=pPlayerId and re.StatId=61;        
     exception
         when NO_DATA_FOUND then
             lBonusCheck := 0;
     end; 
           
     if(lBonusCheck >= 3) then
         lBonus := lBonus + 2;
     elsif (lBonusCheck >= 2) then
         lBonus := lBonus + 1;
     end if;
          
     -- Interception bonus
     begin
         select re.value into lBonusCheck
         from tblRawStats r inner join tblRawStatEntries re on r.oid = re.RawStatId
         where r.WeekId=pWeekId and r.PlayerId=pPlayerId and re.StatId=20;        
     exception
         when NO_DATA_FOUND then
             lBonusCheck := 0;
     end; 
           
     if(lBonusCheck >= 3) then
         lBonus := lBonus + 2;
     elsif (lBonusCheck >= 2) then
         lBonus := lBonus + 1;
     end if;

     -- Fumble recovery bonus
     begin
         select re.value into lBonusCheck
         from tblRawStats r inner join tblRawStatEntries re on r.oid = re.RawStatId
         where r.WeekId=pWeekId and r.PlayerId=pPlayerId and re.StatId=58;        
     exception
         when NO_DATA_FOUND then
             lBonusCheck := 0;
     end; 
           
     if(lBonusCheck >= 3) then
         lBonus := lBonus + 2;
     elsif (lBonusCheck >= 2) then
         lBonus := lBonus + 1;
     end if;
     
     -- Passes defensed bonus
     begin
         select re.value into lBonusCheck
         from tblRawStats r inner join tblRawStatEntries re on r.oid = re.RawStatId
         where r.WeekId=pWeekId and r.PlayerId=pPlayerId and re.StatId=66;        
     exception
         when NO_DATA_FOUND then
             lBonusCheck := 0;
     end; 
           
     if(lBonusCheck >= 5) then
         lBonus := lBonus + 2;
     elsif (lBonusCheck >= 4) then
         lBonus := lBonus + 1;
     end if;

     return lBonus;
  end;
-------------------------------------------------------------------------------------------------------
function calc_st_bonus( pWeekId  tblRawStats.WeekId%TYPE, pPlayerId  tblRawStats.PlayerId%TYPE)
  return number
  as
    lBonus number := 0;
    lFGM number;
    lFGA number;
    lBonusCheck number;
  begin
  
     -- Field Goals Made
     begin
         select re.value into lFGM
         from tblRawStats r inner join tblRawStatEntries re on r.oid = re.RawStatId
         where r.WeekId=pWeekId and r.PlayerId=pPlayerId and re.StatId=72;        
     exception
         when NO_DATA_FOUND then
             lFGM := 0;
     end; 
     
     -- Field Goals Attempted
     begin
         select re.value into lFGA
         from tblRawStats r inner join tblRawStatEntries re on r.oid = re.RawStatId
         where r.WeekId=pWeekId and r.PlayerId=pPlayerId and re.StatId=73;        
     exception
         when NO_DATA_FOUND then
             lFGA := 0;
     end; 
     
     if(lFGM = lFGA) then
         if(lFGM >= 6) then
             lBonus := 4;
         elsif (lFGM = 5) then
             lBonus := 3;
         elsif (lFGM = 4) then
             lBonus := 2;
         elsif (lFGM = 3) then
             lBonus := 1;
         end if;
      end if;
      
     -- Check for 5 punts inside 20
     begin
         select re.value into lBonusCheck
         from tblRawStats r inner join tblRawStatEntries re on r.oid = re.RawStatId
         where r.WeekId=pWeekId and r.PlayerId=pPlayerId and re.StatId=29;        
     exception
         when NO_DATA_FOUND then
             lBonusCheck := 0;
     end; 
     lBonus := lBonus + trunc(lBonusCheck / 5);
       
     -- Add bonus for no touchbacks... first, did they punt?
     begin
         select re.value into lBonusCheck
         from tblRawStats r inner join tblRawStatEntries re on r.oid = re.RawStatId
         where r.WeekId=pWeekId and r.PlayerId=pPlayerId and re.StatId=25;        
     exception
         when NO_DATA_FOUND then
             lBonusCheck := 0;
     end; 
     if(lBonusCheck > 0) then
         begin
             -- Do they have any touchbacks?
             select re.value into lBonusCheck
             from tblRawStats r inner join tblRawStatEntries re on r.oid = re.RawStatId
             where r.WeekId=pWeekId and r.PlayerId=pPlayerId and re.StatId=28;        
         exception
             when NO_DATA_FOUND then
                 lBonusCheck := 0;
         end;
         if(lBonusCheck = 0) then
             lBonus := lBonus + 1;
         end if;
     end if; 
     
     return lBonus;
  end;
-------------------------------------------------------------------------------------------------------
function calc_ost_score( pWeekId  tblRawStats.WeekId%TYPE, pPlayerId  tblRawStats.PlayerId%TYPE)
  return number
  as
    lBonus number := 0;
    lBonusCheck number;
  begin   
  
     select positionid into lBonusCheck
     from tblplayers
     where oid=pPlayerId;
     
     -- Only do this for OST
     if(lBonusCheck = 6) then
         -- Kick returns
         begin
             select re.value into lBonusCheck
             from tblRawStats r inner join tblRawStatEntries re on r.oid = re.RawStatId
             where r.WeekId=pWeekId and r.PlayerId=pPlayerId and re.StatId=47;        
         exception
             when NO_DATA_FOUND then
                 lBonusCheck := 0;
         end; 
     
         lBonusCheck := round(lBonusCheck);
         
         if(lBonusCheck >= 31) then
             lBonus := lBonus + 10;
         elsif (lBonusCheck >= 22) then
             lBonus := lBonus + lBonusCheck - 21;
         end if;
     
         -- Punt returns
         begin
             select re.value into lBonusCheck
             from tblRawStats r inner join tblRawStatEntries re on r.oid = re.RawStatId
             where r.WeekId=pWeekId and r.PlayerId=pPlayerId and re.StatId=35;        
         exception
             when NO_DATA_FOUND then
                 lBonusCheck := 0;
         end; 
     
         lBonusCheck := round(lBonusCheck);
     
         if(lBonusCheck >= 19) then
             lBonus := lBonus + 10;
         elsif (lBonusCheck >= 10) then
             lBonus := lBonus + lBonusCheck - 9;
         end if;
     
         -- Yardage bonuses
         -- Punt returns
         begin
             select re.value into lBonusCheck
             from tblRawStats r inner join tblRawStatEntries re on r.oid = re.RawStatId
             where r.WeekId=pWeekId and r.PlayerId=pPlayerId and re.StatId=46;        
         exception
             when NO_DATA_FOUND then
                 lBonusCheck := 0;
         end;
         if(lBonusCheck >= 200) then
             lBonus := lBonus + 2;
         elsif(lBonusCheck >= 100) then
             lBonus := lBonus + 1;
         end if;
     end if;
        
     -- TDs should be handled by process_scores    
     return lBonus;                                
  end;
-------------------------------------------------------------------------------------------------------
function calc_dst_score( pWeekId  tblRawStats.WeekId%TYPE, pPlayerId tblRawStats.PlayerId%TYPE, pRealTeamId tblRawStats.RealTeamId%TYPE)
  return number
  as
    lBonus number := 0;
    lBonusCheck number;
  begin     

     select positionid into lBonusCheck
     from tblplayers
     where oid=pPlayerId;
     
     -- Only do this for DST
     if(lBonusCheck = 16) then
         -- Kick returns
         begin
             select re.value into lBonusCheck
             from tblRawStats r inner join tblRawStatEntries re on r.oid = re.RawStatId
             where r.WeekId=pWeekId and r.PlayerId=pPlayerId and re.StatId=53;        
         exception
             when NO_DATA_FOUND then
                 lBonusCheck := 30;
         end; 
     
         lBonusCheck := round(lBonusCheck);

         if(lBonusCheck <= 11) then
             lBonus := lBonus + 10;
         elsif (lBonusCheck <= 20) then
             lBonus := lBonus + 21 - lBonusCheck;
         end if;
     
         -- Punt returns
         begin
             select re.value into lBonusCheck
             from tblRawStats r inner join tblRawStatEntries re on r.oid = re.RawStatId
             where r.WeekId=pWeekId and r.PlayerId=pPlayerId and re.StatId=41;        
         exception
             when NO_DATA_FOUND then
                 lBonusCheck := 30;
         end; 
     
         lBonusCheck := round(lBonusCheck);

         if(lBonusCheck <= 0) then
             lBonus := lBonus + 9;
         elsif(lBonusCheck <= 8) then
             lBonus := lBonus + 9 - lBonusCheck;
         end if;
     
         -- Kick block bonuses
         select sum(re.value) into lBonusCheck
         from tblRawStats r inner join tblRawStatEntries re on r.oid = re.RawStatId
         where r.WeekId=pWeekId and r.PlayerId=pPlayerId and re.StatId=67 and r.RealTeamId=pRealTeamId;        

         if(lBonusCheck is not null) then
             lBonus := lBonus + (2 * lBonusCheck);
         end if;
     end if;
     
     -- TDs should be handled by process_scores  
       
     return lBonus;                                
  end;  
-------------------------------------------------------------------------------------------------------
  procedure add_raw_stats( pPlayerId tblRawStats.PlayerId%TYPE, 
                           pRealTeamId tblRawStats.RealTeamId%TYPE, 
                           pOpponent tblRawStats.OpponentId%TYPE, 
                           pWeekId tblRawStats.WeekId%TYPE, 
                           pStatId tblRawStatEntries.StatId%TYPE, 
                           pValue tblRawStatEntries.Value%TYPE)
  as
      lRawStatId tblRawStats.oid%TYPE;
      lRawStatEntryId tblRawStatEntries.oid%TYPE; 
      lPositionId tblPlayers.PositionId%TYPE;
  begin    
  
      select PositionId into lPositionId
      from tblplayers
      where oid = pPlayerId;
    
      begin
          select oid into lRawStatId
          from tblRawStats
          where PlayerId = pPlayerId and WeekId = pWeekId;
      
          update tblRawStats
          set RealTeamId = pRealTeamId,
              PositionId = lPositionId,
              OpponentId = pOpponent
          where oid = lRawStatId;
      
      exception
          when no_data_found then
              insert into tblRawStats
              ( PlayerId, RealTeamId, OpponentId, WeekId, PositionId )
              values ( pPlayerId, pRealTeamId, pOpponent, pWeekId, lPositionId )
              returning oid into lRawStatId;
      end;
      
      begin
          if(pStatId = 31) then
              -- This one's tricky... for now, just make sure that all entries for StatId=31 are deleted before parsing gamebooks
              -- purge_fgs is called in the script
              insert into tblRawStatEntries
              ( RawStatId, StatId, Value )
              values ( lRawStatId, pStatId, pValue );
          else
              select oid into lRawStatEntryId
              from tblRawStatEntries
              where RawStatId = lRawStatId and StatId = pStatId;
          
              update tblRawStatEntries
              set Value = pValue
              where oid = lRawStatEntryId;
          end if;
      exception
          when no_data_found then
              insert into tblRawStatEntries
              ( RawStatId, StatId, Value )
              values ( lRawStatId, pStatId, pValue );
      end;
  end;
-------------------------------------------------------------------------------------------------------
procedure add_blocking_stats( pRealTeamId tblBlockingPerformances.RealTeamId%TYPE,
                              pWeekId tblBlockingPerformances.WeekId%TYPE,
                              pTotalCarries tblBlockingPerformances.TotalCarries%TYPE,
                              pTotalRushYards tblBlockingPerformances.TotalRushYards%TYPE,
                              pCarriesMiddle tblBlockingPerformances.CarriesMiddle%TYPE,
                              pYardsMiddle tblBlockingPerformances.YardsMiddle%TYPE,
                              pCarriesLeft tblBlockingPerformances.CarriesLeft%TYPE,
                              pYardsLeft tblBlockingPerformances.YardsLeft%TYPE,
                              pCarriesRight tblBlockingPerformances.CarriesRight%TYPE,
                              pYardsRight tblBlockingPerformances.YardsRight%TYPE,
                              pPassAttempts tblBlockingPerformances.PassAttempts%TYPE,
                              pSacksAllowed tblBlockingPerformances.SacksAllowed%TYPE,
                              pPassYards tblBlockingPerformances.PassYards%TYPE,
                              pRushTDS tblBlockingPerformances.RushTDS%TYPE)
  as
      lBlockingPerf tblBlockingPerformances.oid%TYPE;
  begin
      select oid into lBlockingPerf
      from tblBlockingPerformances
      where RealTeamId = pRealTeamId and WeekId = pWeekId;
      
      update tblBlockingPerformances
      set TotalCarries = pTotalCarries,
          TotalRushYards = pTotalRushYards,
          CarriesMiddle = pCarriesMiddle,
          YardsMiddle = pYardsMiddle,
          CarriesLeft = pCarriesLeft,
          YardsLeft = pYardsLeft,
          CarriesRight = pCarriesRight,
          YardsRight = pYardsRight,
          PassAttempts = pPassAttempts,
          SacksAllowed = pSacksAllowed,
          PassYards = pPassYards,
          RushTDS = pRushTDS      
      where oid = lBlockingPerf;
      
  exception
      when no_data_found then
          insert into tblBlockingPerformances
          ( RealTeamId, WeekId, TotalCarries, TotalRushYards, CarriesMiddle, YardsMiddle, CarriesLeft, YardsLeft, CarriesRight, YardsRight, PassAttempts, SacksAllowed, PassYards, RushTDS )
          values ( pRealTeamId, pWeekId, pTotalCarries, pTotalRushYards, pCarriesMiddle, pYardsMiddle, pCarriesLeft, pYardsLeft, pCarriesRight, pYardsRight, pPassAttempts, pSacksAllowed, pPassYards, pRushTDS );
  end;                           
-------------------------------------------------------------------------------------------------------------------------------------------
  procedure purge_fgs( pPlayerId tblRawStats.PlayerId%TYPE, pWeekId tblRawStats.WeekId%TYPE )
  as
  begin
      delete from tblRawStatEntries
      where StatId=31 and RawStatId in (select oid 
                                        from tblRawStats
                                        where WeekId=pWeekId and PlayerId=pPlayerId);
  end;
-------------------------------------------------------------------------------------------------------------------------------------------
  procedure add_raw_stat_by_gamebook(pRealTeamId in tblPlayers.RealTeamId%TYPE, pLastName in tblPlayers.LastName%TYPE, pFirstName in varchar2, pOpponent tblRawStats.OpponentId%TYPE, pWeekId tblRawStats.WeekId%TYPE)
  as
    lPlayerId tblPlayers.oid%TYPE;
    lPositionId tblPlayers.PositionId%TYPE;
    lRawStatId tblRawStats.oid%TYPE;
  begin
    select oid into lPlayerId
    from (select oid from tblplayers
          where RealTeamId=pRealTeamId and LastName=pLastName and FirstName like (pFirstName || '%')
          order by oid)
    where rownum=1;
    
    select PositionId into lPositionId
    from tblplayers
    where oid = lPlayerId;
    
    begin
        select oid into lRawStatId
        from tblRawStats
        where PlayerId = lPlayerId and WeekId = pWeekId;
      
        update tblRawStats
        set RealTeamId = pRealTeamId,
            OpponentId = pOpponent,
            PositionId = lPositionId,
            Processed = null
        where oid = lRawStatId;
      
    exception
        when no_data_found then
            insert into tblRawStats
            ( PlayerId, RealTeamId, OpponentId, WeekId, PositionId )
            values ( lPlayerId, pRealTeamId, pOpponent, pWeekId, lPositionId );
    end;    
  end;
-------------------------------------------------------------------------------------------------------------------------------------------
  procedure update_ol_starter(pRealTeamId in tblPlayers.RealTeamId%TYPE, pStarter in tblPlayers.Starter%type, pLastName in tblPlayers.LastName%TYPE, pFirstName in varchar2)
  as
    lPlayerId tblPlayers.oid%TYPE;
    lStarter tblPlayers.Starter%type;
  begin
    select oid into lPlayerId
    from (select oid from tblplayers
          where RealTeamId=pRealTeamId and LastName=pLastName and FirstName like (pFirstName || '%') and PositionId in (4,28,48,2,17,3,20)
          order by oid)
    where rownum=1;
    
    -- 'C' != 'OC', so we've gotta add some stupidity
    if(pStarter = 'C') then
      lStarter := 'OC';
    else
      lStarter := pStarter;
    end if;
                     
    -- First, nuke the old starter if we've got a new one.   
    update tblPlayers set Starter=null where RealTeamId = pRealTeamId and Starter = lStarter and oid <> lPlayerId;
    update tblPlayers set Starter = lStarter where oid = lPlayerId;
    
    -- Let it barf politely so the perl atrocity doesn't spam with errors I don't care about
  exception when no_data_found then
  	return;
  end;  
-------------------------------------------------------------------------------------------------------------------------------------------
--  procedure check_cached_ol( pWeekId tblBlockingStarts.WeekId%TYPE )
--  as
--    lCheck number;
--  begin
--
--      select count(oid) into lCheck
--      from tblBlockingStarts
--      where WeekId = pWeekId;  
--
--      -- Only do this if there are no entries for the week. If they need to change,
--      -- manually override this with the blocking.cache_ol_starters functionality
--      if(lCheck = 0) then
--          -- copy over the blocking information for this week
--          insert into tblBlockingStarts
--          ( weekid, playerid, starter )
--          ( select pWeekId, oid, starter
--            from tblPlayers
--            where Starter is not null );
--      end if;   
--  end;
-------------------------------------------------------------------------------------------------------------------------------------------
  procedure update_boxscores
  as
  begin
      -- Refresh the materialized view
      dbms_mview.refresh('MVW_BOXSCORES');
      
      -- Reset the view
      -- execute immediate 'alter materialized view mvw_boxscores consider fresh'; 
  end;
-------------------------------------------------------------------------------------------------------------------------------------------
  procedure lock_score_processing
  as
  begin
      update tblLeagues
      set ProcessingScores = 1
      where oid = 1; -- If we ever have multiple leagues, change this
  end;
-------------------------------------------------------------------------------------------------------------------------------------------
  procedure unlock_score_processing
  as
  begin
      update tblLeagues
      set ProcessingScores = null
      where oid = 1; -- If we ever have multiple leagues, change this
  end;
-------------------------------------------------------------------------------------------------------------------------------------------
  function can_process_scores 
  return number
  as
    lCanProcess tblLeagues.ProcessingScores%TYPE;
  begin
      select case when ProcessingScores is null then 1 else 0 end into lCanProcess
      from tblLeagues
      where oid = 1; -- If we ever have multiple leagues, change this
      
      return lCanProcess;
  end;    
-------------------------------------------------------------------------------------------------------------------------------------------
  procedure add_statsinc_player(pPlayerId in tblStatsINCPlayers.PlayerId%TYPE, 
                                pStatsIncId in tblStatsINCPlayers.StatsIncId%TYPE)
  as
    lOid tblStatsINCPlayers.oid%TYPE;
  begin
      select oid into lOid
      from tblStatsINCPlayers
      where PlayerId = pPlayerId;
      
      update tblStatsINCPlayers
      set StatsIncId = pStatsIncId
      where oid = lOid;
      
  exception
      when no_data_found then
          insert into tblStatsINCPlayers
          ( PlayerId, StatsIncId )
          values ( pPlayerId, pStatsIncId );
  end;    
  
-------------------------------------------------------------------------------------------------------------------------------------------
  procedure add_sacksallowed_data(pStatsIncId in tblStatsINCPlayers.StatsIncId%TYPE,
                                  pSeason in tblWeeks.Season%TYPE, 
                                  pWeek in tblWeeks.WeekNumber%TYPE, 
                                  pYTDSA in tblOLStats.YTDSacksAllowed%TYPE, 
                                  pYTDFS in tblOLStats.YTDFalseStarts%TYPE, 
                                  pYTDH in tblOLStats.YTDHolding%TYPE)
  as  
    lSacksAllowed tblOLStats.YTDSacksAllowed%TYPE := 0;
    lPrevWeek tblWeeks.oid%TYPE := 0; 
    lWeekId tblWeeks.oid%TYPE := 0;
    lOid tblOLStats.oid%TYPE;
    
    cursor lPlayers is
        select s.StatsIncID,
               s.PlayerId,
               p.RealTeamId,
               rs.OpponentId
        from tblStatsIncPlayers s 
        inner join tblplayers p on s.PlayerId = p.oid
        left outer join tblrawstats rs on s.PlayerId = rs.PlayerId
        where s.StatsIncId = pStatsIncId;
    lPlayer lPlayers%ROWTYPE;
                        
  begin     
      -- Get the current week id 
      select oid into lWeekId
      from tblWeeks
      where WeekNumber = pWeek and Season = pSeason;
           
      -- If we have previous sack data (ie: we're not in week 1) get the previous week and the last recorded
      -- sack data. This gets updated weekly even if a player doesn't get on the field.        
      if(pWeek > 1) then 
          begin
              select oid into lprevWeek
              from tblWeeks
              where Season = pSeason and WeekNumber = (pWeek - 1);
          exception
              when no_data_found then
                  lPrevWeek := 0;
          end;          
      end if;               
          
      open lPlayers;
      fetch lPlayers into lPlayer;
       
      if(lPlayers%FOUND) then
          if(lPrevWeek > 0) then
              begin
                  select YTDSacksAllowed into lSacksAllowed
                  from tblOLStats
                  where PlayerId = lPlayer.PlayerId and WeekId = lPrevWeek;
              exception
                  when no_data_found then
                      lSacksAllowed := 0;
              end;          
          end if;                     
                 
          -- Add a sack allowed stat entry
          lSacksAllowed := pYTDSA - lSacksAllowed;
      
          if(lSacksAllowed > 0) then
              add_raw_stats( lPlayer.PlayerId,
                             lPlayer.RealTeamId,
                             lPlayer.OpponentId,
                             lWeekId,
                             75, -- SacksAllowed id. Ignore the fact that this is a magic number...
                             lSacksAllowed);
          end if;
       
          -- Update the week's OL record for this player or create a new one if it doesn't exist
          begin
              select oid into lOid
              from tblOLStats
              where PlayerId = lPlayer.PlayerId and WeekId = lWeekId;
      
              update tblOLStats
              set YTDSacksAllowed = pYTDSA,
                  YTDFalseStarts = pYTDFS,
                  YTDHolding = pYTDH 
              where oid = lOid;
      
          exception
              when no_data_found then
                  insert into tblOLStats
                  ( PlayerId, WeekId, YTDSacksAllowed, YTDFalseStarts, YTDHolding )
                  values ( lPlayer.PlayerId, lWeekId, pYTDSA, pYTDFS, pYTDH );
          end; 
      end if;  
      close lPlayers;   
  end;
-------------------------------------------------------------------------------------------------------------------------------------------
  procedure fetch_statsinc_players( pPlayers out sys_refcursor )
  as
  begin
    open pPlayers for
      select *
      from tblStatsINCPlayers;
  end;
-------------------------------------------------------------------------------------------------------
  procedure fetch_game_information( pSeason in tblWeeks.Season%type, 
                                    pWeek in tblWeeks.WeekNumber%type,
                                    pHome in tblRealTeams.teamabbreviation%type,
                                    pVisitor in tblRealTeams.teamabbreviation%type,
                                    gameInfo out sys_refcursor)
  as
  begin
    open gameInfo for
      select n.oid as NFLgameId,
        w.oid as WeekId,
        rt1.oid as HomeTeamId,
        rt1.teamabbreviation as Home,
        rt1.teamname as HomeName,
        rt2.oid as VisitingTeamId,
        rt2.teamabbreviation as Visitor,
        rt2.teamname as VisitorName
      from tblnflgames n
      inner join tblweeks w on n.weekid=w.oid
      inner join tblrealteams rt1 on rt1.oid = n.hometeamid
      inner join tblrealteams rt2 on rt2.oid = n.visitingteamid
      where w.season = pSeason and w.weeknumber = pWeek and rt1.teamabbreviation = pHome and rt2.teamabbreviation = pVisitor;
  end;
          
------------------------------------------------------------------------------------------------------- 
  function fetch_gameid_for_team( pSeason in tblWeeks.Season%type, 
                                    pWeek in tblWeeks.WeekNumber%type,
                                    pTeamId in tblRealTeams.oid%type) return tblnflgames.oid%type
  as  
    lOid tblnflgames.oid%type;
  begin
      select n.oid into lOid
      from tblnflgames n
      inner join tblweeks w on n.weekid=w.oid
      where w.season = pSeason and w.weeknumber = pWeek and (n.hometeamid = pTeamId or n.visitingteamid = pTeamId);   
      
  return lOid;
  end;
          
------------------------------------------------------------------------------------------------------- 

  procedure add_play( pGameID in tblNFLGames.oid%type,
                      pTeamID in tblRealTeams.oid%type,
                      pWhen in tblPlays.whenoccured%type,
                      pText in tblPlays.text%type)           
  as    
    cursor lPlays is
      select *  
      from tblPlays
      where GameID = pGameID and TeamID = pTeamID and WhenOccured = pWhen; 
      
    lPlay tblPlays%rowtype;  
  begin     
    open lPlays;
    fetch lPlays into lPlay;
               
    if(lPlays%found) then
      if(lPlay.text <> pText) then
        update tblPlays set text = pText,
                            Processed = null 
        where oid = lPlay.oid;
      end if;
    else
      insert into tblPlays (GameID, TeamID, WhenOccured, Text) values(pGameID, pTeamID, pWhen, pText); 
    end if;  
    commit;
  end;                    
                         
------------------------------------------------------------------------------------------------------- 
  procedure unprocessed_plays_by_week( pSeason in tblWeeks.Season%type, 
                                       pWeek in tblWeeks.WeekNumber%type,
                                       gameInfo out sys_refcursor) 
  as
  begin 
     open gameInfo for
       select p.*
       from tblPlays p
       inner join tblnflgames n on p.gameid = n.oid
       inner join tblWeeks w on w.oid = n.weekid
       where w.season = pSeason and w.weeknumber = pWeek and p.processed is null
       order by gameid, p.oid;
  end;
-------------------------------------------------------------------------------------------------------  
  function get_opponent( pTeamId in tblRealTeams.oid%type, pGameId in tblNFLGames.oid%type) return tblRealTeams.oid%type
  as
    lOid tblRealTeams.oid%type;
  begin 
       select rt.oid into lOid
       from tblPlays p
       inner join tblNFLGames ng on ng.oid = p.gameid
       inner join tblRealTeams rt on rt.oid = (case when ng.hometeamid = p.teamid then ng.visitingteamid else ng.hometeamid end)
       where p.teamid = pTeamId and p.gameid = pGameId and rownum =1;
  
  return lOid;     
  end;
------------------------------------------------------------------------------------------------------- 
  function get_player_id(pGameId in tblNFLgames.oid%TYPE, pJerseyNum in tblplayers.JerseyNumber%type, pLastName in tblPlayers.LastName%type, pFirstName in varchar2) 
  return tblPlayers.oid%type
  as
    playerid tblPlayers.oid%TYPE;
  begin
    begin
      select oid into playerid 
      from tblplayers
      where realteamid in ((select hometeamid from tblnflgames where oid = pGameId),
                           (select visitingteamid from tblnflgames where oid = pGameId))
      and JerseyNumber = pJerseyNum and LastName = pLastName and FirstName like (pFirstName || '%');
    exception
      when no_data_found then 
      select oid into playerid 
      from tblplayers
      where realteamid in ((select hometeamid from tblnflgames where oid = pGameId),
                           (select visitingteamid from tblnflgames where oid = pGameId))
      and JerseyNumber = pJerseyNum and LastName = pLastName;
    end;
          
    return playerid;  
    
  end;
------------------------------------------------------------------------------------------------------- 
  function get_player_id_nj(pGameId in tblNFLgames.oid%TYPE, pTeamId in tblPlayers.RealTeamId%type, pLastName in tblPlayers.LastName%type, pFirstName in varchar2) 
  return tblPlayers.oid%type
  as
    playerid tblPlayers.oid%TYPE;
  begin
    begin
      select oid into playerid 
      from tblplayers
      where realteamid = pTeamId
      and LastName = pLastName and FirstName like (pFirstName || '%');
    exception
      when no_data_found then 
      select oid into playerid 
      from tblplayers
      where realteamid = pTeamId
      and LastName = pLastName;
    end;
          
    return playerid;  
    
  end;
-------------------------------------------------------------------------------------------------------   
  
  function get_st_player_id(pType in tblPositions.position%type, pTeamId in tblPlayers.RealTeamId%type) 
  return tblPlayers.oid%type
  as
    playerid tblPlayers.oid%type;
  begin
    
    select oid into playerid
    from tblPlayers
    where PositionId = (select oid from tblPositions where Position = pType) and RealTeamId = pTeamId;
                                                           
    return playerid;
  end;
-------------------------------------------------------------------------------------------------------   
  procedure get_game_info( pPlayer in tblPlayers.oid%type, 
                           pGameId in tblNFLGames.oid%type,
                           gameInfo out sys_refcursor)  
  as
  begin
    open gameInfo for
       select rt.oid as OppID, p.TeamId
       from tblPlays p
       inner join tblplayers pl on pl.realteamid = p.teamid
       inner join tblNFLGames ng on ng.oid = p.gameid
       inner join tblRealTeams rt on rt.oid = (case when ng.hometeamid = p.teamid then ng.visitingteamid else ng.hometeamid end)
       where pl.oid = pPlayer and p.gameid = pGameId and rownum =1;    
  end;                                      
 -------------------------------------------------------------------------------------------------------     
  procedure gsis_add_blocking_performance( pTeamAbbrev nvarchar2,
                              pSeason tblWeeks.Season%TYPE,
                              pWeek tblWeeks.Week%TYPE,
                              pTotalCarries tblBlockingPerformances.TotalCarries%TYPE,
                              pTotalRushYards tblBlockingPerformances.TotalRushYards%TYPE,
                              pCarriesMiddle tblBlockingPerformances.CarriesMiddle%TYPE,
                              pYardsMiddle tblBlockingPerformances.YardsMiddle%TYPE,
                              pCarriesLeft tblBlockingPerformances.CarriesLeft%TYPE,
                              pYardsLeft tblBlockingPerformances.YardsLeft%TYPE,
                              pCarriesRight tblBlockingPerformances.CarriesRight%TYPE,
                              pYardsRight tblBlockingPerformances.YardsRight%TYPE,
                              pPassAttempts tblBlockingPerformances.PassAttempts%TYPE,
                              pSacksAllowed tblBlockingPerformances.SacksAllowed%TYPE,
                              pPassYards tblBlockingPerformances.PassYards%TYPE,
                              pRushTDS tblBlockingPerformances.RushTDS%TYPE)
as

    lNFLTeamId tblRealTeams.oid%TYPE;
    lWeekId tblWeeks.oid%TYPE;

begin
    -- find the team id
    lNFLTeamId := sf_map_team( pTeamAbbrev );
    
    -- find the week id
    select oid into lWeekId
    from tblweeks
    where weeknumber=pWeek and season=pSeason;

    -- add the record
    scoring.add_blocking_stats( lNFLTeamId, lWeekId, pTotalCarries, pTotalRushYards, 
            pCarriesMiddle, pYardsMiddle, pCarriesLeft, pYardsLeft, pCarriesRight, pYardsRight,
            pPassAttempts, pSacksAllowed, pPassYards, pRushTDS );
end;
                                           
 -------------------------------------------------------------------------------------------------------     
  procedure gsis_add_player_raw_stat( pGSIS tblplayers.gsis%TYPE, 
                                      pSeason tblWeeks.season%TYPE, 
                                      pWeek tblWeeks.week%TYPE, 
                                      pStatId tblStatTypes.oid%TYPE,
                                      pValue tblRawStatEntries.value%TYPE )
  as
  
    lPlayerId tblPlayers.oid%TYPE;
    lPositionId tblPlayers.positionid%TYPE;
    lPosition tblPositions.position%TYPE;
    lWeekid tblWeeks.oid%TYPE;
    lRawStatId tblRawStats.oid%TYPE;
    lNFLTeamId tblRealTeams.oid%TYPE;
    lOpponentId tblRealTeams.oid%TYPE;
    lA tblRealTeams.oid%TYPE;
    lB tblRealTeams.oid%TYPE;
    
  begin
    
    begin
        select pl.oid, positionid, po.position, realteamid into lPlayerId, lPositionId, lPosition, lNFLTeamId
        from tblplayers pl 
            join tblpositions po on po.oid = pl.positionid
        where gsis = pGsis;
    exception
        when no_data_found then
            dbms_output.put_line('Couldnt find player ' || pGsis);
            return;
    end;
    
    select oid into lWeekId
    from tblweeks
    where weeknumber=pWeek and season=pSeason;
    
    -- need opponent id; find the nflgame and pick the other one
    select hometeamid, visitingteamid into lA, lB
    from tblnflgames
    where weekid=lWeekId and ( hometeamid = lNFLTeamId or visitingteamid = lNFLTeamId );
    
    if lA = lNFLTeamId then 
        lOpponentId := lB;
    else 
        lOpponentId := lA;
    end if;
    
    begin
        select oid into lRawStatId
        from tblRawStats
        where weekid=lWeekid and playerid=lPlayerId;
    exception
        when no_data_found then
            insert into tblRawStats (playerid, realteamid, opponentid, weekid, positionid, positiontext )
            values (lPlayerId, lNFLTeamId, lOpponentId, lWeekId, lPositionId, lPosition )
            returning oid into lRawStatId;
    end;
    
    insert into tblrawstatentries (RawStatId, statid, value )
    values (lRawStatId, pStatId, pValue );
    
  end;
     
-------------------------------------------------------------------------------------------------------     
  procedure do_interim_scoring( pWeekId tblWeeks.oid%TYPE )
    as
     x number := 0;
     lWeek number := 0;
     lSeason number := 0;
    begin
    
    select weeknumber, season into lWeek, lSeason from tblweeks where oid = pWeekId;

    -- jonah jackson nonsense
--    update tblrawstats set playerid=24242, positionid=3 
--    where oid in (select oid from tblrawstats where weekid=pWeekId and playerid=22347);
    
    -- tyler/tyron nonsense?
    
    blocking.do_all_blocking_stuff( lSeason, lWeek );
    scoring.process_scores(pWeekId);
    scoring.update_boxscores();

    x := stats.update_player_averages();
    end;
-------------------------------------------------------------------------------------------------------     
  procedure do_final_scoring( pWeekId tblWeeks.oid%TYPE )
    as
     x number := 0;
     lWeek number := 0;
     lSeason number := 0;
    begin

    select weeknumber, season into lWeek, lSeason from tblweeks where oid = pWeekId;

    scoring.do_interim_scoring( pWeekId );
    
    x := stats.generate_score_report(lWeek, lSeason);
    
    update tblplayers set injurystatus='' where length(injurystatus)>0;
    
    pickem.set_pickem_tiebreaker(pWeekId);

    end;
-------------------------------------------------------------------------------------------------------     
procedure add_player_snaps( pGSIS tblplayers.gsis%TYPE, 
                                      pSeason tblWeeks.season%TYPE, 
                                      pWeek tblWeeks.week%TYPE, 
                                      pOffSnaps tblRawStatEntries.value%TYPE,
                                      pOffPct tblRawStatEntries.value%TYPE,
                                      pDefSnaps tblRawStatEntries.value%TYPE,
                                      pDefPct tblRawStatEntries.value%TYPE,
                                      pSTSnaps tblRawStatEntries.value%TYPE,
                                      pSTPct tblRawStatEntries.value%TYPE
                                      )
  as
  
    lPlayerId tblPlayers.oid%TYPE;
    lPositionId tblPlayers.positionid%TYPE;
    lPosition tblPositions.position%TYPE;
    lWeekid tblWeeks.oid%TYPE;
    lRawStatId tblRawStats.oid%TYPE;
    lNFLTeamId tblRealTeams.oid%TYPE;
    lOpponentId tblRealTeams.oid%TYPE;
    lA tblRealTeams.oid%TYPE;
    lB tblRealTeams.oid%TYPE;
    
  begin
    
    begin
        select pl.oid, positionid, po.position, realteamid into lPlayerId, lPositionId, lPosition, lNFLTeamId
        from tblplayers pl 
            join tblpositions po on po.oid = pl.positionid
        where gsis = pGsis;
    exception
        when no_data_found then
            dbms_output.put_line('Couldnt find player ' || pGsis);
            return;
    end;
    
    select oid into lWeekId
    from tblweeks
    where weeknumber=pWeek and season=pSeason;
    
    -- need opponent id; find the nflgame and pick the other one
    select hometeamid, visitingteamid into lA, lB
    from tblnflgames
    where weekid=lWeekId and ( hometeamid = lNFLTeamId or visitingteamid = lNFLTeamId );
    
    if lA = lNFLTeamId then 
        lOpponentId := lB;
    else 
        lOpponentId := lA;
    end if;
    
    begin
        select oid into lRawStatId
        from tblRawStats
        where weekid=lWeekid and playerid=lPlayerId;
    exception
        when no_data_found then
            insert into tblRawStats (playerid, realteamid, opponentid, weekid, positionid, positiontext )
            values (lPlayerId, lNFLTeamId, lOpponentId, lWeekId, lPositionId, lPosition )
            returning oid into lRawStatId;
    end;
    
    UpsertRawStatEntry( lRawStatId, 88, pOffSnaps );
    UpsertRawStatEntry( lRawStatId, 89, pOffPct );
    UpsertRawStatEntry( lRawStatId, 90, pDefSnaps );
    UpsertRawStatEntry( lRawStatId, 91, pDefPct );
    UpsertRawStatEntry( lRawStatId, 92, pSTSnaps );
    UpsertRawStatEntry( lRawStatId, 93, pSTPCT );
        
  end;
  --------
  procedure UpsertRawStatEntry( pRawStatId tblRawStats.oid%TYPE, 
                                pStatTypeId tblStatTypes.oid%TYPE,
                                pValue tblRawStatEntries.value%TYPE )
    as
        lRawStatEntryId tblRawStatEntries.oid%TYPE;
    begin
    
        begin
            select oid into lRawStatEntryId
            from tblRawStatEntries
            where rawstatid = pRawStatId and StatId = pStatTypeId;
            
            update tblRawStatEntries
            set value = pValue where oid = lRawStatEntryId;
        exception
            when no_data_found then
                insert into tblRawStatEntries
                ( RawStatId, StatId, Value )
                values( pRawStatId, pStatTypeId, pValue );
        end;
        
    end;
  
end;

/
--------------------------------------------------------
--  DDL for Package Body SECURITY
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE PACKAGE BODY "NETFL"."SECURITY" as

--------------------------------------------------------------------------------------------------------
  function fetch_security(pSecurity out basic_types.curvar_type) 
    return number
  as
  begin
    return -1;
  end;
  

--------------------------------------------------------------------------------------------------------
  function fetch_security_as_login(pUserName in tblSecurity.username%TYPE, pPassword in tblSecurity.password%TYPE, pSecurity out basic_types.curvar_type) 
    return number
  as
  begin
    
    open pSecurity for
      SELECT *
      FROM tblSecurity
      WHERE 
        username = pUsername 
        AND Password = pPassword;
      
    return 0;
  end;

--------------------------------------------------------------------------------------------------------
  function fetch_security_byid(pID in number, pSecurity out basic_types.curvar_type) 
    return number
  as
  begin
    return -1;
  end;
  
--------------------------------------------------------------------------------------------------------
  function set_password(pUserName in tblSecurity.username%TYPE, pPassword in tblSecurity.password%TYPE)
    return number
  as
  begin
    update "TBLSECURITY"
    set PASSWORD=pPassword
    where USERNAME=pUserName;
    
    return 0;
    
  end;
  
--------------------------------------------------------------------------------------------------------
function is_admin(pUserName in tblSecurity.username%TYPE)
  return number
  as
    lRetVal number;
  begin
    select tblSecurity.Admin into lRetVal
    from tblSecurity
    where Username = pUserName;
    
    return lRetVal;
  end;
--------------------------------------------------------------------------------------------------------
  
end;

/
--------------------------------------------------------
--  DDL for Package Body STATS
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE PACKAGE BODY "NETFL"."STATS" is  
  
--------------------------------------------------------------------------------------------------------  
  function add_player_performance( pPlayerId tblPlayers.oid%TYPE, pPoints number, pRushYards number, pRushTDs number, pWeek tblWeeks.weeknumber%TYPE, pSeason number )   
    return number  
  as  
    
    lWeekId tblWeeks.oid%TYPE;  
    lTemp number;  
    
  begin  
    
    -- find the week  
    select oid into lWeekId  
    from tblWeeks  
    where weeknumber = pWeek and season = pSeason;  
      
    -- is this performance already in the system:1  
    begin  
      select oid into lTemp  
      from tblPerformances  
      where playerid = pPlayerId and weekid = lWeekId;  
        
      -- if we got this far, its already in the system; update it  
      update tblPerformances  
      set   
        playerscore = pPoints,  
        rushyards = pRushYards,  
        rushtds = pRushTDs  
      where oid = lTemp;  
        
    exception  
      when no_data_found then  
        -- wasn't here before, therefor no blocking points to stash  
        -- create the performance  
        insert into tblPerformances  
        ( PlayerId, WeekId, PlayerScore, RushYards, RushTDs )  
        values( pPlayerId, lWeekId, pPoints, pRushYards, pRushTDs );  
    end;  
        
    return 0;  
  end;  
    
--------------------------------------------------------------------------------------------------------  
  function fetch_report_list( pReports out sys_refcursor )   
    return number  
  as  
  begin  
    
    open pReports for  
      select OID, REPORTNAME  
      from tblReports  
      order by SortOrder;  
    
    return 0;  
  end;  
    
--------------------------------------------------------------------------------------------------------  
  function fetch_custom_report( pReportId tblReports.oid%TYPE, pOutputData out sys_refcursor )   
    return number  
  as  
  begin  
    
    open pOutputData for  
    select *  
    from tblReports  
    where oid = pReportId;  
      
    
    return 0;  
  end;  
     
--------------------------------------------------------------------------------------------------------  
  function fetch_detailed_player_stats( pPlayerId tblPlayers.oid%TYPE, pSeason number, pStats out sys_refcursor )   
    return number  
  as  
    lSeason number := 0;  
  begin  
    
    lSeason := pSeason;  
    if lSeason = 0 then  
      lSeason := schedule.get_stat_season();  
    end if;  
    
--    open pStats for  
--      select     
--        pl.oid,   
--        pl.FirstName || ' ' || pl.LastName || ' ' || LTRIM(RTRIM(po.Position)) || ' ' || LTRIM(RTRIM(r.TeamAbbreviation)) as Player,  
--        t.TeamAbbrev,   
--        w.Week,   
--        pe.PlayerScore,  
--        pe.BlockingPoints,  
--        pa.AveragePoints,  
--        lSeason as Season  
--      from tblPerformances pe  
--        join tblPlayers pl  
--          join tblpositions po  
--          on po.oid = pl.positionid  
--          left outer join tblteams t  
--          on t.oid=pl.teamid  
--          left outer join tblrealteams r  
--          on r.oid = pl.realteamid  
--          left outer join tblplayeraverages pa  
--          on pa.playerid=pPlayerId  
--        on pe.playerid=pl.oid  
--        join tblweeks w  
--        on pe.weekid=w.oid  
--      where     
--        pl.oid=pPlayerId  
--        and w.season=lSeason  
--        and pa.season=lSeason  
--      order by pl.oid, pe.weekid;  
    
    open pStats for  
      select     
        pl.oid,   
        pl.FirstName || ' ' || pl.LastName || ' ' || LTRIM(RTRIM(po.Position)) || ' ' || LTRIM(RTRIM(rt.TeamAbbreviation)) as Player,  
        t.TeamAbbrev,   
        w.Week,   
        nvl(pe.PlayerScore, 0 ) as PlayerScore, 
        pe.BlockingPoints,  
        pa.AveragePoints,  
        lSeason as Season,
        r.status,
        r.positiontext
      from tblrawstats r
          join tblplayers pl
              join tblpositions po  
              on po.oid = pl.positionid  
              left outer join tblteams t  
              on t.oid=pl.teamid  
              left outer join tblrealteams rt
              on rt.oid = pl.realteamid  
              left outer join tblplayeraverages pa  
              on pa.playerid = pPlayerId  
          on pl.oid = r.playerid
          left outer join tblPerformances pe  
          on pe.rawstatid = r.oid  
        join tblweeks w  
        on r.weekid=w.oid  
      where     
        pl.oid=pPlayerId  
        and w.season=lSeason  
        and pa.season=lSeason  
      order by pl.oid, r.weekid;  
      
    return 0;  
  end;  
--------------------------------------------------------------------------------------------------------  
  
  procedure fetch_all_player_stats( pPlayerId tblPlayers.oid%TYPE, pData out sys_refcursor )  
  as  
  begin  
  
--    open pData for  
--      select     
--        pl.oid,   
--        pl.FirstName || ' ' || pl.LastName || ' ' || LTRIM(RTRIM(po.Position)) || ' ' || LTRIM(RTRIM(r.TeamAbbreviation)) as Player,  
--        t.TeamAbbrev,   
--        w.Week,   
--        pe.PlayerScore,  
--        pe.BlockingPoints,  
--        pe.playerscore + nvl( pe.blockingpoints, 0 ) as TotalPoints,  
--        w.season  
--      from tblPerformances pe  
--        join tblPlayers pl  
--          join tblpositions po  
--          on po.oid = pl.positionid  
--          left outer join tblteams t  
--          on t.oid=pl.teamid  
--          left outer join tblrealteams r  
--          on r.oid = pl.realteamid  
--        on pe.playerid=pl.oid  
--        join tblweeks w  
--        on pe.weekid=w.oid  
--      where     
--        pl.oid=pPlayerId  
--      order by w.season desc, pe.weekid desc;  
      
    open pData for  
      select     
        pl.oid,   
        pl.FirstName || ' ' || pl.LastName || ' ' || LTRIM(RTRIM(po.Position)) || ' ' || LTRIM(RTRIM(rt.TeamAbbreviation)) as Player,  
        t.TeamAbbrev,   
        w.Week,   
        pe.PlayerScore,  
        pe.BlockingPoints,  
        nvl( pe.playerscore, 0 ) + nvl( pe.blockingpoints, 0 ) as TotalPoints,  
        w.season,  
        r.status,
        r.positiontext,
        get_stat_details( w.oid, pl.oid ) as Details
      from tblrawstats r
          join tblplayers pl
              join tblpositions po  
              on po.oid = pl.positionid  
              left outer join tblteams t  
              on t.oid=pl.teamid  
              left outer join tblrealteams rt
              on rt.oid = pl.realteamid  
          on pl.oid = r.playerid
          left outer join tblPerformances pe  
          on pe.rawstatid = r.oid  
        join tblweeks w  
        on r.weekid=w.oid  
      where     
        pl.oid=pPlayerId  
      order by w.season desc, r.weekid desc;  

  end;  
  
--------------------------------------------------------------------------------------------------------  
  function get_report_name( pReportId tblReports.oid%TYPE )   
    return tblReports.ReportName%TYPE  
  as  
    lRetVal tblReports.ReportName%TYPE;  
  begin  
    
    select ReportName into lRetVal  
    from tblReports  
    where oid = pReportId;  
    
    return lRetVal;  
  end;  
    
--------------------------------------------------------------------------------------------------------  
  function update_player_averages( pSeason number := null )   
    return number  
  as  
    
    lSeason number;  
    
--    cursor lPlayers( pSeason number ) is  
--      select   
--        p.oid,  
--        avg( nvl( playerscore, 0 ) + nvl( blockingpoints, 0 ) ) as point_avg,  
--        stddev( nvl( playerscore, 0 ) + nvl( blockingpoints, 0 ) ) as stddev,  
--        count( pe.oid ) as games  
--      from tblplayers p  
--        join tblPerformances pe  
--          join tblweeks w  
--          on w.oid = pe.weekid  
--        on pe.playerid = p.oid  
--      where   
--        w.season = pSeason 
--      group by p.oid;  
      
    cursor lPlayers( pSeason number ) is  
      select   
        p.oid,  
        avg( nvl( playerscore, 0 ) + nvl( blockingpoints, 0 ) ) as point_avg,  
        stddev( nvl( playerscore, 0 ) + nvl( blockingpoints, 0 ) ) as stddev,  
        count( r.oid ) as games  
      from tblplayers p
          join tblrawstats r
              left outer join tblperformances pe
              on pe.rawstatid = r.oid
              join tblweeks w
              on w.oid = r.weekid
          on r.playerid = p.oid
      where   
        w.season = pSeason and ((r.status <> 'NA') or (r.status is null))
      group by p.oid;  
    
  begin  
  
    if pSeason is null then   
      lSeason := schedule.get_current_season();  
    else  
      lSeason := pSeason;  
    end if;  
  
    -- nuke any existing performance records  
    delete from tblPlayerAverages  
    where season = lSeason;  
  
    -- loop through the players updating their average    
    for stat_rec in lPlayers( lSeason ) loop  
  
      if stat_rec.point_avg is not null then  
          
        -- add the perf record  
        insert into tblPlayerAverages  
        ( playerid, season, averagepoints, games, stddev )  
        values  
        ( stat_rec.oid, lSeason, stat_rec.point_avg, stat_rec.games, stat_rec.stddev );  
          
      end if;  
        
    end loop;  
    
    return 0;  
  end;  
    
--------------------------------------------------------------------------------------------------------  
  function generate_score_report( pWeek tblWeeks.weeknumber%TYPE, pSeason tblWeeks.season%TYPE )   
    return number  
  as  
      
    cursor lGames( pWeekId tblWeeks.oid%TYPE ) is  
      select oid, hometeamid, visitorteamid  
      from tblGames  
      where weekid = pWeekid;  
        
    lHomeOffense number;  
    lHomeDefense number;  
    lAwayOffense number;  
    lAwayDefense number;    
    lHomeScore number;  
    lAwayScore number;  
      
    lWinningTeamId tblTeams.oid%TYPE := null;  
    lWeekId tblWeeks.oid%TYPE;  
      
  begin  
    
    select oid into lWeekId  
    from tblWeeks  
    where season = pSeason and weeknumber = pWeek;  
    
    for game_rec in lGames( lWeekId ) loop  
      
      lHomeOffense := calc_offensive_total( game_rec.oid, game_rec.hometeamid );  
      lAwayOffense := calc_offensive_total( game_rec.oid, game_rec.visitorteamid );  
      lHomeDefense := calc_defensive_total( game_rec.oid, game_rec.hometeamid );  
      lAwayDefense := calc_defensive_total( game_rec.oid, game_rec.visitorteamid );  
  
      lHomeScore := lHomeOffense - lAwayDefense;  
      lAwayScore := lAwayOffense - lHomeDefense;  
dbms_output.put_line( 'homescore is ' || lHomeScore || ' awayscore is ' || lAwayScore );  
      if lAwayScore > lHomeScore then  
        lWinningTeamId := game_rec.visitorteamid;  
      elsif lHomeScore > lAwayScore then  
        lWinningTeamId := game_rec.hometeamid;  
      end if;  
      
      
      if lHomeScore < 0 then  
        lAwayScore := lAwayScore - lHomeScore;  
        lHomeScore := 0;  
      end if;  
        
      if lAwayScore < 0 then  
        lHomeScore := lHomeScore - lAwayScore;  
        lAwayScore := 0;  
      end if;  
        
      lHomeScore := round( lHomeScore / 2, 0 );  
      lAwayScore := round( lAwayScore / 2, 0 );  
        
      if lAwayScore = 1 then  
        lAwayScore := 0;  
      end if;  
        
      if lHomeScore = 1 then  
        lHomeScore := 0;  
      end if;  
      
      -- create tblTeamPerformance records  
      delete tblTeamPerformances  
      where   
        gameid = game_rec.oid   
        and ( TeamId = game_rec.HomeTeamId or TeamId = game_rec.visitorteamid );  
  
      insert into tblTeamPerformances  
      ( TeamId, GameId, OffensivePoints, DefensivePoints, PointsScored, PointsAllowed )  
      values  
      ( game_rec.HomeTeamId, game_rec.oid, lHomeOffense, lHomeDefense, lHomeScore, lAwayScore );  
  
      insert into tblTeamPerformances  
      ( TeamId, GameId, OffensivePoints, DefensivePoints, PointsScored, PointsAllowed )  
      values  
      ( game_rec.visitorteamid, game_rec.oid, lAwayOffense, lAwayDefense, lAwayScore, lHomeScore );  
  
      -- update the tblGames record with the results  
      update tblGames  
      set WinningTeamId = lWinningTeamId, HomeScore = lHomeScore, AwayScore = lAwayScore  
      where oid = game_rec.oid;  
  
    end loop;  
    
    return 0;  
  end;  
--------------------------------------------------------------------------------------------------------  
  function calc_offensive_total( pGameId tblGames.oid%TYPE, pTeamId tblTeams.oid%TYPE )   
    return number  
  as  
    lRetVal number;  
    lHomeTeam tblGames.HomeTeamId%TYPE;   
    --lWeekId tblWeeks.oid%TYPE;  
  begin  
  
  --select weekid into lWeekId  
  --from tblGames  
  --where oid=pGameId;  
    
  --select   sum(CASE status WHEN 'S' THEN playerscore WHEN 'B' THEN round(playerscore / 4, 0) WHEN 'I' THEN 0 END)  
  --  into lRetVal  
  --from tblLineups l  
  --  join tblPlayers p  
  --    join tblrealteams r  
  --   on r.oid=p.realteamid  
  --    join tblPositions pg  
  --    on pg.position=p.position  
  --  on p.oid=l.playerid  
  --  left outer join tblPerformances pe  
  --  on pe.playerid=l.playerid and pe.weekid=lWeekId  
  --where   
  --  l.gameid=pGameId   
  --  and l.teamid=pTeamId   
  --  and pg.SideOfBall='o';  
    
    select HomeTeamId into lHomeTeam  
    from tblGames  
    where oid = pGameId;  
      
    select sum(Contribution) into lRetVal  
    from vwOffensiveContributions  
    where GameId = pGameId and TeamId = pTeamId  
    group by TeamId;  
      
    if(pTeamId = lHomeTeam) then  
      lRetVal := lRetVal + 4;  
    end if;  
      
    return lRetVal;  
  end;  
    
--------------------------------------------------------------------------------------------------------  
  function calc_defensive_total( pGameId tblGames.oid%TYPE, pTeamId tblTeams.oid%TYPE )   
    return number  
  as  
    lRetVal number;  
    --lWeekId tblWeeks.oid%TYPE;  
  begin  
  
  --select weekid into lWeekId  
  --from tblGames  
  --where oid=pGameId;  
    
  --select   sum(CASE status WHEN 'S' THEN playerscore WHEN 'B' THEN round(playerscore / 2, 0) WHEN 'I' THEN 0 END)  
  --  into lRetVal  
  --from tblLineups l  
  --  join tblPlayers p  
  --    join tblrealteams r  
  --    on r.oid=p.realteamid  
  --    join tblPositions pg  
  --    on pg.position=p.position  
  --  on p.oid=l.playerid  
  --  left outer join tblPerformances pe  
  --  on pe.playerid=l.playerid and pe.weekid=lWeekId  
  --where   
  --  l.gameid=pGameId   
  --  and l.teamid=pTeamId   
  --  and pg.SideOfBall='d';  
  
    select sum(Contribution) into lRetVal  
    from vwDefensiveContributions  
    where GameId = pGameId and TeamId = pTeamId;  
  
        
    return lRetVal;  
  end;  
    
--------------------------------------------------------------------------------------------------------  
function get_player_info( pPlayerId tblPlayers.oid%TYPE, pWeekId tblRawStats.WeekId%TYPE )  
return varchar  
as              
  lRetVal varchar(128);   
  lSeason number;  
begin              
  select season into lSeason  
  from tblweeks               
  where oid = pWeekId;  
    
  select Player into lRetVal  from (select FirstName || ' ' || LastName || ' ' || LTRIM(RTRIM(Position)) || ' ' || LTRIM(RTRIM(TeamAbbreviation)) as Player 
  --from vwplayerinfo--p.oid,  
       --  p.lastname,  
       --  p.firstname,  
       --  rp.position,  
       --  rt.TeamAbbreviation,  
       --  r.weekid  
  from tblplayers p  
  left outer join tblrawstats r  
    inner join tblpositions rp on rp.oid=r.positionid  
    inner join tblrealteams rt on rt.oid=r.realteamid  
  on p.oid=r.playerid and r.weekid in (select oid from tblweeks where season = lSeason) 
  where PlayerId = pPlayerId and weekid in (select oid from tblweeks where season = lSeason)
  order by r.weekid desc)  
  where rownum=1;  
    
  return lRetVal;  
end;
--------------------------------------------------------------------------------------------------------  
function get_player_position( pPlayerId tblPlayers.oid%TYPE, pWeekId tblWeeks.oid%TYPE )  
return varchar  
as              
  lRetVal varchar(10);   
  lSeason number;  
begin              
  select season into lSeason  
  from tblweeks               
  where oid = pWeekId;  
    
  select case when StatPosition is not null then StatPosition else CurrentPosition end into lRetVal
  from (select LTRIM(RTRIM(rp.Position)) as StatPosition, LTRIM(RTRIM(cp.Position)) as CurrentPosition
	  from tblplayers p  
	  left outer join tblrawstats r  
	    inner join tblpositions rp on rp.oid=r.positionid   
	  on p.oid=r.playerid and r.weekid in (select oid from tblweeks where season = lSeason) 
	  inner join tblpositions cp on p.positionid=cp.oid
	  where p.oid = pPlayerId
	  order by r.weekid desc)  
  where rownum=1;  
 
  return lRetVal;  
end; 
--------------------------------------------------------------------------------------------------------  
function get_player_team( pPlayerId tblPlayers.oid%TYPE, pWeekId tblWeeks.oid%TYPE )  
return varchar  
as              
  lRetVal varchar(4);   
  lSeason number;  
begin              
  select season into lSeason  
  from tblweeks               
  where oid = pWeekId;  
    
  select case when StatTeam is not null then StatTeam else CurrentTeam end into lRetVal
  from (select LTRIM(RTRIM(rt.TeamAbbreviation)) as StatTeam, LTRIM(RTRIM(ct.TeamAbbreviation)) as CurrentTeam
	  from tblplayers p  
	  left outer join tblrawstats r   
	  on p.oid=r.playerid and r.weekid in (select oid from tblweeks where season = lSeason)
	  left outer join tblrealteams rt on rt.oid=r.realteamid 
	  inner join tblrealteams ct on p.realteamid=ct.oid 
	  where p.oid = pPlayerId
	  order by r.weekid desc)  
  where rownum=1;  
    
  return lRetVal;  
end;   
--------------------------------------------------------------------------------------------------------  
function fetch_offensive_scores( pGameId tblGames.oid%TYPE, pTeamId tblTeams.oid%TYPE, pStats out sys_refcursor )  
return number  
as  
  status number := 0;  
begin  
  dbms_output.put_line( 'fetch_offensive_scores: Begin' );  
    
  open pStats for  
--    select *  
--    from vwOffensiveContributions  
--    where GameId = pGameId and TeamId = pTeamId;    
  
SELECT    
  p.oid as PlayerId,   
  case when (stats.get_player_info(p.oid,g.weekid) is not null) then get_player_info(p.oid,g.weekid) else p.FirstName || ' ' || p.LastName || ' ' || LTRIM(RTRIM(pg.Position)) || ' ' || LTRIM(RTRIM(t.TeamAbbreviation)) end as Player,  
  pg.Position,  
  li.TeamID,  
  g.HomeTeamId,  
  g.oid as GameId,   
  li.status,  
  --g.oid as Contribution  
  pe.playerscore,  
  pe.rushyards,  
  pe.rushtds,  
  pe.WeekId,  
  CASE li.status   
    WHEN 'S' THEN nvl(pe.playerscore,0) + nvl(pe.blockingpoints,0)  
    WHEN 'B' THEN round((nvl(pe.playerscore,0) + nvl(pe.blockingpoints,0)) / 4, 0 )  
    WHEN 'I' THEN 0  
    END AS Contribution,
  li.ishb  
FROM  tblWeeks w  
  INNER JOIN tblGames g   
    INNER JOIN tblLineups li   
      INNER JOIN tblPlayers p   
        INNER JOIN tblRealTeams t   
        ON p.RealTeamId = t.oid  
        INNER JOIN tblPositions pg   
        ON pg.oid = p.Positionid   
      ON p.oid = li.PlayerID   
    ON g.oid = li.GameId   
    left outer JOIN tblPerformances pe   
    ON pe.PlayerId = li.PlayerId and g.WeekId = pe.WeekId  
  ON g.WeekId = w.oid  
WHERE pg.SideOfBall = 'O' and g.oid = pGameId and li.teamId = pTeamId  
order by pg.SortOrder;        
  
  dbms_output.put_line( 'fetch_offensive_scores: End with status ' || TO_CHAR( status ) );  
  return status;  
  
end; -- fetch_offensive_scores  
--------------------------------------------------------------------------------------------------------  
function fetch_starter_scores( pGameId tblGames.oid%TYPE, pTeamId tblTeams.oid%TYPE, pStats out sys_refcursor )  
return number  
as  
  status number := 0;  
begin  
  open pStats for  
SELECT    
  p.oid as PlayerId,   
  p.FirstName || ' ' || p.LastName as Player,
  get_player_position(p.oid,g.weekid) as Position,
  get_player_team(p.oid,g.weekid) as NFLTeam, 
  nvl(pe.playerscore,0) + nvl(pe.blockingpoints,0) AS Contribution,
  case 
    when pe.playerscore is null then 0
    else 1 end As Played,
  case
    when sysdate > ( ng.kickofftime + 4/24 ) then 'style="font-weight: bold;"'
    else '' end as GameDone,
  case 
    when pe.playerscore is null and sysdate > ( ng.kickofftime + 4/24 ) then '/graphics/warning.png'
    else '' end as icon
FROM  tblWeeks w
  INNER JOIN tblGames g
    INNER JOIN tblLineups li
      INNER JOIN tblPlayers p
        INNER JOIN tblRealTeams t
        ON p.RealTeamId = t.oid
        INNER JOIN tblPositions pg
        ON pg.oid = p.Positionid
      ON p.oid = li.PlayerID
    ON g.oid = li.GameId
      ON g.WeekId = w.oid 
    left outer JOIN tblPerformances pe   
    ON pe.PlayerId = li.PlayerId and g.WeekId = pe.WeekId  
    left outer JOIN tblNFLGames ng
    on ( ng.hometeamid = p.realteamid or ng.visitingteamid = p.realteamid ) and ng.weekid=w.oid     
WHERE g.oid = pGameId and li.teamId = pTeamId and li.status = 'S' --and ng.weekid = w.oid
order by pg.SortOrder;        
  
  return status;  
  
end; -- fetch_starter_scores  
--------------------------------------------------------------------------------------------------------  
function fetch_backup_scores( pGameId tblGames.oid%TYPE, pTeamId tblTeams.oid%TYPE, pStats out sys_refcursor )  
return number  
as  
  status number := 0;  
begin  
  open pStats for  
SELECT    
  p.oid as PlayerId,   
  p.FirstName || ' ' || p.LastName as Player,
  get_player_position(p.oid,g.weekid) as Position,
  get_player_team(p.oid,g.weekid) as NFLTeam, 
  case
    when pg.sideofball = 'O' then round((nvl(pe.playerscore,0) + nvl(pe.blockingpoints,0)) / 4, 0 )
    when pg.sideofball = 'D' then round((nvl(pe.playerscore,0) + nvl(pe.blockingpoints,0)) / 2, 0 )
    else -100 end as Contribution,
  case 
    when pe.playerscore is null then 0
    else 1 end As Played,
  case
    when sysdate > ( ng.kickofftime + 4/24 ) then 'style="font-weight: bold;"'
    else '' end as GameDone,
  case 
    when pe.playerscore is null and sysdate > ( ng.kickofftime + 4/24 ) then '/graphics/warning.png'
    else '' end as icon
FROM  tblWeeks w  
  INNER JOIN tblGames g   
    INNER JOIN tblLineups li   
      INNER JOIN tblPlayers p   
		    inner join tblpositions pg on pg.oid=p.positionid
      ON p.oid = li.PlayerID   
    ON g.oid = li.GameId   
    left outer JOIN tblPerformances pe   
    ON pe.PlayerId = li.PlayerId and g.WeekId = pe.WeekId  
  ON g.WeekId = w.oid       
    left outer JOIN tblNFLGames ng
    on ( ng.hometeamid = p.realteamid or ng.visitingteamid = p.realteamid ) and ng.weekid=w.oid     
WHERE li.status = 'B' and g.oid = pGameId and li.teamId = pTeamId --and ng.weekid = w.oid
order by pg.SortOrder;        
  
  return status;  
  
end; 
--------------------------------------------------------------------------------------------------------  
function fetch_inactives( pGameId tblGames.oid%TYPE, pTeamId tblTeams.oid%TYPE, pStats out sys_refcursor )  
return number  
as  
  status number := 0;  
begin  
    
  open pStats for  
SELECT    
  p.oid as PlayerId,   
  p.FirstName || ' ' || p.LastName as Player,
  get_player_position(p.oid,g.weekid) as Position,
  get_player_team(p.oid,g.weekid) as NFLTeam,
  case 
    when ( rt.byeweek = w.weeknumber ) then 'BYE'
    when ( p.weekoffpup is not null ) then 'PUP'
    when ( p.isoninjuredreserve = 1 ) then 'IR'
    else '' end as Status
FROM  tblWeeks w  
  INNER JOIN tblGames g   
    INNER JOIN tblLineups li   
      INNER JOIN tblPlayers p   
		    inner join tblpositions pg on pg.oid=p.positionid
		    inner join tblrealteams rt on rt.oid=p.realteamid
      ON p.oid = li.PlayerID   
    ON g.oid = li.GameId   
    left outer JOIN tblPerformances pe   
    ON pe.PlayerId = li.PlayerId and g.WeekId = pe.WeekId  
  ON g.WeekId = w.oid  
WHERE li.status = 'I' and g.oid = pGameId and li.teamId = pTeamId
order by pg.SortOrder;        
  
  return status;  
  
end; 
--------------------------------------------------------------------------------------------------------    
function fetch_defensive_scores( pGameId tblGames.oid%TYPE, pTeamId tblTeams.oid%TYPE, pStats out sys_refcursor )  
return number  
as  
  status number := 0;  
begin  
  dbms_output.put_line( 'fetch_defensive_scores: Begin' );  
  
  open pStats for  
--    select *  
--    from vwDefensiveContributions  
--    where GameId = pGameId and TeamId = pTeamId;  
SELECT    
  p.oid as PlayerId,   
  case when (stats.get_player_info(p.oid,g.weekid) is not null) then get_player_info(p.oid,g.weekid) else p.FirstName || ' ' || p.LastName || ' ' || LTRIM(RTRIM(pg.Position)) || ' ' || LTRIM(RTRIM(t.TeamAbbreviation)) end as Player,  
  pg.Position,  
  li.TeamID,  
  g.HomeTeamId,  
  g.oid as GameId,   
  li.status,  
  --g.oid as Contribution  
  pe.playerscore,  
  pe.rushyards,  
  pe.rushtds,  
  pe.WeekId,  
  CASE li.status   
    WHEN 'S' THEN nvl(pe.playerscore,0) + nvl(pe.blockingpoints,0)  
    WHEN 'B' THEN round((nvl(pe.playerscore,0) + nvl(pe.blockingpoints,0)) / 2, 0 )  
    WHEN 'I' THEN 0  
    END AS Contribution  
FROM  tblWeeks w  
  INNER JOIN tblGames g   
    INNER JOIN tblLineups li   
      INNER JOIN tblPlayers p   
        INNER JOIN tblRealTeams t   
        ON p.RealTeamId = t.oid  
        INNER JOIN tblPositions pg   
        ON pg.oid = p.Positionid   
      ON p.oid = li.PlayerID   
    ON g.oid = li.GameId   
    left outer JOIN tblPerformances pe   
    ON pe.PlayerId = li.PlayerId and g.WeekId = pe.WeekId  
  ON g.WeekId = w.oid  
WHERE pg.SideOfBall = 'D' and g.oid = pGameId and li.teamId = pTeamId  
order by pg.SortOrder;    
  
  dbms_output.put_line( 'fetch_defensive_scores: End with status ' || TO_CHAR( status ) );  
  return status;  
  
end; -- fetch_defensive_scores  
  
--------------------------------------------------------------------------------------------------------  
  function find_or_create_performance( pPlayerId tblPlayers.oid%TYPE, pWeekId tblWeeks.oid%TYPE )   
    return number  
  as  
    lPerfId tblPerformances.oid%TYPE := null;
    lRawStatId tblRawStats.oid%TYPE := null;
    
  begin  
    
    begin
      select oid into lRawStatId
      from tblRawStats
      where playerid=pPlayerId and weekid = pWeekId;
    exception
      when NO_DATA_FOUND then
        for lPlayer in (select p.positionid,
                               case when p.realteamid = n.hometeamid then n.hometeamid else n.visitingteamid end as realteamid,
                               case when p.realteamid <> n.hometeamid then n.hometeamid else n.visitingteamid end as opponentid
                        from tblplayers p
                        inner join tblnflgames n on n.weekid = pWeekId and (p.realteamid = hometeamid or p.realteamid = visitingteamid)   
                        where p.oid = pPlayerId) loop
       
          insert into tblRawStats  
              ( playerid, weekid, realteamid, opponentid, positionid)  
          values  
              ( pPlayerId, pWeekId, lPlayer.realteamid, lPlayer.opponentid, lPlayer.positionid )  
          returning oid into lRawStatId;
       end loop;  
    end;
    
    begin  
      select oid into lPerfId  
      from tblPerformances  
      where playerid = pPlayerId and weekid = pWeekId;  
    exception  
      when NO_DATA_FOUND then  
        -- cound't find it, create it  
        insert into tblPerformances  
        ( playerid, weekid, playerscore, rawstatid)  
        values  
        ( pPlayerId, pWeekId, 0, lRawStatId )  
        returning oid into lPerfId;  
    end;  
          
    return lPerfId;  
  end;  
    
  
--------------------------------------------------------------------------------------------------------  
function fetch_best_players_bypos(pPosition tblPositions.Position%TYPE, pPlayers out sys_refcursor)  
return number  
as  
  status number := 0;  
begin  
  dbms_output.put_line( 'fetch_best_players_bypos: Begin' );  
  
  open pPlayers for  
    select * from (  
        select   
          P.FirstName || ' ' || P.LastName || ' ' || LTRIM(RTRIM(Po.Position)) || ' ' || LTRIM(RTRIM(RT.TeamAbbreviation)) as Player,  
          P.LastName,   
          P.FirstName,   
          T.TeamAbbrev,   
          Po.Position,   
          P.WeekOffPUP,   
          P.IsOnInjuredReserve,   
          RT.TeamAbbreviation,  
          RT.ByeWeek,  
          PA.AveragePoints,  
          PA.Games,  
          P.oid as PlayerId,  
          pa.StdDev,
         case
            when playerscore is null and blockingpoints is null then null
            else nvl(playerscore,0) + nvl(blockingpoints,0) end as LastScore
        from tblPlayers P   
          join tblpositions po  
          on po.oid = p.positionid  
          left outer join tblRealTeams RT   
          on P.RealTeamId = RT.oid   
          left outer join tblTeams T   
          on P.TeamId = T.oid  
          inner join tblPlayerAverages PA   
          on PA.PlayerId = P.oid and PA.Season=schedule.get_stat_season()  
          left outer join tblperformances pe
          on pe.playerid=p.oid and pe.weekid=schedule.get_last_weekid()
        where Po.Position in (select x.position   
                              from tblpositiontypes x  
                              where x.positionclass = pPosition)   
         and pa.games >= 1  
        order by PA.AveragePoints desc)  
    where rownum <= 50;  
  
  dbms_output.put_line( 'fetch_best_players_bypos: End with status ' || TO_CHAR( status ) );  
  return status;  
  
end; -- fetch_best_players_bypos  
  
-----------------------------------------------------------------------------------------------------------------  
function fetch_best_fas_bypos(pPosition tblPositions.Position%TYPE, pPlayers out sys_refcursor)  
  
return number  
as  
  status number := 0;  
begin  
  dbms_output.put_line( 'fetch_best_fas_bypos: Begin' );  
  
  open pPlayers for  
    select * from (  
        select   
          P.FirstName || ' ' || P.LastName || ' ' || LTRIM(RTRIM(Po.Position)) || ' ' || LTRIM(RTRIM(RT.TeamAbbreviation)) as Player,  
          P.LastName,   
          P.FirstName,   
          RT.TeamAbbreviation,   
          RT.ByeWeek,  
          Po.Position,   
          P.WeekOffPUP,   
          P.IsOnInjuredReserve,   
          T.TeamAbbrev,   
          PA.AveragePoints,  
          PA.Games,  
          P.oid as PlayerId,  
          pa.StdDev,
          case
            when playerscore is null and blockingpoints is null then null
            else nvl(playerscore,0) + nvl(blockingpoints,0) end as LastScore
        from tblPlayers P   
          join tblpositions po  
          on po.oid = p.positionid  
          left outer join tblRealTeams RT   
          on P.RealTeamId = RT.oid   
          left outer join tblTeams T   
          on P.TeamId = T.oid  
          inner join tblPlayerAverages PA   
          on PA.PlayerId = P.oid and PA.Season=schedule.get_stat_season()  
          left outer join tblperformances pe
          on pe.playerid=p.oid and pe.weekid=schedule.get_last_weekid()
        where Po.Position in (select x.position   
                              from tblpositiontypes x  
                              where x.positionclass = pPosition)  
          and P.TeamId is null  
        order by PA.AveragePoints desc)  
    where rownum <= 50;  
  
  dbms_output.put_line( 'fetch_best_fas_bypos: End with status ' || TO_CHAR( status ) );  
  return status;  
  
end; -- fetch_best_fas_bypos  
  
-----------------------------------------------------------------------------------------------------------------  
function fetch_past_averages( pPlayerId tblPlayers.oid%TYPE, pAverages out sys_refcursor )  
  return number  
as  
begin  
  open pAverages for  
    select 
        season, 
        games, 
        round(averagepoints,2) as averagepoints,
        stddev
    from tblPlayerAverages  
    where season <= schedule.get_current_season()  
      and playerid = pPlayerId  
    order by season desc;  
  return 0;  
end;  
-----------------------------------------------------------------------------------------------------------------  
function fetch_player_graph( pPlayerId tblPlayers.oid%TYPE, pAverages out sys_refcursor )  
  return number  
as  
begin  
  open pAverages for  
  select  
        pl.oid as PlayerId,   
        pl.FirstName || ' ' || pl.LastName || ' ' || LTRIM(RTRIM(po.Position)) || ' ' || LTRIM(RTRIM(r.TeamAbbreviation)) as Player,  
        t.TeamAbbrev,   
        w.oid as WeekId,   
        w.Week,  
        w.Week || ' ' || w.Season as WeekLabel, 
        'Date.UTC( '|| w.Season || ', 1, ' || ltrim(to_char( w.WeekNumber, '09' )) || ')' as AltWeekLabel,
        pe.PlayerScore,  
        pe.BlockingPoints,  
        case when pl.PositionId in (2, 3, 4, 28, 22, 27, 25, 40) then 1 else 0 end as ShowBlocking,  
        ((case when pe.PlayerScore is not null then pe.PlayerScore else 0 end) +  
        (case when pe.BlockingPoints is not null then pe.BlockingPoints else 0 end)) as TotalPoints,  
        player_avg_pre_week(pl.oid, w.Season, w.WeekNumber) as CurrentAverage  
      from tblPerformances pe  
        join tblPlayers pl  
          join tblpositions po  
          on po.oid = pl.positionid  
          left outer join tblteams t  
          on t.oid=pl.teamid  
          left outer join tblrealteams r  
          on r.oid = pl.realteamid  
        on pe.playerid=pl.oid  
        join tblweeks w  
        on pe.weekid=w.oid  
      where pl.oid = pPlayerId  
      order by pl.oid, w.Season, w.oid;  
  return 0;  
end;  
-----------------------------------------------------------------------------------------------------------------  
function fetch_player_graph_3_years( pPlayerId tblPlayers.oid%TYPE, pStartYear tblWeeks.Season%TYPE, pAverages out sys_refcursor )  
  return number  
as  
begin  
  open pAverages for  
  select  
        w.Week || ' ' || w.Season as WeekLabel, 
        pe.PlayerScore, 
        pe.BlockingPoints,
        (
          (case when pe.PlayerScore is not null then pe.PlayerScore else 0 end) +  
          (case when pe.BlockingPoints is not null then pe.BlockingPoints else 0 end)
        ) as TotalPoints,
        ma.MovingAverage
      from tblweeks w  
        left outer join tblPerformances pe
         on pe.weekid=w.oid and pe.playerid = pPlayerId
         join ( 
              select  
              w.oid as Weekid,
              to_char( AVG(SUM(nvl(PlayerScore, 0) + nvl(BlockingPoints, 0))) OVER
                (ORDER BY w.oid ROWS BETWEEN 4 PRECEDING AND CURRENT ROW)  
                ,       '99.9' ) as MovingAverage
              from tblweeks w  
                left outer join tblPerformances pe
                on pe.weekid=w.oid and pe.playerid = pPlayerId
              where w.Season >= ( pStartYear - 2 )
              group by w.oid 
            ) ma
            on ma.weekid = w.oid
      where w.Season >= ( pStartYear - 2 )
      order by w.Season, w.oid; 
  return 0;  
end;  
-----------------------------------------------------------------------------------------------------------------      
procedure fetch_player_lastyeargraph( pPlayerId tblPlayers.oid%TYPE, pAverages out sys_refcursor )  
as  
begin  
  open pAverages for  
    select * from  
        (select *   
         from vwPlayerDetails   
         where playerid=pPlayerId   
         order by weekid desc)  
    where rownum < 17  
    order by weekid;  
  
end;  
-----------------------------------------------------------------------------------------------------------------      
  
function fetch_team_graph( pTeamId tblTeams.oid%TYPE, pAverages out sys_refcursor )  
  return number  
as  
begin  
  open pAverages for  
SELECT t.TeamAbbrev,  
       t.TeamName,  
       t.oid as TeamId,   
       g.Season,  
       w.Week || ' ' || g.Season as WeekLabel,  
       tp.OffensivePoints,  
       tp.DefensivePoints,  
       tp.PointsScored,  
       tp.PointsAllowed,  
       (tp.OffensivePoints + tp.DefensivePoints) as TotalPoints,  
       round( team_avg_offense(t.oid, g.Season, g.WeekId),1) as AverageOffense,  
       round( team_avg_defense(t.oid, g.Season, g.WeekId),1) as AverageDefense,  
       round( team_avg_total(t.oid, g.Season, g.WeekId),1) as AverageTotal,  
       schedule.get_opponent( gameid, teamid ) as opponent  
       /* neat, but not working88*/  
       ,  
       trunc( avg( tp.OffensivePoints + tp.DefensivePoints)  
          OVER ( ORDER BY g.Season, WeekId   
                 ROWS BETWEEN 3 PRECEDING AND 0 FOLLOWING ), 1 ) as four_game_avg,  
       trunc( AVG( tp.OffensivePoints + tp.DefensivePoints )  
          OVER ( ORDER BY g.Season, WeekId   
                 ROWS BETWEEN 11 PRECEDING AND 0 FOLLOWING ), 1 ) as twelve_game_avg   
FROM  tblTeamPerformances tp  
      INNER JOIN tblTeams t   
      ON tp.TeamId = t.oid  
      INNER JOIN tblGames g  
      ON tp.GameId = g.oid  
      INNER JOIN tblWeeks w   
      ON g.WeekId = w.oid  
where t.oid = pTeamId  
order by g.Season, WeekId;  
  return 0;  
end;  
-----------------------------------------------------------------------------------------------------------------  
function fetch_pr_graph( pAverages out sys_refcursor )  
  return number  
as  
begin  
  open pAverages for  
    select *  
    from vwGraphPR;  
  return 0;  
end;  
-----------------------------------------------------------------------------------------------------------------  
function fetch_pr_graph_byteam( pTeamId tblTeams.oid%TYPE, pAverages out sys_refcursor )  
  return number  
as  
begin  
  open pAverages for  
    select *  
    from vwGraphPR  
    where TeamId = pTeamId;  
  return 0;  
end;  
-----------------------------------------------------------------------------------------------------------------  
procedure fetch_stattypes( pStatTypes out sys_refcursor )  
as  
begin  
  open pStatTypes for  
    select *  
    from tblStatTypes;  
end;  
-------------------------------------------------------------------------------------------------------  
function get_top_players_byteam_week( pTeamId tblPlayers.TeamId%TYPE, pWeekId tblGames.WeekId%TYPE )  
return varchar2  
as  
  
  cursor lPlayers is  
      select *  
      from (select p.FirstName || ' ' || p.LastName || ' ' || LTRIM(RTRIM(po.Position)) || ' ' || LTRIM(RTRIM(t.TeamAbbreviation)) AS Player,  
           round(case when l.status = 'S' then (pr.playerscore + case when pr.blockingpoints is not null then pr.blockingpoints else 0 end)  
                when l.Status = 'B' and po.sideofball = 'O' then (pr.playerscore + case when pr.blockingpoints is not null then pr.blockingpoints else 0 end) / 4  
                when l.Status = 'B' and po.sideofball = 'D' then (pr.playerscore + case when pr.blockingpoints is not null then pr.blockingpoints else 0 end) / 2  
                else 0 end) as Score  
           from tblperformances pr  
           inner join tblplayers p on p.oid=pr.playerid  
           left outer join tblRealTeams t on p.RealTeamId = t.oid  
           inner join tblpositions po on po.oid = p.positionid  
           inner join tblgames g on g.weekid=pr.weekid  
           inner join tbllineups l on l.playerid=p.oid and l.gameid=g.oid  
           where p.teamid=pTeamId and pr.weekid=pWeekId  
           order by Score desc)  
      where rownum < 4 and Score is not null;    
        
  lOut varchar2(512) := '';  
begin  
  for players in lPlayers loop  
      lOut := lOut || players.Player || ' (' || players.Score || ')  ';  
  end loop;  
    
  return lOut;      
end;  
-------------------------------------------------------------------------------------------------------  
procedure fetch_boxscores( pWeekId tblGames.WeekId%TYPE, pGames out sys_refcursor)  
as  
begin  
  open pGames for      

  select * from mvw_boxscores  
  order by WeekId,GameId;  
end;  
-------------------------------------------------------------------------------------------------------  
  procedure fetch_individual_records(pType in tblIndividualRecords.IsPlayoff%TYPE, pRecords out sys_refcursor)  
  as  
  begin  
    open pRecords for  
      select p.FirstName || ' ' || p.LastName || ' ' || LTRIM(RTRIM(po.Position)) || ' ' ||  
             case when i.realteamid is not null then LTRIM(RTRIM(rt.TeamAbbreviation)) else '' end ||  
             case when i.teamid is not null then ' (' || t.TeamAbbrev || ')' else '' end AS Player,  
             i.positionid,  
             i.score,  
             i.recordtypeid,  
             po.position,  
             i.season,  
             case when w.week is not null then 'Week ' || w.week || ' ' || i.season else null end as WhenOccured,  
             i.playerid,  
             r.description as RecordType,  
             i.isplayoff  
      from tblindividualrecords i  
      inner join tblplayers p on i.playerid = p.oid  
      left outer join tblteams t on i.teamid=t.oid  
      left outer join tblrealteams rt on i.realteamid=rt.oid  
      inner join tblpositions po on i.positionid=po.oid  
      inner join tblrecordtypes r on i.recordtypeid=r.oid  
      left outer join tblperformances perf inner join tblweeks w on perf.weekid=w.oid  
      on i.performanceid=perf.oid  
      where i.IsPlayoff=pType  
      order by i.isplayoff,i.recordtypeid,po.sortorder,i.season,w.weeknumber;  
  end;  
  
-------------------------------------------------------------------------------------------------------  
  procedure fetch_team_records(pType in varchar2, pRecords out sys_refcursor)  
  as  
    lType tblTeamRecords.IsPlayoff%TYPE := 0;  
  begin  
    
    if(pType = 'Playoffs') then  
        lType := 1;  
    elsif(pType = 'ProBowl') then  
        lType := 2;  
    end if;  
         
    open pRecords for  
      select tr.oid,  
         rt.description as RecDesc,  
         tr.recordid,  
         tr.season,  
         case when tr.weekid is not null then 'Week ' || w.weeknumber || ' ' || tr.season else '' end as Week,  
         tr.score,  
         tr.isplayoff,  
         t1.TeamAbbrev as TeamA,  
         t1.TeamName as TeamAName,  
         tp1.OffensivePoints as TeamAOffPts,  
         tp1.DefensivePoints as TeamADefPts,  
         tp1.PointsScored as TeamAPts,  
         tp1.gameid,  
         t2.TeamAbbrev as TeamB,  
         t2.TeamName as TeamBName,  
         tp2.OffensivePoints as TeamBOffPts,  
         tp2.DefensivePoints as TeamBDefPts,  
         tp2.PointsScored as TeamBPts,  
         d1.DivisionName,  
         c1.ConferenceName,  
         d1.oid as DivisionId,  
         c1.oid as ConferenceId  
     from tblteamrecords tr  
       inner join tblrecordtypes rt on tr.recordid=rt.oid  
       left outer join tblweeks w on tr.weekid=w.oid  
       inner join tblteams t1  
           left outer join tbldivisions d1  
               inner join tblconferences c1 on d1.conferenceid=c1.oid  
           on t1.divisionid=d1.oid   
       on tr.teamid=t1.oid         
       left outer join tblteamperformances tp1  
           inner join tblgames g on tp1.gameid=g.oid  
           left outer join tblteamperformances tp2  
               inner join tblteams t2 on tp2.teamid=t2.oid  
           on tp2.gameid=g.oid and tp1.teamid <> tp2.teamid  
       on tr.teamperformanceid=tp1.oid  
     where tr.isplayoff = lType  
     order by tr.recordid,tr.season desc;  
  end;  
-------------------------------------------------------------------------------------------------------  
  procedure fetch_record_streaks(pRecords out sys_refcursor)  
  as  
  begin  
      open pRecords for   
          select rs.recordtypeid,  
                 rt.description as RecDesc,  
                 t.teamname,  
                 'Week ' || w1.week || ' ' || w1.Season as StartWeek,  
                 'Week ' || w2.week || ' ' || w2.Season as EndWeek,  
                 rs.duration,  
                 rs.season  
          from tblrecordstreaks rs  
               inner join tblteams t on rs.teamid=t.oid  
               inner join tblrecordtypes rt on rs.recordtypeid=rt.oid  
               left outer join tblweeks w1 on rs.startweekid=w1.oid  
               left outer join tblweeks w2 on rs.endweekid=w2.oid  
          order by recordtypeid,season,rs.oid;  
  end;    
-------------------------------------------------------------------------------------------------------   
  procedure fetch_challenged_players(pRecords out sys_refcursor)  
  as  
  begin  
      open pRecords for       
      select  p.FirstName || ' ' || p.LastName || ' '  || LTRIM(RTRIM(t.TeamAbbreviation)) AS Player,  
              op.Position as OldPosition,  
              np.Position as NewPosition,  
              c.Season,  
              owner.ownername  
      from tblchallengedplayers c  
      inner join tblplayers p  
        left outer join tblrealteams t on p.realteamid = t.oid  
      on p.oid=c.playerid  
      inner join tblpositions op on c.oldpositionid=op.oid  
      inner join tblpositions np on c.newpositionid=np.oid  
      inner join tblowners owner on c.challengerid=owner.oid  
      where season = schedule.get_draft_season()  
      order by np.sortorder,c.playerid;  
  end;    
-------------------------------------------------------------------------------------------------------  
 function fetch_player_performances( pPerformances out sys_refcursor )  
 return number  
  is  
  
    lSeason tblWeeks.season%TYPE;  
  
  begin  
    
--    lSeason := schedule.get_current_season();  
    lSeason := schedule.get_stat_season();  
    
    open pPerformances for   
      select   
        p.playerid,   
        p.lastname,  
        p.firstname,  
        p.position,  
        p.teamabbreviation,  
        p.teamabbrev,  
        w1.playerscore as "Week 1",  
        w2.playerscore as "Week 2",  
        w3.playerscore as "Week 3",  
        w4.playerscore as "Week 4",  
        w5.playerscore as "Week 5",  
        w6.playerscore as "Week 6",  
        w7.playerscore as "Week 7",  
        w8.playerscore as "Week 8",  
        w9.playerscore as "Week 9",  
        w10.playerscore as "Week 10",  
        w11.playerscore as "Week 11",  
        w12.playerscore as "Week 12",  
        w13.playerscore as "Week 13",  
        w14.playerscore as "Week 14",  
        w15.playerscore as "Week 15",  
        w16.playerscore as "Week 16",  
        w17.playerscore as "Week 17"  
      from vwPlayers p  
        left outer join vwPlayerScores w1  
        on w1.playerid = p.playerid and w1.season = lSeason and w1.weeknumber = 1  
        left outer join vwPlayerScores w2  
        on w2.playerid = p.playerid and w2.season = lSeason and w2.weeknumber = 2  
        left outer join vwPlayerScores w3  
        on w3.playerid = p.playerid and w3.season = lSeason and w3.weeknumber = 3  
        left outer join vwPlayerScores w4  
        on w4.playerid = p.playerid and w4.season = lSeason and w4.weeknumber = 4  
        left outer join vwPlayerScores w5  
        on w5.playerid = p.playerid and w5.season = lSeason and w5.weeknumber = 5  
        left outer join vwPlayerScores w6  
        on w6.playerid = p.playerid and w6.season = lSeason and w6.weeknumber = 6  
        left outer join vwPlayerScores w7  
        on w7.playerid = p.playerid and w7.season = lSeason and w7.weeknumber = 7  
        left outer join vwPlayerScores w8  
        on w8.playerid = p.playerid and w8.season = lSeason and w8.weeknumber = 8  
        left outer join vwPlayerScores w9  
        on w9.playerid = p.playerid and w9.season = lSeason and w9.weeknumber = 9  
        left outer join vwPlayerScores w10  
        on w10.playerid = p.playerid and w10.season = lSeason and w10.weeknumber = 10  
        left outer join vwPlayerScores w11  
        on w11.playerid = p.playerid and w11.season = lSeason and w11.weeknumber = 11  
        left outer join vwPlayerScores w12  
        on w12.playerid = p.playerid and w12.season = lSeason and w12.weeknumber = 12  
        left outer join vwPlayerScores w13  
        on w13.playerid = p.playerid and w13.season = lSeason and w13.weeknumber = 13  
        left outer join vwPlayerScores w14  
        on w14.playerid = p.playerid and w14.season = lSeason and w14.weeknumber = 14  
        left outer join vwPlayerScores w15  
        on w15.playerid = p.playerid and w15.season = lSeason and w15.weeknumber = 15  
        left outer join vwPlayerScores w16  
        on w16.playerid = p.playerid and w16.season = lSeason and w16.weeknumber = 16  
        left outer join vwPlayerScores w17  
        on w17.playerid = p.playerid and w17.season = lSeason and w17.weeknumber = 17  
    where   
      w1.playerscore is not null or   
      w2.playerscore is not null or   
      w3.playerscore is not null or   
      w4.playerscore is not null or   
      w5.playerscore is not null or   
      w6.playerscore is not null or   
      w7.playerscore is not null or   
      w8.playerscore is not null or   
      w9.playerscore is not null or   
      w10.playerscore is not null or   
      w11.playerscore is not null or   
      w12.playerscore is not null or   
      w13.playerscore is not null or   
      w14.playerscore is not null or   
      w15.playerscore is not null or   
      w16.playerscore is not null or   
      w17.playerscore is not null;  
        
    return 0;  
  end;  
-------------------------------------------------------------------------------------------------------  
  function fetch_pos_rankings_all( pSeason tblWeeks.season%TYPE, pRankings out sys_refcursor )   
    return number  
  is  
  begin  
    
    open pRankings for  
      SELECT  
        t.teamabbrev,  
        pgg.positiongroup,  
        pgg.sortorder,  
        sum( nvl(pe.playerscore,0) + nvl(pe.blockingpoints,0) ) AS Contribution,  
        round( avg( nvl(pe.playerscore,0) + nvl(pe.blockingpoints,0) ), 1 ) as AVERAGE,  
        max( nvl(pe.playerscore,0) + nvl(pe.blockingpoints,0) ) as Max,  
        min( nvl(pe.playerscore,0) + nvl(pe.blockingpoints,0) ) as Min  
      FROM  tblWeeks w  
        INNER JOIN tblGames g  
          INNER JOIN tblLineups li  
            inner join tblteams t  
            on t.oid = li.teamid  
            INNER JOIN tblPlayers p  
              INNER JOIN tblPositions pg  
                inner join tblpositiongroups pgg  
                on pgg.oid = pg.positiongroup  
              ON pg.oid = p.Positionid  
            ON p.oid = li.PlayerID  
          ON g.oid = li.GameId  
          left outer JOIN tblPerformances pe  
          ON pe.PlayerId = li.PlayerId and g.WeekId = pe.WeekId  
        ON g.WeekId = w.oid  
      WHERE w.season = pSeason and isregularseason = 1  
      group by t.teamabbrev, pgg.positiongroup, pgg.sortorder  
      order by pgg.sortorder, contribution desc;  
      
    return 0;  
  end;  
-------------------------------------------------------------------------------------------------------  
  function fetch_pos_rankings_starters( pSeason tblWeeks.season%TYPE, pRankings out sys_refcursor )  
    return number  
  is   
  begin  
    
    open pRankings for  
      SELECT  
        t.teamabbrev,  
        pgg.positiongroup,  
        pgg.sortorder,  
        sum( nvl(pe.playerscore,0) + nvl(pe.blockingpoints,0) ) AS Contribution,  
        round( avg( nvl(pe.playerscore,0) + nvl(pe.blockingpoints,0) ), 1 ) as AVERAGE,  
        max( nvl(pe.playerscore,0) + nvl(pe.blockingpoints,0) ) as Max,  
        min( nvl(pe.playerscore,0) + nvl(pe.blockingpoints,0) ) as Min  
      FROM  tblWeeks w  
        INNER JOIN tblGames g  
          INNER JOIN tblLineups li  
            inner join tblteams t  
            on t.oid = li.teamid  
            INNER JOIN tblPlayers p  
              INNER JOIN tblPositions pg  
                inner join tblpositiongroups pgg  
                on pgg.oid = pg.positiongroup  
              ON pg.oid = p.Positionid  
            ON p.oid = li.PlayerID  
          ON g.oid = li.GameId  
          left outer JOIN tblPerformances pe  
          ON pe.PlayerId = li.PlayerId and g.WeekId = pe.WeekId  
        ON g.WeekId = w.oid  
      WHERE w.season = pSeason and isregularseason = 1 and li.Status = 'S'  
      group by t.teamabbrev, pgg.positiongroup, pgg.sortorder  
      order by pgg.sortorder, contribution desc;  
      
    return 0;  
  end;  
-------------------------------------------------------------------------------------------------------   
  function fetch_brag_board( pTeamId in tblTeamRecords.TeamId%TYPE )   
    return varchar2  
  is     
    lDesc varchar2(2000) := '';  
  begin              
    
    -- laziness! Stinkin' magic numbers... author (me) should be ashamed  
    for championships in (select season || ' ' || description as Rec  
                          from tblteamrecords r  
                          inner join tblrecordtypes t on r.recordid=t.oid  
                          where recordid in (39,40,41,42,43) and TeamId=pTeamId  
                          order by recordid,season desc)  
    loop  
      lDesc := lDesc || championships.Rec || '<br>';  
    end loop;   
      
    if (lDesc is null) then  
      lDesc := 'Futility Bowl Champions';  
    end if;  
      
    return lDesc;  
  end;  

  procedure add_playoff_achievements( pSeason in tblWeeks.season%TYPE )
  as
  begin
    -- wildcard
    delete from tblteamrecords where season=pSeason and recordid=43;
    insert into tblteamrecords( season, teamid, recordid, score, isplayoff )
        select pSeason, g.hometeamid, 43, 1, 1
        from tblgames g
            join tblweeks w
            on w.oid = g.weekid
        where w.season=pSeason and w.week='WC';
    insert into tblteamrecords( season, teamid, recordid, score, isplayoff )
        select pSeason, g.visitorteamid, 43, 1, 1
        from tblgames g
            join tblweeks w
            on w.oid = g.weekid
        where w.season=pSeason and w.week='WC';    

    -- division
    delete from tblteamrecords where season=pSeason and recordid=42;
    insert into tblteamrecords( season, teamid, recordid, score, isplayoff )
        select pSeason, g.winningteamid, 42, 1, 1
        from tblgames g
            join tblweeks w
            on w.oid = g.weekid
        where w.season=pSeason and w.week='DC';
        
    -- conference
    delete from tblteamrecords where season=pSeason and recordid=41;
    insert into tblteamrecords( season, teamid, recordid, score, isplayoff )
        select pSeason, g.winningteamid, 41, 1, 1
        from tblgames g
            join tblweeks w
            on w.oid = g.weekid
        where w.season=pSeason and w.week='CC';    

    -- superbowl
    delete from tblteamrecords where season=pSeason and recordid=39;
    insert into tblteamrecords( season, teamid, recordid, score, isplayoff )
        select pSeason, g.winningteamid, 39, 1, 1
        from tblgames g
            join tblweeks w
            on w.oid = g.weekid
        where w.season=pSeason and w.week='SB';
end;
  
-------------------------------------------------------------------------------------------------------   
  procedure fetch_extended_power( pTeamId in tblTeams.oid%TYPE, pData out sys_refcursor )  
  as  
  begin  
    open pData for  
      SELECT t.TeamAbbrev,  
       t.TeamName,  
       t.oid as TeamId,  
       g.Season,  
       w.Week || ' ' || g.Season as WeekLabel,  
       tp.OffensivePoints,  
       tp.DefensivePoints,  
       tp.PointsScored,  
       tp.PointsAllowed,  
       (tp.OffensivePoints + tp.DefensivePoints) as TotalPoints,  
       round( team_avg_offense(t.oid, g.Season, g.WeekId),1) as AverageOffense,  
       round( team_avg_defense(t.oid, g.Season, g.WeekId),1) as AverageDefense,  
       round( team_avg_total(t.oid, g.Season, g.WeekId),1) as AverageTotal,  
       schedule.get_opponent( gameid, teamid ) as opponent,  
       trunc( avg( tp.OffensivePoints + tp.DefensivePoints)  
          OVER ( ORDER BY g.Season, WeekId  
                 ROWS BETWEEN 3 PRECEDING AND 0 FOLLOWING ), 1 ) as four_game_avg,  
       trunc( AVG( tp.OffensivePoints + tp.DefensivePoints )  
          OVER ( ORDER BY g.Season, WeekId  
                 ROWS BETWEEN 11 PRECEDING AND 0 FOLLOWING ), 1 ) as twelve_game_avg  
      FROM  tblTeamPerformances tp  
            INNER JOIN tblTeams t  
            ON tp.TeamId = t.oid  
            INNER JOIN tblGames g  
            ON tp.GameId = g.oid  
            INNER JOIN tblWeeks w  
            ON g.WeekId = w.oid  
      where teamid = pTeamId  
      order by g.Season, WeekId;  
  
  end;  
    
-------------------------------------------------------------------------------------------------------   
    procedure fetch_nfl_opponentid( pPlayerId tblPlayers.oid%TYPE, pData out sys_refcursor )  
    as  
        lGameId tblNFLGames.oid%TYPE;  
        lTeamId tblRealTeams.oid%TYPE;  
        lCurrentWeekId tblWeeks.oid%TYPE;  
    begin  
      
        select oid into lCurrentWeekId  
        from tblWeeks  
        where startdate < sysdate and sysdate <= ( startdate + 7 );  
          
        select realteamid into lTeamId  
        from tblPlayers  
        where oid = pPlayerId;  
          
        select oid into lGameId  
        from tblNFLGames  
        where ( visitingteamid = lTeamId or hometeamid = lTeamId )   
            and weekid = lCurrentWeekId;  
              
        open pData for          
            select weekid, gameid, teamid, teamabbrev, isvisiting  
            from vwNormalizedNFLGames  
            where weekid = lCurrentWeekId and gameid = lGameId and teamid != lTeamId;  
                
    end;  
-------------------------------------------------------------------------------------------------------   
    procedure fetch_player_history_versus( pPlayerId tblPlayers.oid%TYPE, pNFLTeamId tblRealTeams.oid%TYPE,  
        pData out sys_refcursor )  
    as  
    begin  
      
        open pData for  
            select   
                firstname || ' ' || lastname as player,   
                position,   
                teamabbreviation,   
                playerscore,   
                blockingpoints,   
                week,   
                season,  
                nvl( playerscore, 0 ) + nvl( blockingpoints, 0 ) as points  
            from tblPerformances pe  
                join tblPlayers p  
                on p.oid = pe.playerid  
                join tblrawstats r  
                    join tblRealTeams t  
                    on t.oid = r.realteamid  
                    join tblWeeks w  
                    on w.oid = r.weekid  
                    join tblpositions po  
                    on po.oid = r.positionid  
                on r.oid = pe.rawstatid  
            where pe.playerid = pPlayerId and opponentid = pNFLTeamId  
            order by season desc, week desc;  
      
    end;  
  
-------------------------------------------------------------------------------------------------------   
    procedure fetch_position_history_versus( pPositionId tblPositions.oid%TYPE, pNFLTeamId tblRealTeams.oid%TYPE,  
        pData out sys_refcursor )  
    as  
    begin  
  
        open pData for  
            select * from (  
                        select  
                            firstname || ' ' || lastname as player,  
                            position,  
                            teamabbreviation,  
                            playerscore,  
                            blockingpoints,  
                            nvl( playerscore, 0 ) + nvl( blockingpoints, 0 ) as points,  
                            week,  
                            weeknumber,  
                            season,  
                            RANK()  
                        over (  
                            partition by season, week  
                            order by nvl( playerscore, 0 ) + nvl( blockingpoints, 0 ) desc  
                            ) TopN  
                        from tblPerformances pe  
                            join tblPlayers p  
                            on p.oid = pe.playerid  
                            join tblrawstats r  
                                join tblRealTeams t  
                                on t.oid = r.realteamid  
                                join tblWeeks w  
                                on w.oid = r.weekid  
                                join tblpositions po  
                                on po.oid = r.positionid  
                            on r.oid = pe.rawstatid  
                        where r.positionid = pPositionId and opponentid = pNFLTeamId and season >= schedule.get_current_season - 1  
            )  
            where TopN <= 2  
            order by season desc, weeknumber desc, topn asc;  
      
    end;  
  
-------------------------------------------------------------------------------------------------------   
  procedure fetch_team_blocking( pRealTeamId tblRealTeams.oid%TYPE, pSeason tblWeeks.season%TYPE, pData out sys_refcursor )  
    as  
    begin  
        open pData for   
            select  
                season,  
                week,  
                teamabbreviation,  
                totalrushyards,  
                passyards,  
                round( to_number( decode( totalcarries, 0, null, totalrushyards / totalcarries ) ) , 1 )as ypc,  
                round( to_number( decode( sacksallowed, 0, 100,  passattempts / sacksallowed )  ), 1 ) as ppps,  
                rushtds,  
                ltrunrating,  
                lgrunrating,  
                ocrunrating,  
                rgrunrating,  
                rtrunrating,  
                fbrunrating,  
                terunrating,  
                passrating  
            from tblblockingperformances b  
                join tblweeks w  
                on w.oid = b.weekid  
                join tblrealteams r  
                on r.oid = b.realteamid  
            where r.oid = pRealTeamId and w.season = pSeason  
            order by season, weekid;  
    end;  
-------------------------------------------------------------------------------------------------------   
  procedure fetch_weekly_blocking( pWeek tblWeeks.oid%TYPE, pSeason tblWeeks.season%TYPE, pData out sys_refcursor )  
    as  
    begin  
        open pData for   
            select  
                season,  
                week,  
                teamabbreviation,  
                totalrushyards,  
                passyards,  
                round( to_number( decode( totalcarries, 0, null, totalrushyards / totalcarries ) ) , 1 )as ypc,  
                round( to_number( decode( sacksallowed, 0, 100,  passattempts / sacksallowed )  ), 1 ) as ppps,  
                rushtds,  
                ltrunrating,  
                lgrunrating,  
                ocrunrating,  
                rgrunrating,  
                rtrunrating,  
                fbrunrating,  
                terunrating,  
                passrating  
            from tblblockingperformances b  
                join tblweeks w  
                on w.oid = b.weekid  
                join tblrealteams r  
                on r.oid = b.realteamid  
            where w.weeknumber = pWeek and season = pSeason  
            order by teamabbreviation;  
    end;  
-------------------------------------------------------------------------------------------------------   
  procedure find_or_create_rawstat( 
      pPlayerId tblRawStats.playerid%TYPE, 
      pRealTeamId tblRawStats.realteamid%TYPE,
      pOpponentId tblRawStats.opponentid%TYPE,
      pWeekId tblRawStats.weekid%TYPE,
      pPositionId tblRawStats.positionid%TYPE,
      pPositionText tblRawStats.positiontext%TYPE,
      pStatus tblRawStats.status%TYPE )
  as
      lRawStatId tblRawStats.oid%TYPE;
  begin
      
      select oid into lRawStatId
      from tblRawStats
      where weekid = pWeekId and playerid = pPlayerid;
      
      -- if that doesn't throw, then we have the record; update it
      update tblrawstats
      set positiontext = pPositionText, status = pStatus, realteamid = pRealTeamId, opponentid = pOpponentId, positionid = pPositionId
      where oid = lRawStatId;
      
  exception
      when no_data_found then
      begin
          -- raw stat does not exist yet; add it
          insert into tblrawstats
          ( playerid, realteamid, opponentid, weekid, positionid, positiontext, status )
          values ( pPlayerId, pRealTeamId, pOpponentId, pWeekId, pPositionId, pPositionText, pStatus );
      end;
  end;
  
-------------------------------------------------------------------------------------------------------   
  function fetch_raw_stats( pPlayerId tblRawStats.PlayerId%TYPE, pWeekId tblRawStats.WeekId%TYPE,
    pData out sys_refcursor ) return number
  as
    lReturnVal number := 0;
  begin
    
    open pData for
      select name, value, scoremodifier, s.oid
      from TBLRAWSTATS rs
        join tblrawstatentries re
        on re.RAWSTATID = rs.oid
        join TBLSTATTYPES s
        on s.oid = re.statid
      where playerid = pPlayerId and weekid=pWeekId
      order by s.oid;
      
    return lReturnVal;
  end;
-------------------------------------------------------------------------------------------------------   

  function get_stat_details( pWeekId tblRawStats.WeekId%TYPE, pPlayerId tblRawStats.PlayerId%TYPE )
    return nvarchar2
  as
    lRetVal nvarchar2(500);
  begin
  
    select LISTAGG( st.name || ': ' || rse.value, ', ' ) within group( order by st.oid ) into lRetVal
    from tblrawstats rs
      join tblrawstatentries rse
        join tblstattypes st
        on st.oid=rse.STATID
      on rse.rawstatid=rs.oid
    where rs.playerid=pPlayerId and rs.weekid=pWeekId;
    
    return lRetVal;
  end;

end;

/
--------------------------------------------------------
--  DDL for Package Body TABLE_BASICS
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE PACKAGE BODY "NETFL"."TABLE_BASICS" as
--------------------------------------------------------------------------------
-- Package: Table_Basics
--
-- Description: This package manages the generation of all the basic
--              functionality that surrounds a table upon it's creation
--
-- Notes: Call the make function from the command line, passing in the table
--        name and the schema to grant permissions to if needed.  Since moving
--        from the t56 to the 2100 systems, grantie has stopped being used.
--
-- Modified: 09/17/02 DPC Created.
--           11/08/02 DPC Nulling grant commands.
--           07/10/03 DPC Removed general exception handling.
--           11/14/03 DPC Upped all gensql sizes to 32000 (about max).
--                        Moved oid to front of update function output.
--------------------------------------------------------------------------------

--------------------------------------------------------------------------------
-- Function: fix_name
-- Description: Make sure that the table name is of the appropriate
--              size and case.
--------------------------------------------------------------------------------
procedure fix_name
(
  pTableName in out varchar2
)
as
begin
  dbms_output.put_line( 'fix_name: Begin with TableName of ' || pTableName );

  pTableName := UPPER(pTableName);

  if LENGTH(pTableName) > gMaxNameLength then
    dbms_output.put_line( 'fix_name: Error: The table name: ' || pTableName || ' is to long.  It should be less then ' || gMaxNameLength || ' characters.' );
    raise_application_error( errnums.data_too_long,
                             'The table name: ' || pTableName || ' is to long.  It should be less then ' || gMaxNameLength || ' characters.' );
  end if;

  dbms_output.put_line( 'fix_name: End with Table name of ' || pTableName );
end;  -- fix_name
  
--------------------------------------------------------------------------------
-- Function: make_del
-- Description: Creates the delete function for the table.
--------------------------------------------------------------------------------
procedure make_del
(
    pTableName in varchar2,
    pGrantie in varchar2
)
as
  gensql     varchar2(32000);
begin
  dbms_output.put_line( 'make_del: Begin' );

  gensql := 'create or replace function "SF_DEL_' || pTableName || '"' || CHR(10);
  gensql := gensql || '( pDeleteMe in ' || pTableName || '.oid%TYPE )' || CHR(10);
  gensql := gensql || 'return number' || CHR(10);
  gensql := gensql || 'as' || CHR(10);
  gensql := gensql || 'begin' || CHR(10) || CHR(10);
  gensql := gensql || '  delete from "' || pTableName || '"' || CHR(10);
  gensql := gensql || '  where OID=pDeleteMe;' || CHR(10) || CHR(10);
  gensql := gensql || '  return 0;' || CHR(10) || CHR(10);
  gensql := gensql || 'end;';

  dbms_output.put_line( 'make_del: Size of gensql is ' || LENGTH( gensql ) || CHR(10) );
  dbms_output.put_line( substr(gensql,1,250) );

  -- do it
  EXECUTE IMMEDIATE gensql;

  if( pGrantie is not null ) then
    gensql := 'grant execute on "SF_DEL_' || pTableName || '" to ' || pGrantie;
    dbms_output.put_line( 'make_del: Statement is ' || TO_CHAR( gensql ) );

    -- do it
    EXECUTE IMMEDIATE gensql;
  end if;

  dbms_output.put_line( 'make_del: End' );
end; -- make_del

--------------------------------------------------------------------------------
-- Function: make_upd
-- Description: Creates the update function for the table.
--------------------------------------------------------------------------------
procedure make_upd
(
    pTableName in varchar2,
    pGrantie in varchar2
)
as
  gensql     varchar2(32000);
  gensql1    varchar2(32000);
  gensql2    varchar2(32000);
begin
  dbms_output.put_line( 'make_upd: Begin' );

  -- Start off with the oid...
  gensql1 := CHR(10) || '  pOID in ' || pTableName || '.OID%TYPE,';

  for col in gColumns( pTableName )
  loop
    dbms_output.put_line( 'make_upd: In loop, Column name is: ' || TO_CHAR(col.column_name) );
    if col.column_name != 'OID' then
        gensql1 := gensql1 || CHR(10) || '  p' || col.column_name || ' in ' || pTableName || '.' || col.column_name || '%TYPE,';
        gensql2 := gensql2 || col.column_name || '=p' || col.column_name || ', ';
    end if;
  end loop;

  -- take that last comma off...
  gensql1 := RTRIM(gensql1, ',');
  gensql2 := RTRIM(gensql2, ', ');

  gensql := 'create or replace function "SF_UPD_' || pTableName || '"(';
  gensql := gensql || gensql1 || CHR(10) || ')' || CHR(10);
  gensql := gensql || 'return number' || CHR(10);
  gensql := gensql || 'as' || CHR(10);
  gensql := gensql || 'begin' || CHR(10) || CHR(10);
  gensql := gensql || '  update "' || pTableName || '"' || CHR(10);
  gensql := gensql || '  set ' || gensql2 || CHR(10);
  gensql := gensql || '  where OID=pOID;' || CHR(10) || CHR(10);
  gensql := gensql || '  return 0;' || CHR(10) || CHR(10);
  gensql := gensql || 'end;';

  dbms_output.put_line( 'make_upd: Size of gensql is ' || LENGTH( gensql ) || CHR(10) );
  dbms_output.put_line( substr(gensql,1,250) );

  -- do it
  EXECUTE IMMEDIATE gensql;

  if( pGrantie is not null ) then
    gensql := 'grant execute on "SF_UPD_' || pTableName || '" to ' || pGrantie;
    dbms_output.put_line( 'make_upd: Statement is ' || TO_CHAR( gensql ) );

    -- do it
    EXECUTE IMMEDIATE gensql;
  end if;

  dbms_output.put_line( 'make_upd: End' );
end; -- make_upd

--------------------------------------------------------------------------------
-- Function: make_add
-- Description: Creates the add function for the table.
--------------------------------------------------------------------------------
procedure make_add
(
    pTableName in varchar2,
    pGrantie in varchar2
)
as
  gensql     varchar2(32000);
  gensql1    varchar2(32000);
  gensql2    varchar2(32000);
  gensql3    varchar2(32000);
begin
  dbms_output.put_line( 'make_add: Begin' );

  for col in gColumns( pTableName )
  loop
    dbms_output.put_line( 'make_add: In loop, Column name is: ' || TO_CHAR(col.column_name) );
    if col.column_name != 'OID' then
      gensql1 := gensql1 || CHR(10) || '  p' || col.column_name || ' in ' || pTableName || '.' || col.column_name || '%TYPE,';
      gensql2 := gensql2 || col.column_name || ', ';
      gensql3 := gensql3 || 'p' || col.column_name || ', ';
    end if;
  end loop;

  -- add the out var
  gensql1 := gensql1 || CHR(10) || '  pOID out ' || pTableName || '.OID%TYPE';

  -- take that last comma off...
  gensql2 := RTRIM(gensql2, ', ');
  gensql3 := RTRIM(gensql3, ', ');

  gensql := 'create or replace function "SF_ADD_' || pTableName || '"(';
  gensql := gensql || gensql1 || CHR(10) || ')' || CHR(10);
  gensql := gensql || 'return number' || CHR(10);
  gensql := gensql || 'as' || CHR(10);
  gensql := gensql || 'begin' || CHR(10) || CHR(10);
  gensql := gensql || '  insert into "' || pTableName || '"' || CHR(10);
  gensql := gensql || '    ( ' || gensql2 || ' )' || CHR(10);
  gensql := gensql || '    values ( ' || gensql3 || ' )' || CHR(10);
  gensql := gensql || '    returning oid into pOID;' || CHR(10) || CHR(10);
  gensql := gensql || '  return 0;' || CHR(10) || CHR(10);
  gensql := gensql || 'end;';

  dbms_output.put_line( 'make_add: Size of gensql is ' || LENGTH( gensql ) || CHR(10) );
  dbms_output.put_line( substr(gensql,1,250) );

  -- do it
  EXECUTE IMMEDIATE gensql;

  if( pGrantie is not null ) then
    gensql := 'grant execute on "SF_ADD_' || pTableName || '" to ' || pGrantie;
    dbms_output.put_line( 'make_add: Statement is ' || TO_CHAR( gensql ) );

    -- do it
    EXECUTE IMMEDIATE gensql;
  end if;

  dbms_output.put_line( 'make_add: End' );
end; -- make_add

--------------------------------------------------------------------------------
-- Function: make_trigger
-- Description: Creates the trigger to add oids durring insert.
--------------------------------------------------------------------------------
procedure make_trigger
(
  pTableName in varchar2
)
as
  gensql     varchar2(32000);
begin
  dbms_output.put_line( 'make_trigger: Begin' );

  gensql := 'create or replace trigger "TR_' || pTableName || '_OID"' || CHR(10);
  gensql := gensql || '  before' || CHR(10);
  gensql := gensql || 'insert on ' || pTableName || ' for each row' || CHR(10);
  gensql := gensql || 'begin' || CHR(10);
  gensql := gensql || '  if :new.oid is null then' || CHR(10);
  gensql := gensql || '    select "SEQ_' || pTableName || '_OID".nextval into :new.oid from dual;' || CHR(10);
  gensql := gensql || '  end if;' || CHR(10);
  gensql := gensql || 'end;' || CHR(10);

  dbms_output.put_line( 'make_trigger: Size of gensql is ' || LENGTH( gensql ) || CHR(10) );
  dbms_output.put_line( substr(gensql,1,250) );

  -- do it
  EXECUTE IMMEDIATE gensql;

  dbms_output.put_line( 'make_trigger: End' );
end; -- make_trigger

--------------------------------------------------------------------------------
-- Function: make_sequence
-- Description: Creates the sequence for the table.
--------------------------------------------------------------------------------
procedure make_sequence
(
    pTableName in varchar2,
    pGrantie in varchar2
)
as
  lOIDLength number;
  doesExist  number;
  gensql     varchar2(32000);
begin
  dbms_output.put_line( 'make_sequence: Begin' );

  select data_precision into lOIDLength
  from sys.all_tab_columns
  where owner=gOwnerScheme
    and column_name='OID'
    and table_name=pTableName;

  dbms_output.put_line( 'make_sequence: OID length is ' || TO_CHAR( lOIDLength ) );

  begin
    -- You can't 'create or replace' a sequence, so if it's there, alter, else create
    select max_value into doesExist
    from USER_SEQUENCES
    where sequence_name='SEQ_' || pTableName || '_OID';

    gensql := 'alter sequence "SEQ_' || pTableName || '_OID" maxvalue ';
    gensql := gensql || TO_CHAR( (10**lOIDLength)-1 );

  exception
    when NO_DATA_FOUND then
      gensql := 'create sequence "SEQ_' || pTableName || '_OID" minvalue 1 maxvalue ';
      gensql := gensql || TO_CHAR( (10**lOIDLength)-1 );
      gensql := gensql || ' increment by 1 start with 1 cache 20 noorder nocycle';
  end;

  dbms_output.put_line( 'make_sequence: Size of gensql is ' || LENGTH( gensql ) || CHR(10) );
  dbms_output.put_line( substr(gensql,1,250) );

  -- do it
  EXECUTE IMMEDIATE gensql;

  if( pGrantie is not null ) then
    gensql := 'grant alter, select on "SEQ_' || pTableName || '_OID" to ' || pGrantie;
    dbms_output.put_line( 'make_sequence: Statement is ' || TO_CHAR( gensql ) );

    -- do it
    EXECUTE IMMEDIATE gensql;
  end if;
end; -- make_sequence

--------------------------------------------------------------------------------
-- Function: make
-- Description: Main call function.  Calls everything else.
--------------------------------------------------------------------------------
procedure make
(
    pTableName in varchar2,
    pGrantie in varchar2 := null
)
as
  gensql     varchar2(32000);
  lTableName varchar2(250) := pTableName;
begin
  dbms_output.enable(100000);
  dbms_output.put_line( 'make: Begin' );

  -- Make sure the table name is of the appropriate size and case.
  fix_name( lTableName );

  -- Grants for table itself:
  if( pGrantie is not null ) then
    gensql := 'grant alter, delete, insert, select, update on "' || lTableName || '" to ' || pGrantie;
    dbms_output.put_line( 'make: Statement is ' || TO_CHAR( gensql ) );
     -- do it
    EXECUTE IMMEDIATE gensql;
  end if;

  -- Sequence stuff:
  make_sequence( lTableName, pGrantie );

  -- Trigger stuff:
  make_trigger( lTableName );

  -- Add function stuff:
  make_add( lTableName, pGrantie );

  -- Upd function stuff:
  make_upd( lTableName, pGrantie );

  -- Del function stuff:
  make_del( lTableName, pGrantie );

  dbms_output.put_line( 'make: End' );
end;  -- create_basics

end;

/
--------------------------------------------------------
--  DDL for Package Body TEAM
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE PACKAGE BODY "NETFL"."TEAM" as
  
function fetch_teams(pTeams out basic_types.curvar_type)

return number
as
  status number := 0;
begin
  dbms_output.put_line( 'fetch_teams: Begin' );

  open pTeams for
    select *
    from vwTeams
    where TeamAbbrev != '???' and TeamAbbrev != 'ret'
    order by TeamAbbrev;

  dbms_output.put_line( 'fetch_teams: End with status ' || TO_CHAR( status ) );
  return status;

end; -- fetch_teams

-----------------------------------------------------------------------------------------------------------------
function fetch_teams_not_own(pTeamID in tblTeams.oid%TYPE, pTeams out basic_types.curvar_type)

return number
as
  status number := 0;
begin
  dbms_output.put_line( 'fetch_teams_not_own: Begin' );

  open pTeams for
    select *
    from vwTeams
    where TeamId != pTeamId and TeamAbbrev != '???' and TeamAbbrev != 'ret'
    order by TeamAbbrev;

  dbms_output.put_line( 'fetch_teams_not_own: End with status ' || TO_CHAR( status ) );
  return status;

end; -- fetch_teams_not_own

-----------------------------------------------------------------------------------------------------------------
function fetch_formations(pFormations out basic_types.curvar_type)

return number
as
  status number := 0;
begin
  dbms_output.put_line( 'fetch_formations: Begin' );

  open pFormations for
    select *
    from tblFormations;

  dbms_output.put_line( 'fetch_formations: End with status ' || TO_CHAR( status ) );
  return status;

end; -- fetch_formations

-----------------------------------------------------------------------------------------------------------------
function fetch_team_byid(pTeamID in tblTeams.oid%TYPE, pTeams out basic_types.curvar_type) 
return number
as
  status number := 0;
begin
  dbms_output.put_line( 'fetch_team_byid: Begin' );

  open pTeams for
    select *
    from vwTeams
    where TeamId = pTeamID;

  dbms_output.put_line( 'fetch_team_byid: End with status ' || TO_CHAR( status ) );
  return status;

end; -- fetch_team_byid
  
-----------------------------------------------------------------------------------------------------------------
function fetch_roster_stats_byteam(pTeamID in tblTeams.oid%TYPE, pStats out basic_types.curvar_type) 
return number
as
  status number := 0;
begin
  dbms_output.put_line( 'fetch_roster_stats_byteam: Begin' );

  open pStats for
    select *
    from vwRosterStats
    where TeamId = pTeamID;

  dbms_output.put_line( 'fetch_roster_stats_byteam: End with status ' || TO_CHAR( status ) );
  return status;

end; -- fetch_roster_stats_byteam
  
-----------------------------------------------------------------------------------------------------------------
function fetch_roster_stats(pStats out basic_types.curvar_type) 
return number
as
  status number := 0;
begin
  dbms_output.put_line( 'fetch_roster_stats: Begin' );

  open pStats for
    select *
    from vwRosterStats;

  dbms_output.put_line( 'fetch_roster_stats: End with status ' || TO_CHAR( status ) );
  return status;

end; -- fetch_roster_stats
  
-----------------------------------------------------------------------------------------------------------------
function fetch_real_teams(pRealTeams out basic_types.curvar_type) return number  as
  begin
  
    open pRealTeams for
      select *
      from tblRealTeams
      order by TeamName;
  
    return 0;
  end;
  
-----------------------------------------------------------------------------------------------------------------
  function fetch_real_teams_clean(pRealTeams out basic_types.curvar_type) return number  as
  begin
  
    open pRealTeams for
      select *
      from tblRealTeams
      where teamabbreviation <> '???'
      order by TeamName;
  
    return 0;
  end;
  
-----------------------------------------------------------------------------------------------------------------
-- TODO
-- Duplicate with fetch_nflteam_by_name
-- This one is worse
function fetch_real_team_by_name(pTeamName in tblRealTeams.TeamName%TYPE) 
return number
as
  teamid number;
begin
  select oid into teamid
  from tblRealTeams
  where TeamName = pTeamName;
  
  return teamid;
end;

----------------------------------------------------------------------------------------------------------------
procedure fetch_rivalry_by_team(pTeamId in tblRivalries.TeamId%TYPE, pRivalries out basic_types.curvar_type)
as
begin
  open pRivalries for
    select r.rating,
           t.TeamName,
           t.TeamAbbrev
    from tblRivalries r
    inner join tblTeams t on r.TeamId = t.oid
    where r.TeamId = pTeamId;
end;

----------------------------------------------------------------------------------------------------------------
procedure fetch_rivalry_list(pRivalries out basic_types.curvar_type)
as
begin
  open pRivalries for
    select sum(r.rating) as Votes,
           count(case when rating = 15 then 1 else null end) as FirstPlace,
           t.TeamName,
           t.TeamAbbrev
    from tblRivalries r
    inner join tblTeams t on r.RatedTeam = t.oid
    group by t.TeamName,t.TeamAbbrev
    order by sum(r.rating) desc;
end;

----------------------------------------------------------------------------------------------------------------
procedure set_rival(pTeamId in tblRivalries.TeamId%TYPE, pRatedTeam in tblRivalries.RatedTeam%TYPE, pRating in tblRivalries.Rating%TYPE)
as 
  lTemp number;
  begin
     select oid into lTemp
     from tblRivalries
     where TeamId = pTeamId and RatedTeam = pRatedTeam;
      
     update tblRivalries
     set Rating = pRating
     where oid = lTemp;
      
  exception
     when no_data_found then
       insert into tblRivalries
          ( TeamId, RatedTeam, Rating)
          values(pTeamId, pRatedTeam, pRating);
  end; 
----------------------------------------------------------------------------------------------------------------

function fetch_nflteamid_byname( pTeamName tblRealTeams.TeamName%TYPE )
return number
as
	lTeamId number;
begin
	select oid into lTeamId
	from tblRealTeams
	where regexp_like( TeamName, pTeamName );
	
	return lTeamId;
	
	exception when no_data_found then
	    return null;
end;

----------------------------------------------------------------------------------------------------------------
procedure fetch_nflteam( pTeamId tblRealTeams.oid%TYPE, pTeam out basic_types.curvar_type )
as
begin
  open pTeam for
    select *
    from tblrealteams
    where oid = pTeamId;
end;

----------------------------------------------------------------------------------------------------------------
end;

/
--------------------------------------------------------
--  DDL for Package Body TRADE
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE PACKAGE BODY "NETFL"."TRADE" as
 
  function fetch_all_completed_trades( pTrades out basic_types.curvar_type) 
  return number
  as
    status number := 0;
  begin

    open pTrades for
      select *
      from vwTrades
      where 
      	(Status='Completed') 
      order by TradeDate desc;

    return status;

end; -- fetch_all_completed_trades
-----------------------------------------------------------------------------------------------------------------
  function fetch_recent_completed_trades(pTeamId in tblTeams.oid%TYPE, pTrades out basic_types.curvar_type) 
  return number
  as
    status number := 0;
  begin

    open pTrades for
      select *
      from (select *
            from vwTrades
            where (Status='Completed')
            order by TradeDate desc)
      where (rownum <= 50) and (TradeDate >= (SYSDATE - 30));

    return status;

end; -- fetch_recent_completed_trades
-----------------------------------------------------------------------------------------------------------------
  function fetch_recent_trades(pTeamId in tblTeams.oid%TYPE, pTrades out basic_types.curvar_type) 
  return number
  as
    status number := 0;
  begin
    dbms_output.put_line( 'fetch_recent_trades: Begin' );

    open pTrades for
      select *
      from (select *
            from vwTrades
            where (TeamAId=pTeamId) or (TeamBId=pTeamId) or
                  (Status='Completed') or (Status='Awaiting Announcement')
            order by TradeDate desc)
      where (rownum <= 50) and (TradeDate >= (SYSDATE - 30));

    dbms_output.put_line( 'fetch_recent_trades: End with status ' || TO_CHAR( status ) );
    return status;

end; -- fetch_recent_trades
-----------------------------------------------------------------------------------------------------------------

  function fetch_trades(pTrades out basic_types.curvar_type)
  return number
  as
    status number := 0;
  begin

    open pTrades for
      select *
      from vwTrades
      order by TradeDate desc;

    return status;

end; -- fetch_trades
-----------------------------------------------------------------------------------------------------------------

  function fetch_active_trades( pTeamId in tblTeams.oid%TYPE, pTrades out basic_types.curvar_type )
  return number
  as
    status number := 0;
  begin

    open pTrades for
      select *
      from vwTrades
      where 
        ( pTeamId = TeamAId or pTeamId = TeamBId )
        and rejected is null 
        and announced is null          
        or (Status='Awaiting Announcement')
      order by TradeDate desc;

    return status;

end; -- fetch_active_trades
-----------------------------------------------------------------------------------------------------------------

  function fetch_all_my_trades( pTeamId in tblTeams.oid%TYPE, pTrades out basic_types.curvar_type )
  return number
  as
    status number := 0;
  begin

    open pTrades for
      select *
      from vwTrades
      where 
        ( pTeamId = TeamAId or pTeamId = TeamBId )
      order by TradeDate desc;

    return status;

end; -- fetch_all_my_trades
-----------------------------------------------------------------------------------------------------------------

  function fetch_trade_byid(pTradeId in tblTrades.oid%TYPE, pTrade out basic_types.curvar_type)
  return number
  as
    status number := 0;
  begin
    dbms_output.put_line( 'fetch_trade_byid: Begin' );

    open pTrade for
      select *
      from vwTrades
      where TradeId = pTradeId;

    dbms_output.put_line( 'fetch_trade_byid: End with status ' || TO_CHAR( status ) );
    return status;

end; -- fetch_trade_byid
-----------------------------------------------------------------------------------------------------------------
  
  function fetch_trade_details(pTradeId in tblTradeItems.TradeId%TYPE, pTradeDetails out basic_types.curvar_type)
  return number
  as
    status number := 0;
  begin
    dbms_output.put_line( 'fetch_trade_details: Begin' );

    open pTradeDetails for
      select *
      from vwTradeDetails
      where TradeId = pTradeId;

    dbms_output.put_line( 'fetch_trade_details: End with status ' || TO_CHAR( status ) );
    return status;

end; -- fetch_trade_details
-----------------------------------------------------------------------------------------------------------------

  function fetch_details_bytrade_and_team(pTeamId in tblTradeItems.SendingTeam%TYPE, pTradeId in tblTradeItems.TradeId%TYPE, pTradeDetails out basic_types.curvar_type) 
  return number
  as
    status number := 0;
  begin
    dbms_output.put_line( 'fetch_details_bytrade_and_team: Begin' );

    open pTradeDetails for
      select *
      from vwTradeDetails
      where TradeId = pTradeId and SendingTeam = pTeamId;

    dbms_output.put_line( 'fetch_details_bytrade_and_team: End with status ' || TO_CHAR( status ) );
    return status;

end; -- fetch_details_bytrade_and_team
-----------------------------------------------------------------------------------------------------------------  

  function fetch_unlisted_players_byteam(pTradeId in tblTrades.oid%TYPE, pTeamID in tblTeams.oid%TYPE, pPlayers out basic_types.curvar_type)
  return number
  as
  begin
    open pPlayers for
      select *
      from vwPrettyPlayers
      where TeamId = pTeamId and
            PlayerId not in (select PlayerId 
                             from tblTradeItems 
                             where PlayerId is not null and SendingTeam = pTeamID and TradeId = pTradeId)
      order by SortOrder;
                             
    return 0;  
  end;
-----------------------------------------------------------------------------------------------------------------  

  function fetch_unlisted_picks_byteam(pTradeId in tblTrades.oid%TYPE, pTeamID in tblTeams.oid%TYPE, pPicks out basic_types.curvar_type)
  return number
  as
  begin
    open pPicks for
      select *
      from vwPrettyDraftPicks
      where OwningTeamId = pTeamId and
--            (PickYear > (schedule.get_current_season() - 1)) and
            (PickYear >= schedule.get_draft_season() ) and
            DraftPickId not in (select DraftPickId 
                             from tblTradeItems 
                             where DraftPickId is not null and 
                                   SendingTeam = pTeamID and
                                   TradeId = pTradeId) and
            PlayerId is null
      order by PickYear,PickRound,Position;
    return 0;  
  end;
-----------------------------------------------------------------------------------------------------------------  

  function set_trade_confirm_byteam(pTradeId in tblTrades.oid%TYPE, pTeamID in tblTeams.oid%TYPE)
  return number
  as
      lTeam number;
  begin
  
    select TeamAID into lTeam
    from tblTrades
    where oid = pTradeId;
    
    if(lTeam = pTeamID) then
      update tblTrades
      set ConfirmedByA=1
      where oid = pTradeId;
    end if;
    
    -- This is the lazy man's approach... it'll work, but it's not efficient
    select TeamBID into lTeam
    from tblTrades
    where oid = pTradeId;
    
    if(lTeam = pTeamID) then
      update tblTrades
      set ConfirmedByB=1
      where oid = pTradeId;
    end if;
        
    return 0;
  end;
-----------------------------------------------------------------------------------------------------------------  

  function clear_confirmations(pTradeId in tblTrades.oid%TYPE)
  return number
  as
  begin
    update tblTrades
    set ConfirmedByA=null,ConfirmedByB=null,Announced=null,Rejected=null
    where oid = pTradeId;
    return 0;
  end;
-----------------------------------------------------------------------------------------------------------------  

  function reject_trade(pTradeId in tblTrades.oid%TYPE, pTeamID in tblTeams.oid%TYPE)
  return number
  as
  begin
    update tblTrades
    set Rejected=1
    where oid = pTradeId and (TeamAId = pTeamID or TeamBId = pTeamID);
    return 0;
  end;
-----------------------------------------------------------------------------------------------------------------  

  function announce_trade(pTradeId in tblTrades.oid%TYPE)
  return number
  as
  
    lNewTeam tblTeams.teamabbrev%TYPE;
    lOldTeam tblTeams.teamabbrev%TYPE;
 
  begin
    for items in (select * 
                  from tblTradeItems
                  where TradeId = pTradeId)
    loop
      if(items.PlayerId is not null) then
      
        update tblPlayers
        set TeamId=items.ReceivingTeam
        where oid = items.PlayerId;
        
        select teamabbrev into lNewTeam from tblTeams where oid = items.receivingteam;
        select teamabbrev into lOldTeam from tblTeams where oid = items.sendingteam;
      
        -- acquired (trade) = 4
        -- yes, i know it's stupid to put the trade url in here ... when our 
        -- hourly rate for netfl programming rises above 0.00/hour, i'll fix it
        insert into tblplayerhistory
        ( playerid, historytypeid, actingteamid, narrative )
        values
        ( items.playerid, 4, items.receivingteam, '<a href="/cgi-bin/trade.pl?TradeID=' || pTradeId || '">Traded</a> from ' || lOldTeam || ' to ' || lNewTeam );
        
      elsif(items.DraftPickId is not null) then

        update tblDraftPicks
        set OwningTeamId=items.ReceivingTeam, draftlistid = null
        where oid = items.DraftPickId;

      end if;
    end loop;
    
    update tblTrades
    set Announced=1
    where oid = pTradeId;
    
    return 0;
  end;
-----------------------------------------------------------------------------------------------------------------  

  function update_trade_summary(pTradeId in tblTrades.oid%TYPE, pSummary in tblTrades.TradeSummary%TYPE)
  return number
  as
  begin
    update tblTrades
    set TradeSummary=pSummary
    where oid = pTradeId;
    
    return 0;
  end;
-----------------------------------------------------------------------------------------------------------------  

  function set_conditional(pTradeId in tblTrades.oid%TYPE, pConditional in tblTrades.ConditionalNotes%TYPE)
  return number
  as
  begin
    update tblTrades
    set ConditionalNotes=pConditional
    where oid = pTradeId;
    
    return 0;
  end;
-----------------------------------------------------------------------------------------------------------------  
  function get_num_pending_trades( pTeamid in tblTeams.oid%TYPE ) 
      return number
  as
      lRetVal number;
  begin
    select count(*) into lRetVal
    from tbltrades
    where ( teamaid = pTeamid or teambid = pTeamid )
        and announced is null and rejected is null;

    return lRetVal;
  end;
-----------------------------------------------------------------------------------------------------------------  

end;

/
