import Quickshell

import QtQuick
import QtQuick.Shapes

PanelWindow {
	readonly property int size: 25
	readonly property int rounding: 25

	exclusiveZone: size

	anchors {
		top: true
		bottom: true
		left: true
	}

	implicitWidth: size + rounding

	color: "transparent"

	Shape {
		preferredRendererType: Shape.CurveRenderer
		asynchronous: true

		ShapePath {
			fillColor: "black"

			strokeColor: "transparent" 
			strokeWidth: 0

			PathLine {
				relativeX: 0
				relativeY: Screen.height
			}

			PathLine {
				relativeX: size + rounding
				relativeY: 0
			}

			PathArc {
				relativeX: -rounding
				relativeY: -rounding

				radiusX: rounding
				radiusY: rounding
			}

			PathLine {
				relativeX: 0
				relativeY: -Screen.height + 2 * rounding
			}

			PathArc {
				relativeX: rounding
				relativeY: -rounding

				radiusX: rounding
				radiusY: rounding
			}

			PathLine {
				relativeX: -size - rounding
				relativeY: 0
			}
		}
	}
}
