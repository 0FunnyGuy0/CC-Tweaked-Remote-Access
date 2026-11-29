# CC Tweaked Remote Access Server
Server-related part of a program. Provides default commands: cp, mv, mkdir, edit, paint, reboot, rm, monitor and custom commands: mkfl {path} - creates empty file without entering edit envitonment
[!NOTE]
Information on handylib can be found inside Shared

## Additional commands
You can add your own commands to the program. For the server you need to write it inside file "command name.lua" inside remore_access_server/commands and wrap it into "return function(args (or _ if doesn't need arguments)) ... end". For the information on adding commands to the user proceed to the User folder. If you have function that involves both user and sever the process is the same but you need to write multiple sends and receives inside
[!NOTE]
Return "" is a default function answer meaning it ended successfully (change "" to your data if it need to be printed)