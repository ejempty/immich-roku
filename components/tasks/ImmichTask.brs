sub init()
    m.top.functionName = "runTask"
end sub

sub runTask()
    req = m.top.request
    if req = invalid then return

    op = req.op
    res = { op: op, ok: false, error: "" }

    if op = "login"
        r = ImmichLogin(req.baseUrl, req.email, req.password, req.deviceName)
        res.ok = r.ok
        res.apiKey = r.apiKey
        res.name = r.name
        res.error = r.error
    else if op = "albums"
        res.albums = ImmichAlbums(req.baseUrl, req.apiKey)
        res.ok = true
    else if op = "assets"
        res.assets = ImmichAlbumAssets(req.baseUrl, req.apiKey, req.albumId)
        res.albumId = req.albumId
        res.ok = true
    end if

    m.top.response = res
end sub
