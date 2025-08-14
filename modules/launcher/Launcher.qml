import qs.services

import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

PanelWindow {
    id: root
    visible: false

    Fzf {
        id: fzf
        list: DesktopEntries.applications.values
    }

    property list<DesktopEntry> filteredEntries: fzf.query(input.text)
    property DesktopEntry currentEntry: filteredEntries[items.currentIndex] ?? null

    focusable: true

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    exclusionMode: ExclusionMode.Ignore

    color: "transparent"

    Rectangle {
        id: rect
        anchors.centerIn: parent

        implicitHeight: 200
        implicitWidth: 200

        color: "black"

        ColumnLayout {
            width: 200
            height: 200

            anchors.fill: parent

            TextField {
                id: input

                Layout.fillWidth: true

                focus: true
                background: Rectangle {
                    color: "transparent"
                }
                color: "white"

                onAccepted: {
                    if (!currentEntry)
                        return;
                    Quickshell.execDetached({
                        command: ["app2unit", "--", ...currentEntry.command],
                        workingDirectory: currentEntry.workingDirectory
                    });

                    root.visible = false;
                }

                onTextEdited: {
                    items.currentIndex = 0;
                }

                Keys.onPressed: event => {
                    if (event.key === Qt.Key_Up) {
                        items.decrementCurrentIndex();
                    } else if (event.key === Qt.Key_Down) {
                        items.incrementCurrentIndex();
                    } else if (event.key === Qt.Key_Escape) {
                        root.visible = false;
                    }
                }
            }

            ListView {
                id: items

                Layout.fillWidth: true
                Layout.fillHeight: true

                model: filteredEntries
                delegate: Text {
                    text: modelData.name
                    color: ListView.isCurrentItem ? "red" : "white"
                }
            }
        }
    }

    Region {
        id: visibleRegion
        item: rect
    }

    mask: visibleRegion
    HyprlandWindow.visibleMask: visibleRegion

    HyprlandFocusGrab {
        active: root.visible
        windows: [root]

        onCleared: {
            root.visible = false;
        }
    }

    GlobalShortcut {
        name: "launcher"
        onPressed: {
            if (!root.visible) {
                root.visible = true;
                input.text = "";
            } else {
                root.visible = false;
            }
        }
    }
}
