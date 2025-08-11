# CLAUDE.md

⚠️ **CRITICAL REMINDER**: ALWAYS use `npm run dev -- --host` when starting the server! ⚠️

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

NetFL (Netional Football League) is a fantasy football web application for a 16-team dynasty league. The project is in early development phase with only requirements documentation and database schema available.

## Tech Stack

- **Frontend**: Vue.js with Nuxt.js framework
- **Styling**: Tailwind CSS
- **State Management**: Pinia
- **Database**: Oracle Database with extensive PL/SQL packages
- **Data Source**: NFLverse for scoring data

## Database Architecture

The Oracle database is the core of the application with 50+ PL/SQL packages handling business logic. Key packages include:

- **BLOCKING**: Calculates blocking ratings for offensive lines
- **CONSTANTS**: Application-wide constants (email addresses, settings)
- **CONST_FUNCS**: Utility functions for position/team checks
- **DRAFT**: Complete draft management system with webhooks, pick tracking, ratings
- **BASIC_TYPES**: Common data types and cursor definitions

The database makes heavy use of packages and functions - the web application should primarily call these package functions rather than implementing business logic in the frontend.

## Application Pages

The application will include these main pages:
- **Home**: Season scores, draft status, league announcements
- **Draft System**: Draft view, pick selection, draft list editor
- **Admin**: User management, undo operations, permissions
- **Team Management**: Roster, settings, transactions
- **Reports**: Standings, records, box scores
- **Trading**: Trade view/editor, transaction history
- **Scheduling**: Weekly/team schedules, lineup submission
- **Games**: Pick em, scoring

## Key Features

- **Dynasty League**: Multi-year player retention
- **Draft System**: Round-based drafting with time limits and ratings
- **Mobile-First**: Responsive design for desktop and mobile
- **Real-time Updates**: Live scoring during games
- **User Ratings**: Community rating system for draft picks

## Page Specifications

### Roster Page (/roster)
- **Format**: Table layout with tight spacing for 60+ players per team
- **Columns Required**:
  - Name
  - Position (Pos)
  - NFL Team
  - Bye (Bye Week)
  - NetPPG (Net Points Per Game average)
  - St. Dev (Standard Deviation)
  - Status (Active/Injured/Questionable)
  - Edit link (for admins only)
- **Organization**: Players grouped by Starting Lineup, Bench, and Injured Reserve
- **Features**: Team dropdown selection, responsive table design

### Draft Pages (/draft)
- **Draft Board (/draft)**: Complete draft tracking with pick ownership and timing
- **Draft Selection (/draft/select)**: Player selection interface for making picks
- **Pick Structure**: NOT snake draft - each pick shows original and current owner
- **Pick Trading**: Display when picks have been traded between teams
- **Timing**: Each pick has specific due time based on draft schedule
- **Columns Required**:
  - Pick Number
  - Original Owner (team name and owner name)
  - Current Owner (team name and owner name, highlighted if traded)
  - Selected Player
  - Position
  - NFL Team
  - Due Time (when pick is due)

## Development Notes

- The DDL folder contains the complete database schema export (401KB)
- Database packages handle all business logic - leverage these extensively
- Focus on clean, modern UI as specified in requirements
- Ensure mobile accessibility across all features
- Use tight spacing and table layouts for pages with large datasets (60+ items)
- **IMPORTANT**: Always run the dev server with `npm run dev -- --host` for network access
- Devtools have been disabled in nuxt.config.ts to improve startup performance
- **Navigation**: Home page "Rosters" button links to `/roster` page
- **Draft Links**: Selection links in draft table go to `/draft/select?pick=[number]`