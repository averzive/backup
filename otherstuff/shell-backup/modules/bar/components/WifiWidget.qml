import "root:/services"

import QtQuick

Text {
	text: Network.wifi.strength > 75 ? "network_wifi" : Network.wifi.strength > 50 ? "network_wifi_3_bar" : Network.wifi.strength > 25 ? "network_wifi_2_bar" : "network_wifi_1_bar"
  color: "white"

	font {
		family: "Material Symbols Rounded"
		pixelSize: 20
	}
}
