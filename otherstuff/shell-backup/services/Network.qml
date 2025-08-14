pragma Singleton

import Quickshell
import Quickshell.Io

import QtQuick

Singleton {
	readonly property QtObject ethernet: QtObject {
		property bool enabled: false
	}

	readonly property QtObject wifi: QtObject {
		property int strength: 0
	}

	Process {
		id: ethernetEnabled

		running: true
		command: ["sh", "-c", "nmcli -t -f TYPE,STATE device status | grep ethernet | grep -q connected && echo 1 || echo 0"]

		stdout: SplitParser {
			onRead: data => {
				Network.ethernet.enabled = parseInt(data) === 1;
			}
		}
	}

	Process {
		id: networkStrength

		running: true
		command: ["sh", "-c", "nmcli -f IN-USE,SIGNAL,SSID device wifi | awk '/^\*/{if (NR!=1) {print $2}}'"]

		stdout: SplitParser {
			onRead: data => {
				Network.wifi.strength = parseInt(data);
			}
		}
	}

	Timer {
		interval: 1000

		running: true
		repeat: true

		onTriggered: {
			ethernetEnabled.running = true
			networkStrength.running = true
		}
	}
}
