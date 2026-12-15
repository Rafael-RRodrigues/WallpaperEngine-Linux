import QtQuick
import QtTest
import ".."

TestCase {
    name: "Gallery"

    QtObject {
        id: fake
        property string received: ""
        signal completed(bool success, string message)
        function apply(id, speed, paused) {
            received = id + "/" + speed + "/" + paused
            completed(true, "")
        }
    }
    Preview {
        id: win
        bridge: fake
    }

    when: windowShown && win.visible
    function test_gallery() {
        verify(win.entries.length >= 3)
        win.choose(0)
        tryVerify(() => !!findChild(win.contentItem, "tile1"))
        mouseClick(findChild(win.contentItem, "tile1"))
        compare(win.selected, 1)
        const wallpaper = findChild(win.contentItem, "wallpaper")
        compare(wallpaper.scene.id, win.current.id)
        mouseClick(findChild(win.contentItem, "pause"))
        verify(wallpaper.paused)
        findChild(win.contentItem, "rate").value = 1.3
        compare(wallpaper.speed, 1.3)

        const dialog = findChild(win, "confirm")
        mouseClick(findChild(win.contentItem, "apply"))
        tryVerify(() => dialog.opened)
        compare(fake.received, "")
        dialog.close()
        tryVerify(() => !dialog.visible)
        compare(fake.received, "")
        mouseClick(findChild(win.contentItem, "apply"))
        tryVerify(() => dialog.opened)
        mouseClick(findChild(dialog, "accept"))
        compare(fake.received, win.current.id + "/130/true")
        verify(!win.busy)
        win.choose(-1)
        compare(win.selected, win.entries.length - 1)
        win.choose(win.entries.length)
        compare(win.selected, 0)
        const count = win.entries.length
        const firstClip = win.entries.find(entry => !!entry.video)
        if (firstClip) {
            win.addFile(firstClip.video)
            compare(win.current.id, firstClip.id)
            compare(win.entries.length, count)
        }
        win.addFile("https://example.org/clip.mp4")
        compare(win.entries.length, count)
        win.toggleScreen()
        tryVerify(() => win.immersive)
        win.toggleScreen()
        tryVerify(() => !win.immersive)
    }
}
