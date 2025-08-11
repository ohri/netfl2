Build a fantasy football web app
The league name is NetFL (Netional Football League)
It's a dynasty league with 16 teams
It should be accessible from desktop or mobile
UI should be clean and modern

Data
It will use nflverse to get the scoring data
There is an oracle database behind it, already created
The database makes heavy use of packages and the app should rely on those package functions
The database packages have been exported to the DDL folder
You can infer the underlying structure from that SQL

tech stack: vue, nuxt, tailwind, pinia

Main pages:
    home
    draft view
    draft pick selection
    draft list editor
    admin
    user settings
    team roster
    transaction view
    transaction editor
    transaction history
    reports
    standings
    rules
    lineup submission
    box score
    pick em
    weekly schedule
    team schedule
    trade view
    trade editor
    records
    player search

Page Details:
    home:
        during the season - current scores
        during the draft - current draft round
        always - league announcements

    draft view:
        round selection
        info for current round: player selected or link to make pick, pick number, round, time due, who made the pick, original team, owning team
        current server time
        next / previous round buttons
        round drop down selection
        players, teams should be links
        other owners can rate the selection (1-5 stars) and see the average rating

    draft pick selection:
        choose position
        choose player
        text box for comments
        current pick info (round, pick number, time due, owning team, original team)
        submission button
        confirmation

    draft list editor:
        list of draft lists
        editor for draft list
            filter on position
            fitler on nfl team
            add player
            remove player
        add / remove draft list
        assignment of list to owned draft picks

    admin:
        reset user password
        add user
        remove user
        change user permissions
        assign user to team
        undo draft pick
        undo transaction
        undo trade

    user settings:
        team name
        team abbreviation
        home city
        user name
        email (optional)
        mobile (optional)
        