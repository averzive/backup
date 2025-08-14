import QtQuick
import QtQuick.Shapes

Shape {
	required property var corner
	required property int size
	required property string color

	enum Corner { TopLeft, TopRight, BottomRight, BottomLeft }

	anchors.bottom: corner === RoundCorner.Corner.BottomLeft || corner === RoundCorner.Corner.BottomRight ? parent.bottom : undefined
	anchors.right: corner === RoundCorner.Corner.TopRight || corner === RoundCorner.Corner.BottomRight ? parent.right : undefined

	width: size
	height: size

	ShapePath {
		fillColor: color
		strokeWidth: 0.5
		strokeColor: color

		startX: corner === RoundCorner.Corner.TopRight || corner === RoundCorner.Corner.BottomRight ? size : 0
		startY: corner === RoundCorner.Corner.BottomLeft || corner === RoundCorner.Corner.BottomRight ? size : 0

		PathLine {
			x: corner === RoundCorner.Corner.TopRight || corner === RoundCorner.Corner.BottomRight ? size : 0
			y: corner === RoundCorner.Corner.TopLeft || corner === RoundCorner.Corner.TopRight ? size : 0
		}

		PathArc {
			x: corner === RoundCorner.Corner.BottomLeft || corner === RoundCorner.Corner.TopLeft ? size : 0
			y: corner === RoundCorner.Corner.BottomLeft || corner === RoundCorner.Corner.BottomRight ? size : 0

			radiusX: size
			radiusY: size

			direction: corner === RoundCorner.Corner.TopRight || corner === RoundCorner.Corner.BottomLeft ? PathArc.Counterclockwise : PathArc.Clockwise
		}

		PathLine {
			x: corner === RoundCorner.Corner.TopRight || corner === RoundCorner.Corner.BottomRight ? size : 0
			y: corner === RoundCorner.Corner.BottomLeft || corner === RoundCorner.Corner.BottomRight ? size : 0
		}
	}
}
