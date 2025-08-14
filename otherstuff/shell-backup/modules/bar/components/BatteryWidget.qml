import "root:/services"
import "root:/widgets"

import QtQuick

MaterialIcon {
	icon: Battery.charging ? "battery_android_bolt" : Battery.percentage > 87.5 ? "battery_android_full" : Battery.percentage > 75 ? "battery_android_6" : Battery.percentage > 62.5 ? "battery_android_5" : Battery.percentage > 50 ? "battery_android_4" : Battery.percentage > 37.5 ? "battery_android_3" : Battery.percentage > 25 ? "battery_android_2" : Battery.percentage > 12.5 ? "battery_android_1" : "battery_android_0"
	color: "white"
}
