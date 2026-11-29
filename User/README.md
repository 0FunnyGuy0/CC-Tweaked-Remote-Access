# CC Tweaked Remote Access User
User-related part of a program. Provides default commands: cd, ls, edit, paint, reboot, help, lua and custom commands: chsrv {id (optional)} - changes current connected server, clear {none} - clears terminal (works outside lua environment) 
[!NOTE]
Information on handylib can be found inside Shared

## Autocomplete
Creates terminal environment. Process one command at a time

### Commands
autocomplete.init(file_tree_reference (table), initial_cwd (string), list_of_supported_commands (table)) - inicialize autocomplete variables

autocomplete.set_cwd(new_cwd (string)) - sets new cwd (currently not used inside program)

autocomplete.get_cwd() - returns cwd + '/' (currently not used inside program)

autocomplete.autocomplete() - driver function. Returns string entered by user
[!CAUTION]
Need history.txt file in order to save and load previously used commands
[!NOTE]
Limit of history file is 100 commands. It can be changed inside handylib/sublibraries/files on line 19: while #history > 100 do

## Additional commands
You can add your own commands to the program. For the user you need to add your command into the user_commands list (line 258) and write the actual function just above it. For the information on adding commands to the server proceed to the Server folder. If you have function that involves both user and sever the process is the same but you need to write multiple sends and receives inside
[!NOTE]
After function is used on the side of the user it won't be automatically sent to the server you need to do that yourself (rednet.send(server_id, {command, args})). Return "" is a default function answer meaning it ended successfully (change "" to your data if it need to be printed)