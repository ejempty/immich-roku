sub init()
    m.menu = m.top.findNode("menu")
    m.status = m.top.findNode("status")

    ' Prefill from any prior config (URL/email kept; password never stored).
    m.values = {
        baseUrl: firstNonEmpty(RegRead("baseUrl"), ""),
        email:   firstNonEmpty(RegRead("email"), ""),
        password: ""
    }

    refreshRows()
    m.menu.observeField("itemSelected", "onRowSelected")
    m.menu.setFocus(true)
end sub

function firstNonEmpty(a as dynamic, b as string) as string
    if a <> invalid and a <> "" then return a
    return b
end function

sub refreshRows()
    content = CreateObject("roSGNode", "ContentNode")
    rows = [
        rowText("Server", displayUrl(m.values.baseUrl)),
        rowText("Email", firstNonEmpty(m.values.email, "(not set)")),
        rowText("Password", maskPwd(m.values.password)),
        "Connect"
    ]
    for each t in rows
        item = content.createChild("ContentNode")
        item.title = t
    end for
    m.menu.content = content
end sub

function rowText(label as string, val as string) as string
    return label + ":  " + val
end function

function displayUrl(u as string) as string
    if u = "" then return "(not set)"
    return u
end function

function maskPwd(p as string) as string
    if p = "" then return "(not set)"
    s = ""
    for i = 1 to Len(p)
        s = s + "*"
    end for
    return s
end function

sub onRowSelected(msg as object)
    idx = msg.getData()
    if idx = 0
        openKeyboard("baseUrl", "Server URL (e.g. 192.168.0.2:8212)", false)
    else if idx = 1
        openKeyboard("email", "Email", false)
    else if idx = 2
        openKeyboard("password", "Password", true)
    else if idx = 3
        doConnect()
    end if
end sub

sub openKeyboard(field as string, title as string, secure as boolean)
    kd = CreateObject("roSGNode", "KeyboardDialog")
    kd.title = title
    kd.text = m.values[field]
    kd.buttons = ["OK", "Cancel"]
    if secure and kd.keyboard <> invalid then kd.keyboard.secureMode = true
    m.editingField = field
    kd.observeField("buttonSelected", "onKbButton")
    kd.observeField("wasClosed", "onKbClosed")
    m.activeDialog = kd
    m.top.getScene().dialog = kd
end sub

sub onKbButton(msg as object)
    kd = m.activeDialog
    if kd = invalid then return
    if msg.getData() = 0  ' OK
        val = kd.text
        if m.editingField = "baseUrl" then val = NormalizeBase(val)
        m.values[m.editingField] = val
        refreshRows()
    end if
    kd.close = true
end sub

sub onKbClosed(msg as object)
    m.activeDialog = invalid
    m.menu.setFocus(true)
end sub

sub doConnect()
    if m.values.baseUrl = "" or m.values.email = "" or m.values.password = ""
        m.status.text = "Please fill in server, email, and password."
        return
    end if
    m.status.color = "0xAFAFB6FF"
    m.status.text = "Connecting..."

    di = CreateObject("roDeviceInfo")
    req = {
        op: "login",
        baseUrl: m.values.baseUrl,
        email: m.values.email,
        password: m.values.password,
        deviceName: di.GetModelDisplayName()
    }
    m.top.task.observeField("response", "onLoginResponse")
    m.top.task.request = req
    m.top.task.control = "RUN"
end sub

sub onLoginResponse(msg as object)
    res = msg.getData()
    if res = invalid or res.op <> "login" then return
    m.top.task.unobserveField("response")

    if res.ok
        RegWrite("baseUrl", m.values.baseUrl)
        RegWrite("email", m.values.email)
        RegWrite("apiKey", res.apiKey)
        if res.name <> invalid then RegWrite("userName", res.name)
        m.status.color = "0x8BE28BFF"
        m.status.text = "Connected."
        m.top.done = true
    else
        m.status.color = "0xFF6B6BFF"
        err = res.error
        if err = invalid or err = "" then err = "Could not connect. Check server and credentials."
        m.status.text = err
    end if
end sub
