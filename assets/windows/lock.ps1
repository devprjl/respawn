# Win+L is off, and only an administrator may change that policy. The scheduled task 'respawn-lock' allows locking for a moment.
schtasks.exe /run /tn respawn-lock | Out-Null
