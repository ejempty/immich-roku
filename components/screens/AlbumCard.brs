sub init()
    m.poster = m.top.findNode("poster")
    m.name = m.top.findNode("name")
    m.ring = m.top.findNode("focusRing")
end sub

sub onContent()
    c = m.top.itemContent
    if c = invalid then return
    if c.HDPOSTERURL <> invalid and c.HDPOSTERURL <> "" then m.poster.uri = c.HDPOSTERURL
    label = c.title
    if c.count <> invalid then label = label + "  (" + c.count + ")"
    m.name.text = label
end sub

sub onFocus()
    p = m.top.focusPercent
    ' gently scale the card up as it gains focus (MarkupGrid draws the focus ring)
    s = 1.0 + 0.06 * p
    m.top.scale = [s, s]
    m.top.scaleRotateCenter = [150, 150]
end sub
