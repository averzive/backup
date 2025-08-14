import "root:/services"
import "components"
import "root:/modules/screenCorners/components"

import Quickshell
import Quickshell.Wayland
import Quickshell.Services.UPower

import QtQuick
import QtQuick.Layouts

Scope {
  Variants {
    model: Quickshell.screens

    PanelWindow {
      required property ShellScreen modelData
      screen: modelData

			id: bar

      anchors {
        top: true
        left: true
        right: true
      }

      implicitHeight: 30
			color: "#000000"

			Item {
				anchors.centerIn: parent
				implicitHeight: parent.height
				implicitWidth: parent.width / 2

				MouseArea {
					anchors.fill: parent
					hoverEnabled: true

					onEntered: {
						drawer.visible = true
					}
				}
			}

			RowLayout {
				anchors.centerIn: parent

				ClockWidget {}
				DateWidget {}
			}

			
			RowLayout {
				anchors {
					right: parent.right
					verticalCenter: parent.verticalCenter
				}


				BluetoothWidget {
					visible: Bluetooth.enabled
				}

				WifiWidget {}

				EthernetWidget {
					visible: Network.ethernet.enabled
				}

				BatteryWidget {}
			}

			PanelWindow {
				id: drawer

				WlrLayershell.namespace: "acheron:drawer"

				visible: false
				anchors.top: true

				implicitWidth: bar.width / 2
				implicitHeight: 350

				color: "transparent"

				RoundCorner {
					size: 25
					color: "black"
					corner: RoundCorner.Corner.TopRight
					anchors.left: parent.left
				}

				Rectangle {
					anchors.centerIn: parent
					implicitHeight: drawer.height
					implicitWidth: drawer.width - 50

					color: "black"
					bottomLeftRadius: 25
					bottomRightRadius: 25

					MouseArea {
						anchors.fill: parent
						hoverEnabled: true

						onExited: {
							drawer.visible = false
						}
					}
				}

				RoundCorner {
					size: 25
					color: "black"
					corner: RoundCorner.Corner.TopLeft
					anchors.right: parent.right
				}
			}
    }
  }
}
