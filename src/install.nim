import httpclient, net
import libarchive
import parsetoml

var
  name = ""
  ver = ""
  src_url = ""
  config_args: seq[string] = @[]
  build_steps: seq[string] = @[]
  test_steps: seq[string] = @[]
  install_steps: seq[string] = @[]
  depends: seq[string] = @[]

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
