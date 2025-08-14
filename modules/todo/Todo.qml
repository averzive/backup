import qs.services

import Quickshell

import QtQuick
import QtQuick.Controls

FloatingWindow {
    ListView {
        model: TickTick.projects

        spacing: 20

        anchors {
            horizontalCenter: parent.horizontalCenter

            top: parent.top
            bottom: parent.bottom
        }

        implicitWidth: 200

        delegate: Column {
            property var project: modelData

            spacing: 10

            Text {
                text: modelData.name
                font {
                    bold: true
                }
            }

            TextField {
                id: input
                placeholderText: "New Task"
                onAccepted: {
                    TickTick.createTask(input.text, modelData.id);
                }
            }

            Repeater {
                model: modelData.tasks?.filter(task => !task.parentId)

                Row {
                    CheckBox {
                        id: checkbox
                        text: modelData.title
                        checked: modelData.completed

                        onToggled: {
                            if (checkbox.checked) {
                                TickTick.completeTask(project.id, modelData.id).catch(() => {
                                    checkbox.checked = false;
                                });
                            } else {
                                TickTick.uncompleteTask(project.id, modelData.id).catch(() => {
                                    checkbox.checked = true;
                                });
                            }
                        }
                    }

                    Button {
                        text: "delete"
                        onClicked: TickTick.deleteTask(project.id, modelData.id)
                    }
                }
            }
        }
    }

    Button {
        text: "Sync"
        onClicked: TickTick.sync()
    }

    onWindowConnected: {
        TickTick.sync();
    }
}
