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
            var result = "";
            for (; max > 0; max = Math.floor(max / 10)) {
                var vocabIndex = index % 10;
                result = hintKeysVocab[vocabIndex] + result;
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
                        text: hintKeys(delegateRoot.index, grid.count)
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

            property string sequence: ""
            
            Keys.onPressed: (event) => {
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
