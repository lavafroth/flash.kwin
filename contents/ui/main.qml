import QtQuick
import org.kde.kwin

SceneEffect {
    id: effect

    ShortcutHandler {
        name: "ToggleWindowIndexGrid"
        text: "Toggle Window Index Grid"
        sequence: "Meta+Shift+W"
        onActivated: effect.visible = !effect.visible
    }

    delegate: Rectangle {
        color: "#cc1a1a1a"

        WindowModel {
            id: allWindows
        }

        property var normalWindows: {
            var list = [];
            for (var i = 0; i < allWindows.rowCount(); i++) {
                var w = allWindows.data(allWindows.index(i, 0));
                if (w && w.normalWindow) {
                    list.push(w);
                }
            }
            return list;
        }

        // Refresh list whenever effect opens or windows change
        Connections {
            target: effect
            function onVisibleChanged() {
                if (!effect.visible) return;
                var list = [];
                for (var i = 0; i < allWindows.rowCount(); i++) {
                    var w = allWindows.data(allWindows.index(i, 0));
                    if (w && w.normalWindow) {
                        list.push(w);
                    }
                }
                normalWindows = list;
            }
        }

        readonly property string hintkeys: "asdfghjkl;"

        GridView {
            id: grid
            anchors.fill: parent
            anchors.margins: 24
            cellWidth: Math.floor(width / Math.max(1, Math.ceil(Math.sqrt(count))))
            cellHeight: Math.floor(height / Math.max(1, Math.ceil(count / Math.max(1, Math.ceil(Math.sqrt(count))))))
            model: normalWindows
            focus: true

            Keys.onEscapePressed: effect.visible = false
            Keys.onPressed: (event) => {
                if (!event.text) return;
                let targetIndex = hintkeys.indexOf(event.text.toLowerCase());
                if (targetIndex !== -1 && targetIndex < grid.count) {
                    grid.currentIndex = targetIndex;
                    event.accepted = true;
                    Workspace.activeWindow = normalWindows[targetIndex];
                    effect.visible = false;
                }
            }


            delegate: Item {
                width: grid.cellWidth
                height: grid.cellHeight

                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 12
                    color: "#2b2b2b"
                    border.color: "#555555"
                    border.width: 1
                    radius: 6

                    WindowThumbnail {
                        anchors.fill: parent
                        anchors.margins: 8
                        client: modelData
                    }

                    Rectangle {
                        anchors.centerIn: parent
                        width: indexText.implicitWidth + 24
                        height: indexText.implicitHeight + 12
                        radius: 6
                        color: "#dd000000"
                        border.color: "#ffffff"
                        border.width: 1

                        Text {
                            id: indexText
                            anchors.centerIn: parent
                            text: hintkeys[index]
                            color: "white"
                            font.pixelSize: 28
                            font.bold: true
                        }
                    }

                    TapHandler {
                        onTapped: {
                            Workspace.activeWindow = modelData
                            effect.visible = false
                        }
                    }
                }
            }
        }
    }
}

