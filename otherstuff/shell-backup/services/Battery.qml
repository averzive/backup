pragma Singleton

import Quickshell
import Quickshell.Services.UPower

Singleton {
	readonly property int percentage: Math.round(UPower.displayDevice.percentage * 100)
	readonly property bool charging: UPower.displayDevice.state.toString() === "1" || UPower.displayDevice.state.toString() === "4" // charging or fully charged
}
