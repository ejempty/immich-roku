sub init()
    m.img = m.top.findNode("img")
    m.video = m.top.findNode("video")
    m.caption = m.top.findNode("caption")
    m.scrim = m.top.findNode("scrim")
    m.status = m.top.findNode("status")
    m.pausedTag = m.top.findNode("pausedTag")
    m.timer = m.top.findNode("timer")

    m.items = []
    m.index = 0
    m.paused = false
    m.playingVideo = false

    m.timer.observeField("fire", "onTick")
    m.video.observeField("state", "onVideoState")
    m.top.observeField("albumId", "onAlbumSet")
end sub

sub onAlbumSet(msg as object)
    id = msg.getData()
    if id <> invalid and id <> "" then loadAssets()
end sub

sub loadAssets()
    m.status.visible = true
    m.status.text = "Loading album..."
    m.top.task.observeField("response", "onAssetsResponse")
    m.top.task.request = { op: "assets", baseUrl: m.top.baseUrl, apiKey: m.top.apiKey, albumId: m.top.albumId }
    m.top.task.control = "RUN"
end sub

sub onAssetsResponse(msg as object)
    res = msg.getData()
    if res = invalid or res.op <> "assets" then return
    if res.albumId <> m.top.albumId then return
    m.top.task.unobserveField("response")

    assets = res.assets
    m.items = []
    if assets <> invalid
        for each a in assets
            t = a.type
            if t = "IMAGE" or t = "VIDEO"
                m.items.Push({ id: a.id, type: t, name: a.originalFileName })
            end if
        end for
    end if

    if m.items.Count() = 0
        m.status.text = "This album has no photos."
        return
    end if

    m.status.visible = false
    m.index = 0
    showCurrent()
end sub

sub showCurrent()
    if m.items.Count() = 0 then return
    item = m.items[m.index]

    m.caption.text = Str(m.index + 1).Trim() + " / " + Str(m.items.Count()).Trim() + "   " + item.name
    flashCaption()

    if item.type = "VIDEO"
        playVideo(item)
    else
        showPhoto(item)
    end if
end sub

sub showPhoto(item as object)
    stopVideo()
    m.playingVideo = false
    m.video.visible = false
    m.img.visible = true
    m.img.uri = ThumbUrl(m.top.baseUrl, m.top.apiKey, item.id, "preview")
    if not m.paused then startTimer()
end sub

sub playVideo(item as object)
    stopTimer()
    m.img.visible = false
    m.playingVideo = true
    vc = CreateObject("roSGNode", "ContentNode")
    vc.url = VideoUrl(m.top.baseUrl, m.top.apiKey, item.id)
    vc.streamFormat = "mp4"
    vc.title = item.name
    m.video.content = vc
    m.video.visible = true
    m.video.control = "play"
end sub

sub stopVideo()
    if m.video.state <> "none" and m.video.state <> "stopped"
        m.video.control = "stop"
    end if
    m.video.visible = false
end sub

sub onVideoState(msg as object)
    st = msg.getData()
    if st = "finished"
        m.playingVideo = false
        advance()
    else if st = "error"
        m.playingVideo = false
        advance()
    end if
end sub

sub onTick(msg as object)
    if not m.paused and not m.playingVideo then advance()
end sub

sub advance()
    m.index = (m.index + 1) mod m.items.Count()
    showCurrent()
end sub

sub prev()
    m.index = m.index - 1
    if m.index < 0 then m.index = m.items.Count() - 1
    showCurrent()
end sub

sub startTimer()
    m.timer.control = "start"
end sub

sub stopTimer()
    m.timer.control = "stop"
end sub

sub togglePause()
    m.paused = not m.paused
    m.pausedTag.visible = m.paused
    if m.paused
        stopTimer()
        if m.playingVideo then m.video.control = "pause"
    else
        if m.playingVideo
            m.video.control = "resume"
        else
            startTimer()
        end if
    end if
end sub

sub flashCaption()
    m.scrim.visible = true
    m.caption.visible = true
end sub

function onKeyEvent(key as string, press as boolean) as boolean
    if not press then return false

    if key = "back"
        stopTimer()
        stopVideo()
        m.top.exitSlideshow = true
        return true
    else if key = "OK" or key = "play"
        togglePause()
        return true
    else if key = "right" or key = "down" or key = "fastforward"
        if not m.playingVideo
            advance()
            return true
        end if
    else if key = "left" or key = "up" or key = "rewind"
        if not m.playingVideo
            prev()
            return true
        end if
    end if
    return false
end function
