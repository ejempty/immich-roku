sub init()
    m.grid = m.top.findNode("grid")
    m.header = m.top.findNode("header")
    m.status = m.top.findNode("status")

    m.grid.observeField("itemSelected", "onItemSelected")
    m.top.observeField("apiKey", "onCredsReady")
    m.top.observeField("userName", "onUserName")
end sub

sub onUserName(msg as object)
    n = msg.getData()
    if n <> invalid and n <> "" then m.header.text = "Albums — " + n
end sub

sub onCredsReady(msg as object)
    if m.top.apiKey <> invalid and m.top.apiKey <> "" then loadAlbums()
end sub

sub loadAlbums()
    m.status.text = "Loading albums..."
    m.top.task.observeField("response", "onAlbumsResponse")
    m.top.task.request = { op: "albums", baseUrl: m.top.baseUrl, apiKey: m.top.apiKey }
    m.top.task.control = "RUN"
end sub

sub onAlbumsResponse(msg as object)
    res = msg.getData()
    if res = invalid or res.op <> "albums" then return
    m.top.task.unobserveField("response")

    albums = res.albums
    if albums = invalid or albums.Count() = 0
        m.status.text = "No albums found on this server."
        return
    end if
    m.status.text = ""

    content = CreateObject("roSGNode", "ContentNode")
    for each a in albums
        item = content.createChild("ContentNode")
        item.title = a.albumName
        item.addField("albumId", "string", false)
        item.albumId = a.id
        if a.assetCount <> invalid then item.addField("count", "string", false) : item.count = Str(a.assetCount).Trim()
        if a.albumThumbnailAssetId <> invalid and a.albumThumbnailAssetId <> ""
            item.HDPOSTERURL = ThumbUrl(m.top.baseUrl, m.top.apiKey, a.albumThumbnailAssetId, "thumbnail")
        end if
    end for
    m.grid.content = content
    m.grid.setFocus(true)
    m.grid.jumpToItem = 0
end sub

sub onItemSelected(msg as object)
    idx = msg.getData()
    content = m.grid.content
    if content = invalid then return
    item = content.getChild(idx)
    if item <> invalid and item.albumId <> invalid then m.top.selectedAlbumId = item.albumId
end sub

function onKeyEvent(key as string, press as boolean) as boolean
    if not press then return false
    if key = "back"
        m.top.exitApp = true
        return true
    else if key = "options"
        m.top.reconfigure = true
        return true
    end if
    return false
end function
