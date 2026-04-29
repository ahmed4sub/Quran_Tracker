// ui/Icons.qml - central place for all icons
import QtQuick 2.15

QtObject {
    //readonly property string iconPath: "qrc:/assets/icons/"
    readonly property string iconPath: "assets/icons/"
    
    // Dashboard icons
    readonly property url dashboardIcon: iconPath + "dashboardIcon.png"
    readonly property url clientsIcon: iconPath + "clientsIcon.png"
    readonly property url sessionIcon: iconPath + "sessionIcon.png"
    readonly property url reportIcon: iconPath + "reportIcon.png"
    readonly property url logoIcon: iconPath + "logoIcon.png"
    readonly property url coinIcon: iconPath + "coinIcon.png"
    readonly property url clientIcon: iconPath + "clientIcon.png"
    readonly property url timerIcon: iconPath + "timerIcon.png"
    readonly property url userIcon: iconPath + "userIcon.png"
}
