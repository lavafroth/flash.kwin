import QtQuick
import org.kde.kwin
import org.kde.kirigami as Kirigami

SceneEffect {
    id: effect

    ShortcutHandler {
        name: "ToggleWindowIndexGrid"
        text: "Toggle Window Index Grid"
        sequence: "Meta+W"
        onActivated: effect.visible = !effect.visible
    }

    delegate: Rectangle {
        DesktopBackground {
            id: wallpaperRect
            outputName: SceneView.screen.name
            activity: Workspace.currentActivity
        }

        WindowFilterModel {
            id: normalWindows
            windowModel: WindowModel {}
            windowType: WindowFilterModel.Normal
            // desktop: Workspace.currentDesktop
            // screen: SceneView.screen
            // activity: Workspace.currentActivity
            // filterOutMinimized: true
        }

        readonly property string hintKeysVocab: "asdfghjkl;"

        function hintKeys(index, max) {
            let result = "";
            for (; max > 0; max = Math.floor(max / 10)) {
                result = hintKeysVocab[index % 10] + result;
                index = Math.floor(index / 10);
            }
            return result;
        }

        function hintKeysIndex(sequence) {
            let result = 0;
            for (let i = 0; i < sequence.length; i++) {
                let index = hintKeysVocab.indexOf(sequence.charAt(i));
                if (index < 0) return index;
                result = result * 10 + index;
            }
            return result;
        }


        GridView {
            id: grid
            anchors.fill: parent
            anchors.margins: 24

            property int rows: Math.max(1, Math.ceil(Math.sqrt(count)))

            cellWidth: Math.floor(width / rows)
            cellHeight: Math.floor(height / Math.max(1, Math.ceil(count / rows)))
            model: normalWindows
            focus: true

            delegate: Item {
                width: grid.cellWidth
                height: grid.cellHeight

                WindowThumbnail {
                    anchors.fill: parent
                    anchors.margins: 8
                    client: window
                }

                Rectangle {
                    anchors.centerIn: parent
                    width: indexText.implicitWidth + 24
                    height: indexText.implicitHeight + 6
                    radius: 6
                    color: Kirigami.Theme.backgroundColor
                    border.color: Kirigami.Theme.focusColor
                    border.width: 2

                    Text {
                        id: indexText
                        anchors.centerIn: parent
                        text: hintKeys(index, grid.count)
                        color: Kirigami.Theme.textColor
                        font.pixelSize: 28
                    }
                }

                TapHandler {
                    onTapped: {
                        Workspace.activeWindow = window
                        effect.visible = false
                    }
                }
            }

            Keys.onEscapePressed: effect.visible = false

            property string sequence: ""
            
            Keys.onPressed: function (event) {
                if (!event.text) return;
                grid.sequence += event.text;
                if (sequence.length !== Math.floor(Math.log10(grid.count)) + 1) return;
                let targetIndex = hintKeysIndex(grid.sequence.toLowerCase());
                if (targetIndex < 0 || targetIndex >= grid.count) {
                    // clear the accepted sequence for the user to retry
                    sequence = "";
                }

                // Retrieve the KWin::Window directly from the C++ model
                let modelIndex = normalWindows.index(targetIndex, 0);
                event.accepted = true;
                Workspace.activeWindow = normalWindows.data(modelIndex, Qt.DisplayRole);
                effect.visible = false;
            }
        }
    }
}
