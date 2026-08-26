' Config.brs - persistent settings via roRegistrySection
' Global source files are visible to every component thread.

function RegRead(key as string, section = "immich" as string) as dynamic
    sec = CreateObject("roRegistrySection", section)
    if sec.Exists(key) then return sec.Read(key)
    return invalid
end function

sub RegWrite(key as string, val as string, section = "immich" as string)
    sec = CreateObject("roRegistrySection", section)
    sec.Write(key, val)
    sec.Flush()
end sub

sub RegDelete(key as string, section = "immich" as string)
    sec = CreateObject("roRegistrySection", section)
    if sec.Exists(key) then sec.Delete(key)
    sec.Flush()
end sub

' Returns { baseUrl, apiKey, userName, ssAlbumId, ssAlbumName } (fields may be invalid)
function LoadConfig() as object
    return {
        baseUrl:     RegRead("baseUrl"),
        apiKey:      RegRead("apiKey"),
        userName:    RegRead("userName"),
        ssAlbumId:   RegRead("ssAlbumId"),
        ssAlbumName: RegRead("ssAlbumName")
    }
end function

function IsConfigured() as boolean
    return RegRead("baseUrl") <> invalid and RegRead("apiKey") <> invalid
end function

' Normalize a user-entered base URL: trim, add scheme, strip trailing slash.
function NormalizeBase(raw as string) as string
    s = raw.Trim()
    if s = "" then return ""
    low = LCase(s)
    if Instr(1, low, "http://") <> 1 and Instr(1, low, "https://") <> 1
        s = "http://" + s
    end if
    ' strip trailing slashes
    while Len(s) > 0 and Right(s, 1) = "/"
        s = Left(s, Len(s) - 1)
    end while
    return s
end function
