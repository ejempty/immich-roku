sub init()
    m.root = m.top.findNode("root")
    m.toast = m.top.findNode("toast")
    m.current = invalid
    m.currentType = ""

    m.task = CreateObject("roSGNode", "ImmichTask")

    m.top.observeField("launchAlbumId", "onLaunchAlbum")

    route()
end sub

' Decide first screen based on stored config.
sub route()
    if IsConfigured()
        showAlbumGrid()
    else
        showSetup()
    end if
end sub

sub clearCurrent()
    if m.current <> invalid
        m.root.removeChild(m.current)
        m.current = invalid
        m.currentType = ""
    end if
end sub

sub showSetup()
    clearCurrent()
    scr = m.root.createChild("SetupScreen")
    scr.task = m.task
    scr.observeField("done", "onSetupDone")
    m.current = scr
    m.currentType = "setup"
    scr.setFocus(true)
end sub

sub onSetupDone(msg as object)
    if msg.getData() = true then showAlbumGrid()
end sub

sub showAlbumGrid()
    clearCurrent()
    cfg = LoadConfig()
    scr = m.root.createChild("AlbumGrid")
    scr.task = m.task
    scr.baseUrl = cfg.baseUrl
    scr.apiKey = cfg.apiKey
    if cfg.userName <> invalid then scr.userName = cfg.userName
    scr.observeField("selectedAlbumId", "onAlbumSelected")
    scr.observeField("reconfigure", "onReconfigure")
    scr.observeField("exitApp", "onExitApp")
    m.current = scr
    m.currentType = "grid"
    scr.setFocus(true)
end sub

sub onAlbumSelected(msg as object)
    albumId = msg.getData()
    if albumId <> invalid and albumId <> "" then showSlideshow(albumId)
end sub

sub onReconfigure(msg as object)
    if msg.getData() = true
        ' wipe stored key so setup runs again
        RegDelete("apiKey")
        showSetup()
    end if
end sub

sub onExitApp(msg as object)
    if msg.getData() = true then m.top.getScene().signalBeacon("AppExit")
end sub

sub showSlideshow(albumId as string)
    ' remember grid so we can return
    m.gridWasVisible = (m.currentType = "grid")
    clearCurrent()
    cfg = LoadConfig()
    scr = m.root.createChild("Slideshow")
    scr.task = m.task
    scr.baseUrl = cfg.baseUrl
    scr.apiKey = cfg.apiKey
    scr.albumId = albumId
    scr.observeField("exitSlideshow", "onSlideshowExit")
    m.current = scr
    m.currentType = "slideshow"
    scr.setFocus(true)
end sub

sub onSlideshowExit(msg as object)
    if msg.getData() = true then showAlbumGrid()
end sub

' Deep link: play an album immediately (used by launch args).
sub onLaunchAlbum(msg as object)
    albumId = msg.getData()
    if albumId <> invalid and albumId <> "" and IsConfigured()
        showSlideshow(albumId)
    end if
end sub
