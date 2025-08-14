pragma Singleton

import Quickshell
import Quickshell.Io

import QtQuick

Singleton {
	property bool enabled: false

	function toggleBluetooth(): void {
		toggleBluetooth.running = true
	}

	Process {
		id: toggleBluetooth

		command: ["sh", "-c", `bluetoothctl power ${enabled ? "off" : "on"}`]
	}

	Process {
		id: bluetoothEnabled

		command: ["sh", "-c", "bluetoothctl show | grep -q 'Powered: yes' && echo 1 || echo 0"]
		running: true

		stdout: SplitParser {
			onRead: data => {
				Bluetooth.enabled = (parseInt(data) === 1)
			}
		}
	}

	Timer {
		interval: 1000

		running: true
		repeat: true

		onTriggered: bluetoothEnabled.running = true
	}
}
