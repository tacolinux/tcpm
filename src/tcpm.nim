import libarchive
import std/terminal
import std/parseopt
import install

template StyleEcho(args: varargs[untyped]) = stdout.styledWriteLine(args)

proc helpEcho(style: set[Style], fg: ForegroundColor, bg: BackgroundColor) =
  StyleEcho(style, fg, bg,  "tcpm - TacoLinux package manager\n")
  StyleEcho(style, fg, bg,  "Usage:")
  StyleEcho(style, fg, bg,  "tcpm [-q] <name> [name...]           install one or more packages")
  StyleEcho(style, fg, bg,  "tcpm install [-q] <name> [name...]   same as above")
  StyleEcho(style, fg, bg,  "tcpm install <url|path> [name]       build & install from source")
  StyleEcho(style, fg, bg,  "tcpm remove <name>                   remove installed package files")
  StyleEcho(style, fg, bg,  "tcpm list                            list installed packages")
  StyleEcho(style, fg, bg,  "tcpm installed <name>                check if installed")
  StyleEcho(style, fg, bg,  "tcpm info <name>                     show recipe info")
  StyleEcho(style, fg, bg,  "tcpm deps <name>                     show dependency tree")


# var helpmsg = """tcpm - TacoLinux package manager

# Usage:
# tcpm [-q] <name> [name...]           install one or more packages
# tcpm install [-q] <name> [name...]   same as above
# tcpm install <url|path> [name]       build & install from source
# tcpm remove <name>                   remove installed package files
# tcpm list                            list installed packages
# tcpm installed <name>                check if installed
# tcpm info <name>                     show recipe info
# tcpm deps <name>                     show dependency tree"""
var verbose* = false
var test* = false
var quiet* = false

const STYLE = {}
const FG = fgDefault
const BG = bgDefault

var command = ""
var arguments: seq[string] = @[]

for kind, key, val in getopt():
  case kind

  of cmdLongOption, cmdShortOption:
    case key
    of "help", "h":
      # echo(helpmsg)
      # quit(0)
      helpEcho(STYLE, FG, BG)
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
    of "", " ":
      helpEcho(STYLE, FG, BG)
      quit(0)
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
