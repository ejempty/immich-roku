' main.brs - channel entry point.
sub Main(args as dynamic)
    screen = CreateObject("roSGScreen")
    port = CreateObject("roMessagePort")
    screen.SetMessagePort(port)

    scene = screen.CreateScene("MainScene")
    screen.Show()

    ' Pass deep-link / launch args to the scene (used for "play album now").
    if args <> invalid and args.contentId <> invalid
        scene.launchAlbumId = args.contentId
    end if

    while true
        msg = wait(0, port)
        if type(msg) = "roSGScreenEvent"
            if msg.isScreenClosed() then return
        end if
    end while
end sub
