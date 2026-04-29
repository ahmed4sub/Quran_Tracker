import QtQuick 2.15
import QtQuick.Controls 2.15

RadioButton {
    id: control
    text: "أحمد"
    
    // Customizing the entire button look
    contentItem: Rectangle {
        implicitWidth: 100
        implicitHeight: 40
        radius: 20
        // Change color based on selection (Greenish if checked, Cream if not)
        color: control.checked ? "#E9FFF7" : "#F2EFE9"
        border.color: control.checked ? "#1DB980" : "#E0DCD5"
        border.width: 1

        Row {
            anchors.centerIn: parent
            spacing: 8
            layoutDirection: Qt.RightToLeft

            // The Radio Circle
            Rectangle {
                width: 18; height: 18; radius: 9
                anchors.verticalCenter: parent.verticalCenter
                border.color: control.checked ? "#1DB980" : "#A0A0A0"
                color: "white"

                Rectangle {
                    width: 10; height: 10; radius: 5
                    anchors.centerIn: parent
                    color: "#1DB980"
                    visible: control.checked
                }
            }

            // The Name
            Text {
                text: control.text
                font.bold: true
                color: "#2D3436"
                verticalAlignment: Text.AlignVCenter
            }
        }
    }
    
    // Hide the default indicator since we built it into the contentItem
    indicator: Item {}
}