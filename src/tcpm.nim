import libarchive
import std/parseopt
import install

var helpmsg = """tcpm - TacoLinux package manager

Usage:
tcpm [-q] <name> [name...]           install one or more packages
tcpm install [-q] <name> [name...]   same as above
tcpm install <url|path> [name]       build & install from source
tcpm remove <name>                   remove installed package files
tcpm list                            list installed packages
tcpm installed <name>                check if installed
tcpm info <name>                     show recipe info
tcpm deps <name>                     show dependency tree
tcpm rebuild                         rebuild tcpm from /usr/src/tcpm/tcpm.c (needs gcc)"""

var verbose* = false
var test* = false
var quiet* = false

var command = ""
var arguments: seq[string] = @[]

for kind, key, val in getopt():
  case kind

  of cmdLongOption, cmdShortOption:
    case key
    of "help", "h":
      echo(helpmsg)
      quit(0)

    of "version", "V":
      echo "tcpm 1.0"
      quit(0)

    of "quiet", "q":
      quiet = true

    of "verbose", "v":
      verbose = true

    of "test", "t":
      test = true

    else:
      quit("Unknown option: " & key, 1)

  of cmdArgument:
    if command == "":            
      command = key
    else:
      arguments.add(key)

  of cmdEnd:
    discard

if verbose:
  echo "Command: ", command
  echo "Arguments: ", arguments

if quiet:
  discard
