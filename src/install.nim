import httpclient, net
import libarchive
import parsetoml
import std/[terminal, strutils]

var
  name = ""
  ver = ""
  src_url = ""
  config_args: seq[string] = @[]
  build_steps: seq[string] = @[]
  test_steps: seq[string] = @[]
  install_steps: seq[string] = @[]
  depends: seq[string] = @[]

proc confirm(question: string): bool =
  stdout.write(question & " [y/n]: ")
  stdout.flushFile()
  while true:
    let key = getch().toLowerAscii()
    if key == 'y':
      echo "y"
      return true
    elif key == 'n':
      echo "n"
      return false

proc dl(url: string, dest: string) =
    var client = newHttpClient(sslContext=newContext(verifyMode=CVerifyPeer))
    var data: string
    echo("Downloading " & url)
    client.downloadFile(url, data)
    writeFile(data, dest)
    echo("Downloading " & url & " ok")
proc extract(file: string, dest: string) =
    echo("Unzipping " & file & " to build directory " & dest )
    if extractArchive(file, dest):
        echo("Extracing successful")
    else: 
        echo("Could not extract archive!")
        quit(1)
proc install*(pkg: string) =
    let table = parseToml.parseFile(pkg)
    let tcpm = table["tcpm"]

    name = tcpm["name"].getStr()
    ver = tcpm["ver"].getStr()
    src_url = tcpm["src_url"].getStr()

    config_args = @[]
    for arg in tcpm["config_args"].getElems():
        config_args.add(arg.getStr())

    build_steps = @[]
    for step in tcpm["build_steps"].getElems():
        build_steps.add(step.getStr())

    test_steps = @[]
    for step in tcpm["test_steps"].getElems():
        test_steps.add(step.getStr())

    install_steps = @[]
    for step in tcpm["install_steps"].getElems():
        install_steps.add(step.getStr())

    depends = @[]
    for dep in tcpm["depends"].getElems():
        depends.add(dep.getStr())

    echo("Package: ", name)
    echo("Version: ", ver)
    echo("Source: ", src_url)
    echo("Configure arguments: ", config_args)
    echo("Build steps: ", build_steps)
    echo("Test steps: ", test_steps)
    echo("Install steps: ", install_steps)
    echo("Dependencies: ", depends)

    if confirm("Is this ok"):
        echo("")
