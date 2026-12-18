<img src="Google%20Drive%20Mirroring%20EA%20Icon.png" alt="Google Drive Mirroring EA" width="128">

# Google Drive EA
![platform][platform-Jamf-shield] ![language][language-zshell-shield]

**macOS** extension attribute for use in **Jamf** that reports whether Google Drive Desktop is set to Mirror or On Demand mode for any user on the computer.

---

## Overview

| Extension Attribute | Detects Mirror / On Demand | Detects Not Installed | Checks All Drive Profiles | Checks All Users |
|---------------------|----------------------------|-----------------------|---------------------------|------------------|
| [Google Drive EA](Jamf%20EA%20Google%20Drive.zsh) | ✅ | ✅ | ✅ | ✅ |

---

## Table of Contents

- [What It Does](#what-it-does)
- [Where It Looks](#where-it-looks)
- [How It Works](#how-it-works)
- [Usage](#usage)
- [Notes for Developers](#notes-for-developers)

---

## What It Does

- Checks whether Google Drive Desktop is installed
- Checks Google Drive Desktop for every user on the Mac computer
- Reports each signed-in user's mode, or why there isn't one:

| Result | Meaning |
|--------|---------|
| `Mirror - <user>` | At least one of the user's accounts mirrors files locally |
| `On Demand - <user>` | The user is signed in, but none of their accounts mirror |
| `Not Signed In` | Google Drive is installed, but no user has signed in |
| `Not Installed` | Google Drive isn't in `/Applications` |

Each user gets their own line, e.g.
```
Mirror - bob
On Demand - joan
```

---

## Where It Looks

**Google Drive app:**
```
/Applications/Google Drive.app
```

**Drive account folders (one per signed-in account):**
```
/Users/<user>/Library/Application Support/Google/DriveFS/<account_id>/user_settings
```

**Drive sync roots database:**
```
/Users/<user>/Library/Application Support/Google/DriveFS/root_preference_sqlite.db
```

---

## How It Works

1. **Check for the app**
   - Starts at `Not Installed`
   - Switches to `Not Signed In` if `/Applications/Google Drive.app` exists

2. **Check each user**
   - Loops through every user folder in `/Users`
   - Marks the user `On Demand` if they have a Drive account folder with a `user_settings` file
   - Queries the `roots` table in `root_preference_sqlite.db` with `sqlite3`
   - Marks the user `Mirror` if a row has `is_my_drive = 1`
   - Adds `<mode> - <user>` to the list for each signed-in user

3. **Report the result**
   - Uses the user list if anyone is signed in
   - Echoes the result in `<result>` tags for Jamf

---

## Usage

Intended to be deployed as a Jamf extension attribute:

- Runs as root during inventory update
- All managed Mac computers
- No logged-in user needed

---

## Notes for Developers

- The `(N)` glob qualifier lets the loop skip cleanly when no Drive account folders exist instead of throwing a "no matches found" error
- Each account signed in to Drive gets its own numbered folder under DriveFS with a `user_settings` file; no folders means no one has signed in
- Mirror mode adds a `My Drive` row to the `roots` table with `is_my_drive = 1`; On Demand leaves the table empty
- "Folders on your computer" backups also land in `roots`, but with `is_my_drive = 0`, so they don't count as Mirror
- Version 1.0.0 read `localSyncEnabled` from a `user_default` plist, which current Drive versions don't create
- A user only needs one account in Mirror mode to show as `Mirror`
- Smart Groups can match with `like Mirror` or `like On Demand` to catch any user

[platform-Jamf-shield]: https://img.shields.io/badge/platform-Jamf-blue
[language-zshell-shield]: https://img.shields.io/badge/language-zshell-green
