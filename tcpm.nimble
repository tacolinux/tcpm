# Package

version       = "0.1.0"
author        = "tcpm"
description   = "source based package manager"
license       = "GPL"
srcDir        = "src"
bin           = @["tcpm"]


# Dependencies

requires "nim >= 2.2.4"
requires "nimcrypto >= 0.7.3"
requires "parsetoml >= 0.7.2"

