{.passL: "-larchive".}

type
  Archive* = ptr object
  ArchiveEntry* = ptr object

const
  ARCHIVE_OK* = 0
  ARCHIVE_EOF* = 1
  ARCHIVE_EXTRACT_TIME* = 0x0004
  ARCHIVE_EXTRACT_PERM* = 0x0002
  ARCHIVE_EXTRACT_ACL* = 0x0020
  ARCHIVE_EXTRACT_FFLAGS* = 0x0040

proc archive_read_new*(): Archive {.importc, cdecl.}
proc archive_read_support_filter_all*(a: Archive): cint {.importc, cdecl.}
proc archive_read_support_format_all*(a: Archive): cint {.importc, cdecl.}
proc archive_read_open_filename*(a: Archive, filename: cstring, block_size: csize_t): cint {.importc, cdecl.}
proc archive_read_next_header*(a: Archive, entry: ptr ArchiveEntry): cint {.importc, cdecl.}
proc archive_read_close*(a: Archive): cint {.importc, cdecl.}
proc archive_read_free*(a: Archive): cint {.importc, cdecl.}
proc archive_error_string*(a: Archive): cstring {.importc, cdecl.}

proc archive_write_disk_new*(): Archive {.importc, cdecl.}
proc archive_write_disk_set_options*(a: Archive, flags: cint): cint {.importc, cdecl.}
proc archive_write_disk_set_standard_lookup*(a: Archive): cint {.importc, cdecl.}
proc archive_write_header*(a: Archive, entry: ArchiveEntry): cint {.importc, cdecl.}
proc archive_write_finish_entry*(a: Archive): cint {.importc, cdecl.}
proc archive_write_close*(a: Archive): cint {.importc, cdecl.}
proc archive_write_free*(a: Archive): cint {.importc, cdecl.}

proc archive_read_data_block*(a: Archive, buff: ptr pointer, size: ptr csize_t, offset: ptr int64): cint {.importc, cdecl.}
proc archive_write_data_block*(a: Archive, buff: pointer, size: csize_t, offset: int64): cint {.importc, cdecl.}

proc archive_entry_pathname*(entry: ArchiveEntry): cstring {.importc, cdecl.}
proc archive_entry_set_pathname*(entry: ArchiveEntry, path: cstring) {.importc, cdecl.}

import std/os

proc extractArchive*(archivePath, destDir: string): bool =
  let a = archive_read_new()
  let ext = archive_write_disk_new()
  let flags = cint(ARCHIVE_EXTRACT_TIME or ARCHIVE_EXTRACT_PERM or ARCHIVE_EXTRACT_ACL or ARCHIVE_EXTRACT_FFLAGS)
  discard archive_write_disk_set_options(ext, flags)
  discard archive_write_disk_set_standard_lookup(ext)

  defer:
    discard archive_read_close(a)
    discard archive_read_free(a)
    discard archive_write_close(ext)
    discard archive_write_free(ext)

  if archive_read_support_filter_all(a) != ARCHIVE_OK: return false
  if archive_read_support_format_all(a) != ARCHIVE_OK: return false
  if archive_read_open_filename(a, archivePath.cstring, 10240) != ARCHIVE_OK: return false

  var entry: ArchiveEntry
  while true:
    let r = archive_read_next_header(a, addr entry)
    if r == ARCHIVE_EOF:
      break
    if r < ARCHIVE_OK:
      return false

    let relPath = $archive_entry_pathname(entry)
    let fullPath = destDir / relPath
    archive_entry_set_pathname(entry, fullPath.cstring)

    if archive_write_header(ext, entry) < ARCHIVE_OK:
      return false

    var buff: pointer
    var size: csize_t
    var offset: int64
    while true:
      let dr = archive_read_data_block(a, addr buff, addr size, addr offset)
      if dr == ARCHIVE_EOF:
        break
      if dr < ARCHIVE_OK:
        return false
      if archive_write_data_block(ext, buff, size, offset) < ARCHIVE_OK:
        return false

    if archive_write_finish_entry(ext) < ARCHIVE_OK:
      return false

  return true
