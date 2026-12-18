#!/bin/zsh --no-rcs

####################################################################################################
#
# Google Drive EA
#
####################################################################################################
#
# Description
#
#   Reports whether Google Drive Desktop is configured in Mirror or On Demand mode
#
####################################################################################################
#
# HISTORY
#
#   Version 1.0.0, 12.17.2026, Mike Fredette (@beatlemike)
#
####################################################################################################

####################################################################################################
#
# Do The Thing
#
####################################################################################################

# Assume not installed until proven otherwise
result="Not Installed"

# Google Drive is installed, but nobody has signed in yet
[[ -d "/Applications/Google Drive.app" ]] && result="Not Signed In"

# Check each user for Google Drive
for user_home in /Users/*(N); do
    user_name=$(/usr/bin/basename "$user_home")
    drive_path="${user_home}/Library/Application Support/Google/DriveFS"
    user_mode=""

    # Signed in if Drive made an account folder, (N) skips the loop if none exist
    for account_file in "$drive_path"/*/user_settings(N); do
        user_mode="On Demand"
        break
    done

    # Mirror mode adds My Drive to the roots table, On Demand leaves it out
    if [[ -n "$user_mode" ]]; then
        mirror_count=$(/usr/bin/sqlite3 "${drive_path}/root_preference_sqlite.db" "SELECT COUNT(*) FROM roots WHERE is_my_drive = 1;" 2>/dev/null)
        [[ "$mirror_count" -gt 0 ]] && user_mode="Mirror"
    fi

    # Add this user to the list if they're signed in
    [[ -n "$user_mode" ]] && user_list+="${user_mode} - ${user_name}"$'\n'
done

# Swap in the user list, minus the trailing line break
[[ -n "$user_list" ]] && result="${user_list%$'\n'}"

####################################################################################################
#
# Exit
#
####################################################################################################

echo "<result>${result}</result>"
