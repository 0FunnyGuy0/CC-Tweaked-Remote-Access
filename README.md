# CC Tweaked Remote Access
This is a program developed for Minecraft mod CC Tweaked: https://github.com/cc-tweaked/CC-Tweaked. It is a small personal project so don't expect frequent updates.

## Developement Versions
Minecraft version: 1.20.1
Forge version: 47.4.15
CC Tweaked version: 1.122.0 release

[!NOTE]
These are the versions this program was created and tested on. This program should work on other version as well but I cannot guarantee it. 

## Requirements
The only requirement for this program to work is to have wired or wireless modems attached to computers using it

## Installation
Just copy files from Server folder into you computer if you want it to be a server or from User folder if you want to access other servers from it
[!TIP]
If you don't have your computer's folder locally on your PC use 'mkdir' with any name. It will automatically create a folder inside minecraft\saves\your world name\computercraft\computer

## First Launch
On the first launch it will ask you to enter id of computers (user id for server and server id for user). You can change it any time afterwards using 'chsrv' for user and during the 2 second launch for server

## Program Specifics
By the moment user's computer is turned on server should already be running

Any other(not precoded) command or program will still run but it most likely not to return output back to user if it has one  

This program has two libraries: handylib (needed for both user and server) and autocomplete (needed only for user).
Handylib contain useful functions I used to create this program. Autocomplete works like terminal.
[!WARNING]
Under no circumstances change the name of handylib or path to it. Specific of require made me use absolute pathes to connect it and as it is used almost by every element of a program it will break it completely

[!NOTE]
## Further information can be found inside other README files in other folders
