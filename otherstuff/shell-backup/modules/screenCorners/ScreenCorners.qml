import "components"

import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland

import QtQuick

Scope {
	Variants {
		model: Quickshell.screens

		PanelWindow {
			required property ShellScreen modelData
			screen: modelData

			WlrLayershell.layer: WlrLayer.Overlay
			color: "transparent"

			anchors {
				top: true
				right: true
				left: true
				bottom: true
			}

			mask: Region {
				item: null
			}

			HyprlandWindow.visibleMask: Region {
				Region {
					item: bottomLeftCorner
				}
				Region {
					item: bottomRightCorner
				}
				Region {
					item: topLeftCorner
				}
				Region {
					item: topRightCorner
				}
			}

			RoundCorner {
				id: topLeftCorner

				size: 25
				color: "black"
				corner: RoundCorner.Corner.TopLeft
			}

			RoundCorner {
				id: topRightCorner

				size: 25
				color: "black"
				corner: RoundCorner.Corner.TopRight
			}

			RoundCorner {
				id: bottomLeftCorner

				size: 25
				color: "black"
				corner: RoundCorner.Corner.BottomLeft
			}

			RoundCorner {
				id: bottomRightCorner

				size: 25
				color: "black"
				corner: RoundCorner.Corner.BottomRight
			}
		}
	}
}
