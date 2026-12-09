import QtQuick
import org.kde.kwin

SceneEffect {
    id: effect

    ShortcutHandler {
        name: "ToggleWindowIndexGrid"
        text: "Toggle Window Index Grid"
        sequence: "Meta+W"
        onActivated: effect.visible = !effect.visible
    }

    delegate: Rectangle {
        color: "#cc1a1a1a"

        WindowModel {
            id: allWindows
        }

        WindowFilterModel {
            id: normalWindows
            windowModel: allWindows

            // Filter only normal application windows (excludes panels, desktop, dialogs, etc.)
            windowType: WindowFilterModel.Normal

            // Optional built-in filters (uncomment as needed):
            // desktop: Workspace.currentDesktop
            // screen: SceneView.screen
            // activity: Workspace.currentActivity
            // filterOutMinimized: true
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

            delegate: Item {
                id: delegateRoot
                width: grid.cellWidth
                height: grid.cellHeight
                required property var window
                required property int index

                WindowThumbnail {
                    anchors.fill: parent
                    anchors.margins: 8
                    client: delegateRoot.window
                }

                Rectangle {
                    anchors.centerIn: parent
                    width: indexText.implicitWidth + 24
                    height: indexText.implicitHeight + 12
                    radius: 6
                    color: "#dd000000"
                    border.color: "white"
                    border.width: 1

                    Text {
                        id: indexText
                        anchors.centerIn: parent
                        text: delegateRoot.index < hintkeys.length ? hintkeys[delegateRoot.index] : ""
                        color: "white"
                        font.pixelSize: 28
                        font.bold: true
                    }
                }

                TapHandler {
                    onTapped: {
                        Workspace.activeWindow = delegateRoot.window
                        effect.visible = false
                    }
                }
            }

            Keys.onEscapePressed: effect.visible = false
            Keys.onPressed: (event) => {
                if (!event.text) return;
                let targetIndex = hintkeys.indexOf(event.text.toLowerCase());

                if (targetIndex !== -1 && targetIndex < grid.count) {
                    grid.currentIndex = targetIndex;
                    event.accepted = true;

                    // Retrieve the KWin::Window directly from the C++ model
                    let modelIndex = normalWindows.index(targetIndex, 0);
                    Workspace.activeWindow = normalWindows.data(modelIndex, Qt.DisplayRole);

                    effect.visible = false;
                }
            }

        }
    }
}
