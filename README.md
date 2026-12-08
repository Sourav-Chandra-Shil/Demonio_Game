# 🐼 DEMONIO

**Trust nothing. Every step could be your last.**

Demonio is a challenging 2D trap-platformer game developed using Godot 4 and GDScript. Players control a cute panda and navigate through 12 progressively challenging levels filled with unexpected traps, disappearing floors, moving platforms, and deadly obstacles.

## 🎮 Features

- 12 progressively challenging levels
- Hidden traps and unpredictable obstacles
- Moving and disappearing platforms
- Animated Panda character
- Instant explosion and automatic respawn
- Loading screen and interactive user interface
- Password-free player registration
- Cloud-based player progress tracking
- Global leaderboard
- Custom sound effects and background music
- Standalone Windows executable

## 🛠️ Technology Stack

| Component | Technology |
|---|---|
| Game Engine | Godot 4.7.2 |
| Programming Language | GDScript |
| Database | PostgreSQL |
| Backend | Supabase |
| Communication | REST API |
| Authentication | Supabase Anonymous Authentication |
| Development Environment | Visual Studio Code |
| Development Model | Iterative and Incremental Model |
| Platform | Windows PC |

## 🕹️ Game Controls

| Key | Action |
|---|---|
| A / Left Arrow | Move Left |
| D / Right Arrow | Move Right |
| Space | Jump |
| R | Restart Level |
| Esc | Pause / Resume |

## 🗄️ Database Integration

Demonio uses Supabase and PostgreSQL to manage player
profiles, level progression, scores, and global rankings.

### Database Tables

- `players` — Stores player profiles and unlocked levels.
- `levels` — Stores information about all 12 levels.
- `player_progress` — Stores scores, completion status,
  gameplay time, and death counts.
- `demonio_completion_receipts` — Helps prevent duplicate
  processing of level completion requests.

The game communicates with Supabase through REST API
requests using Godot's HTTPRequest system.

Row Level Security (RLS) is used to restrict unauthorized
access to player data.

## 🏆 Scoring System

Player scores are calculated based on completion time
and the number of deaths.

Score = max(100, 1000 - (Deaths × 50) - (Seconds × 2))

Players can compete through the global leaderboard.

## 📂 Project Structure

    demonio/
    ├── assets/
    ├── scenes/
    ├── scripts/
    │   ├── levels/
    │   ├── traps/
    │   └── ui/
    ├── project.godot
    ├── export_presets.cfg
    └── README.md

## 🚀 Installation and Running

### Windows Executable

1. Download the Windows game build.
2. Extract the downloaded ZIP file.
3. Open Demonio.exe.
4. Enter your email to register and start playing.

Godot and Visual Studio Code are not required to run
the exported game.

### Running from Source Code

1. Clone or download this repository.
2. Install Godot 4.7.2.
3. Import the project.godot file.
4. Press F5 to run the game.

## 📊 Software Development Methodology

Demonio follows the Iterative and Incremental Software
Development Model.

Each level was designed, implemented, tested, and refined
individually before proceeding to the next level.

This approach supports continuous improvement, early bug
detection, and progressive difficulty enhancement.

## 🔐 Security

- Supabase Anonymous Authentication
- Row Level Security (RLS)
- HTTPS-based REST API communication
- Session-based player identification
- Database-side score validation
- Separate online and offline player progress

## 🎯 Project Objective

The objective of Demonio is to deliver an entertaining
and challenging gaming experience while demonstrating
practical knowledge of software engineering, game
development, database integration, API communication,
and user interface design.

## 📌 Project Status

- Game Development: Completed
- Level Design: 12/12
- Database Integration: Completed
- Global Leaderboard: Implemented
- Windows Deployment: Completed

---

**DEMONIO — Expect the Unexpected.**

Can you survive all 12 levels?
