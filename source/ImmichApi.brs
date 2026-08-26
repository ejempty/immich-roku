' ImmichApi.brs - HTTP helpers + Immich REST calls.
' Runs on whichever thread calls it; use inside Task nodes for network I/O.

' Low-level request. Returns { code:Integer, body:String, json:Object|Invalid }.
' method: "GET" | "POST" | "DELETE". bearer/apiKey optional. bodyAA optional (JSON).
function ImmichHttp(method as string, url as string, opts = {} as object) as object
    ut = CreateObject("roUrlTransfer")
    ut.SetUrl(url)
    ut.SetCertificatesFile("common:/certs/ca-bundle.crt")
    ut.InitClientCertificates()
    ut.EnablePeerVerification(true)
    ut.EnableHostVerification(true)
    ut.AddHeader("Accept", "application/json")

    if opts.bearer <> invalid and opts.bearer <> ""
        ut.AddHeader("Authorization", "Bearer " + opts.bearer)
    end if
    if opts.apiKey <> invalid and opts.apiKey <> ""
        ut.AddHeader("x-api-key", opts.apiKey)
    end if

    bodyStr = invalid
    if opts.bodyAA <> invalid
        ut.AddHeader("Content-Type", "application/json")
        bodyStr = FormatJson(opts.bodyAA)
    end if

    port = CreateObject("roMessagePort")
    ut.SetMessagePort(port)
    ut.SetRequest(method)

    started = false
    if bodyStr <> invalid
        started = ut.AsyncPostFromString(bodyStr)
    else
        started = ut.AsyncGetToString()
    end if

    result = { code: -1, body: "", json: invalid }
    if not started then return result

    msg = wait(20000, port)
    if type(msg) = "roUrlEvent"
        result.code = msg.GetResponseCode()
        result.body = msg.GetString()
        if result.body <> invalid and result.body <> ""
            result.json = ParseJson(result.body)
        end if
    else
        ut.AsyncCancel()
    end if
    return result
end function

' Log in with email + password, then mint a scoped device API key.
' Returns { ok:Boolean, apiKey:String, name:String, error:String }.
function ImmichLogin(base as string, email as string, password as string, deviceName as string) as object
    out = { ok: false, apiKey: "", name: "", error: "" }

    login = ImmichHttp("POST", base + "/api/auth/login", { bodyAA: { email: email, password: password } })
    if login.code <> 200 and login.code <> 201
        out.error = "Login failed (HTTP " + Str(login.code).Trim() + ")"
        if login.json <> invalid and login.json.message <> invalid then out.error = login.json.message
        return out
    end if
    if login.json = invalid or login.json.accessToken = invalid
        out.error = "Login response missing token"
        return out
    end if
    token = login.json.accessToken
    out.name = login.json.name

    keyBody = { name: "Immich Roku (" + deviceName + ")", permissions: ["asset.read", "asset.view", "album.read"] }
    mk = ImmichHttp("POST", base + "/api/api-keys", { bearer: token, bodyAA: keyBody })
    if (mk.code <> 200 and mk.code <> 201) or mk.json = invalid or mk.json.secret = invalid
        out.error = "Could not create API key (HTTP " + Str(mk.code).Trim() + ")"
        return out
    end if

    out.ok = true
    out.apiKey = mk.json.secret
    return out
end function

' GET /api/albums -> array of { id, albumName, albumThumbnailAssetId, assetCount }
function ImmichAlbums(base as string, apiKey as string) as object
    resp = ImmichHttp("GET", base + "/api/albums", { apiKey: apiKey })
    if resp.code = 200 and type(resp.json) = "roArray" then return resp.json
    return []
end function

' GET /api/albums/:id -> assets array of { id, type, originalFileName }
function ImmichAlbumAssets(base as string, apiKey as string, albumId as string) as object
    resp = ImmichHttp("GET", base + "/api/albums/" + albumId, { apiKey: apiKey })
    if resp.code = 200 and resp.json <> invalid and resp.json.assets <> invalid then return resp.json.assets
    return []
end function

' ---- URL builders (auth embedded as query param for Poster/Video nodes) ----

function ThumbUrl(base as string, apiKey as string, assetId as string, size = "preview" as string) as string
    return base + "/api/assets/" + assetId + "/thumbnail?size=" + size + "&apiKey=" + apiKey
end function

function OriginalUrl(base as string, apiKey as string, assetId as string) as string
    return base + "/api/assets/" + assetId + "/original?apiKey=" + apiKey
end function

function VideoUrl(base as string, apiKey as string, assetId as string) as string
    return base + "/api/assets/" + assetId + "/video/playback?apiKey=" + apiKey
end function
